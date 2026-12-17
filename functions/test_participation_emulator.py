"""Real transaction contention tests; only run against an explicit emulator."""
import os
import unittest
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone
from uuid import uuid4

from google.auth.credentials import AnonymousCredentials
from google.cloud import firestore
from src.participation import _change_participation


@unittest.skipUnless(os.environ.get('FIRESTORE_EMULATOR_HOST'), 'Firestore emulator not running')
class ParticipationEmulatorTests(unittest.TestCase):
    def test_concurrent_joins_and_duplicate_requests(self):
        db = firestore.Client(project='demo-booking-history', credentials=AnonymousCredentials())
        org_id, booking_id = f'test-{uuid4().hex}', uuid4().hex
        org = db.collection('churches').document(org_id)
        org.collection('bookings').document(booking_id).set({
            'title': 'Concurrent prayer', 'host': 'Host', 'userId': 'host', 'location': {},
            'timeRange': {'start': datetime.now(timezone.utc), 'end': datetime.now(timezone.utc)},
        })
        org.collection('system').document('participationHistory').set({'startedAt': datetime(2020, 1, 1, tzinfo=timezone.utc)})
        uids = [f'user-{uuid4().hex}' for _ in range(4)]
        for uid in uids:
            db.collection('users').document(uid).set({'name': uid, 'roles': {org_id: 'intercessor'}})

        def change(uid):
            return firestore.transactional(_change_participation)(db.transaction(max_attempts=20), db, uid, {
                'organizationId': org_id, 'bookingId': booking_id, 'requestId': uid, 'joined': True,
            })

        try:
            with ThreadPoolExecutor(max_workers=4) as pool:
                list(pool.map(change, uids + uids))
            participants = db.collection('participant').document(booking_id).get().to_dict()['participantsId']
            self.assertEqual({p['userId'] for p in participants}, set(uids))
            self.assertEqual(len(participants), 4)
            self.assertEqual(len(list(org.collection('participationEvents').stream())), 4)
            self.assertEqual(len(list(org.collection('participationSummaries').stream())), 4)
        finally:
            for collection in ('bookings', 'system', 'participationEvents', 'participationSummaries', 'participationRequests'):
                for document in org.collection(collection).stream():
                    document.reference.delete()
            db.collection('participant').document(booking_id).delete()
            for uid in uids:
                db.collection('users').document(uid).delete()
