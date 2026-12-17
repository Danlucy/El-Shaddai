"""Participation transaction invariants, using a staged in-memory transaction."""

from copy import deepcopy
from datetime import datetime, timezone
from types import SimpleNamespace
import unittest
import inspect

from firebase_functions import https_fn
from src.participation import _change_participation, booking_snapshot, parse_request, setBookingParticipation


class Reference:
    def __init__(self, db, path):
        self.db, self.path = db, path

    def collection(self, name):
        return Reference(self.db, f"{self.path}/{name}")

    def document(self, name):
        return Reference(self.db, f"{self.path}/{name}")

    def get(self, transaction=None):
        assert not transaction.writes, "Firestore requires reads before writes"
        data = deepcopy(self.db.data.get(self.path))
        return SimpleNamespace(exists=data is not None, to_dict=lambda: data)


class Database:
    def __init__(self):
        self.data = {
            "users/alice": {"name": "Alice", "roles": {"org": "intercessor"}},
            "users/bob": {"name": "Bob", "roles": {"org": "intercessor"}},
            "churches/org/bookings/booking": {
                "title": "Prayer", "host": "Host", "userId": "host",
                "location": {"address": "Hall", "web": "https://secret/?pwd=secret"},
                "password": "secret",
                "timeRange": {"start": datetime(2026, 12, 1, tzinfo=timezone.utc),
                              "end": datetime(2026, 12, 2, tzinfo=timezone.utc)},
            },
            "churches/org/system/participationHistory": {
                "startedAt": datetime(2020, 1, 1, tzinfo=timezone.utc)
            },
        }

    def collection(self, name):
        return Reference(self, name)


class Transaction:
    def __init__(self, db):
        self.db, self.writes = db, []

    def set(self, ref, value, merge=False):
        self.writes.append((ref.path, value, merge, False))

    def create(self, ref, value):
        self.writes.append((ref.path, value, False, True))

    def commit(self):
        replacement = deepcopy(self.db.data)
        for path, value, merge, create in self.writes:
            if create and path in replacement:
                raise RuntimeError("Already exists")
            replacement[path] = {**(replacement.get(path, {}) if merge else {}), **value}
        self.db.data = replacement


class ParticipationTests(unittest.TestCase):
    def setUp(self):
        self.db = Database()

    def change(self, joined, request_id, uid="alice", org="org", commit=True):
        tx = Transaction(self.db)
        result = _change_participation(tx, self.db, uid, {
            "joined": joined, "requestId": request_id,
            "organizationId": org, "bookingId": "booking",
        })
        if commit:
            tx.commit()
        return result

    def events(self):
        return [v for k, v in self.db.data.items() if "/participationEvents/" in k]

    def test_join_leave_rejoin_and_no_ops(self):
        self.change(True, "join")
        self.assertFalse(self.change(True, "already-joined")["changed"])
        self.change(False, "leave")
        self.assertFalse(self.change(False, "already-left")["changed"])
        self.change(True, "rejoin")
        self.assertEqual([e["action"] for e in self.events()], ["joined", "left", "joined"])
        self.assertEqual(len([k for k in self.db.data if "/participationSummaries/" in k]), 1)

    def test_lost_response_retry_does_not_replay_join_after_leave(self):
        first = self.change(True, "join")
        self.change(False, "leave")
        self.assertEqual(self.change(True, "join"), first)
        self.assertEqual(len(self.events()), 2)
        self.assertEqual(self.db.data["participant/booking"]["participantsId"], [])

    def test_receipt_cannot_be_reused_by_another_user_or_action(self):
        self.change(True, "join")
        for uid, joined in [("bob", True), ("alice", False)]:
            with self.assertRaises(https_fn.HttpsError):
                self.change(joined, "join", uid=uid)

    def test_aborted_attempt_leaves_no_partial_data_and_retry_is_single_event(self):
        before = deepcopy(self.db.data)
        self.change(True, "join", commit=False)
        self.assertEqual(before, self.db.data)
        self.change(True, "join")
        self.change(True, "join")
        self.assertEqual(len(self.events()), 1)

    def test_leaving_preserves_other_users(self):
        self.change(True, "join-a")
        self.change(True, "join-b", uid="bob")
        self.change(False, "leave-a")
        self.assertEqual([p["userId"] for p in self.db.data["participant/booking"]["participantsId"]], ["bob"])

    def test_first_action_can_be_leave_after_role_downgrade(self):
        self.db.data["participant/booking"] = {"participantsId": [{"userId": "alice", "timestamp": "old"}]}
        self.db.data["users/alice"]["roles"] = {}
        self.change(False, "leave")
        self.assertEqual([e["action"] for e in self.events()], ["left"])
        summary = next(v for k, v in self.db.data.items() if "/participationSummaries/" in k)
        self.assertIsNone(summary["firstRecordedJoinAt"])

    def test_observer_host_missing_user_and_wrong_org_are_denied(self):
        for uid, org in [("host", "org"), ("missing", "org"), ("alice", "other")]:
            self.db.data["users/host"] = {"roles": {"org": "admin"}}
            with self.assertRaises(https_fn.HttpsError):
                self.change(True, "request", uid=uid, org=org)
        self.db.data["users/alice"]["roles"] = {}
        with self.assertRaises(https_fn.HttpsError):
            self.change(True, "request")
        self.assertEqual(self.events(), [])

    def test_wrong_org_participant_binding_is_rejected(self):
        self.db.data["participant/booking"] = {"organizationId": "other", "participantsId": []}
        with self.assertRaises(https_fn.HttpsError):
            self.change(True, "request")

    def test_tracking_is_inactive_without_launch_timestamp(self):
        del self.db.data["churches/org/system/participationHistory"]
        self.change(True, "join")
        self.assertEqual(self.events(), [])
        self.assertTrue(self.db.data["participant/booking"]["participantsId"])

    def test_booking_deletion_does_not_delete_history(self):
        self.change(True, "join")
        del self.db.data["churches/org/bookings/booking"]
        with self.assertRaises(https_fn.HttpsError):
            self.change(False, "leave")
        self.assertEqual(self.events()[0]["booking"]["title"], "Prayer")

    def test_snapshot_excludes_meeting_secrets(self):
        snapshot = booking_snapshot(self.db.data["churches/org/bookings/booking"])
        self.assertNotIn("secret", str(snapshot))
        self.assertEqual(snapshot["venue"], "Hall · Online")

    def test_request_validation_and_authentication(self):
        good = {"organizationId": "org", "bookingId": "booking", "requestId": "a", "joined": True}
        self.assertEqual(parse_request(good), good)
        for bad in [None, {}, {**good, "joined": 1}, {**good, "userId": "bob"},
                    {**good, "bookingId": "bad/path"}, {**good, "requestId": ""}]:
            with self.assertRaises(https_fn.HttpsError):
                parse_request(bad)
        with self.assertRaises(https_fn.HttpsError):
            inspect.unwrap(setBookingParticipation)(SimpleNamespace(auth=None, data=good))


if __name__ == "__main__":
    unittest.main()
