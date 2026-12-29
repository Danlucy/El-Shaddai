"""Real clash-rule transaction tests; only run against an explicit emulator."""

from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timedelta, timezone
import os
import unittest
from uuid import uuid4

from firebase_functions import https_fn
from google.auth.credentials import AnonymousCredentials
from google.cloud import firestore

from src.booking import _run_booking_transaction
from src.booking_logic import parse_request


USER_ID = "host"
OMITTED = object()


@unittest.skipUnless(
    os.environ.get("FIRESTORE_EMULATOR_HOST"),
    "Firestore emulator not running",
)
class BookingClashEmulatorTests(unittest.TestCase):
    def setUp(self) -> None:
        self.db = firestore.Client(
            project="demo-booking-history",
            credentials=AnonymousCredentials(),
        )
        self.org_id = f"test-{uuid4().hex}"
        self.org = self.db.collection("churches").document(self.org_id)
        self.start = datetime.now(timezone.utc).replace(
            hour=2, minute=0, second=0, microsecond=0
        ) + timedelta(days=2)

    def tearDown(self) -> None:
        for collection in ("bookings", "bookingRequests", "system"):
            for document in self.org.collection(collection).stream():
                document.reference.delete()

    def _submit(
        self,
        allows_clash: object = OMITTED,
        *,
        booking_id: str | None = None,
        day: int = 0,
        daily_count: int | None = None,
    ) -> list[str]:
        start = self.start + timedelta(days=day)
        request: dict[str, object] = {
            "requestId": uuid4().hex,
            "organizationId": self.org_id,
            "bookingId": booking_id,
            "timezoneOffsetMinutes": 0,
            "isUpdating": booking_id is not None,
            "title": "Prayer",
            "recurrenceState": "none" if daily_count is None else "daily",
            "host": "Host",
            "timeRange": {
                "start": int(start.timestamp() * 1000),
                "end": int(
                    (start + timedelta(hours=1)).timestamp() * 1000
                ),
            },
            "location": {"address": "Hall", "web": None, "chords": None},
            "description": "Gathering",
            "password": None,
            "recurrence": (
                None
                if daily_count is None
                else {
                    "end_times": daily_count,
                    "weekly_days": None,
                    "type": 1,
                    "repeat_interval": 1,
                }
            ),
            "zoomOccurrences": [],
        }
        if allows_clash is not OMITTED:
            request["allowsClash"] = allows_clash
        return _run_booking_transaction(
            self.db, parse_request(request), USER_ID, True
        )["bookingIds"]

    def _saved_choice(self, booking_id: str) -> object:
        snapshot = (
            self.org.collection("bookings").document(booking_id).get()
        )
        return (snapshot.to_dict() or {}).get("allowsClash")

    def _booking_count(self) -> int:
        return len(list(self.org.collection("bookings").stream()))

    def _assert_blocked(self, message: str, *args, **kwargs) -> None:
        with self.assertRaises(https_fn.HttpsError) as raised:
            self._submit(*args, **kwargs)
        self.assertEqual(
            raised.exception.code,
            https_fn.FunctionsErrorCode.ALREADY_EXISTS,
        )
        self.assertRegex(raised.exception.message, message)

    def test_non_clashing_booking_blocks_everything(self) -> None:
        self._submit(False)
        self._assert_blocked(r"^Booking failed\. Conflicting date: ", False)
        self._assert_blocked("overlaps a non-clashing booking", True)
        self.assertEqual(self._booking_count(), 1)

    def test_clashing_booking_only_shares_with_clashing(self) -> None:
        first = self._submit(True)[0]
        second = self._submit(True)[0]
        self.assertIs(self._saved_choice(first), True)
        self.assertIs(self._saved_choice(second), True)
        self._assert_blocked(r"^Booking failed\. Conflicting date: ", False)
        self.assertEqual(self._booking_count(), 2)

    def test_bookings_saved_before_the_field_stay_protected(self) -> None:
        self.org.collection("bookings").document("legacy").set(
            {
                "timeRange": {
                    "start": self.start,
                    "end": self.start + timedelta(hours=1),
                },
            }
        )
        self._assert_blocked("overlaps a non-clashing booking", True)

    def test_recurring_choice_is_saved_on_every_date(self) -> None:
        booking_ids = self._submit(True, daily_count=3)
        self.assertEqual(len(booking_ids), 3)
        for booking_id in booking_ids:
            self.assertIs(self._saved_choice(booking_id), True)
        self.assertEqual(len(self._submit(True, daily_count=3)), 3)

    def test_recurring_booking_is_all_or_nothing(self) -> None:
        self._submit(False, day=2)
        self._assert_blocked(
            "Daily booking failed.*non-clashing", True, daily_count=3
        )
        self.assertEqual(self._booking_count(), 1)

    def test_unticking_an_overlapping_booking_is_blocked(self) -> None:
        first = self._submit(True)[0]
        second = self._submit(True)[0]
        self._assert_blocked("Conflicting date", False, booking_id=second)
        self.assertIs(self._saved_choice(second), True)

        self.org.collection("bookings").document(first).delete()
        self._submit(False, booking_id=second)
        self.assertIs(self._saved_choice(second), False)

    def test_older_client_edit_keeps_the_saved_choice(self) -> None:
        self._submit(True)
        second = self._submit(True)[0]
        self._submit(booking_id=second)
        self.assertIs(self._saved_choice(second), True)

    def test_older_client_booking_is_non_clashing(self) -> None:
        self.assertIs(self._saved_choice(self._submit()[0]), False)

    def test_simultaneous_non_clashing_requests_save_only_one(self) -> None:
        def attempt(_: int) -> bool:
            try:
                self._submit(False)
                return True
            except https_fn.HttpsError:
                return False

        with ThreadPoolExecutor(max_workers=2) as pool:
            results = list(pool.map(attempt, range(2)))
        self.assertEqual(sorted(results), [False, True])
        self.assertEqual(self._booking_count(), 1)


if __name__ == "__main__":
    unittest.main()
