"""Unit tests for delete_legacy_user_images.py."""

from __future__ import annotations

from dataclasses import dataclass
import unittest

import delete_legacy_user_images as cleanup


@dataclass
class _Snapshot:
    reference: str
    data: dict[str, object]

    def to_dict(self) -> dict[str, object]:
        return self.data


class _Batch:
    def __init__(self) -> None:
        self.updates: list[tuple[str, dict[str, object]]] = []
        self.committed = False

    def update(self, reference: str, data: dict[str, object]) -> None:
        self.updates.append((reference, data))

    def commit(self) -> None:
        self.committed = True


class _Collection:
    def __init__(self, snapshots: list[_Snapshot]) -> None:
        self._snapshots = snapshots

    def stream(self) -> list[_Snapshot]:
        return list(self._snapshots)


class _Database:
    def __init__(self, snapshots: list[_Snapshot]) -> None:
        self._snapshots = snapshots
        self.batches: list[_Batch] = []

    def collection(self, name: str) -> _Collection:
        assert name == "users"
        return _Collection(self._snapshots)

    def batch(self) -> _Batch:
        batch = _Batch()
        self.batches.append(batch)
        return batch


class DeleteLegacyUserImagesTests(unittest.TestCase):
    def test_preview_counts_matching_docs_without_writing(self) -> None:
        db = _Database(
            [
                _Snapshot("users/u1", {"name": "A", "image": [1, 2, 3]}),
                _Snapshot("users/u2", {"name": "B", "image": None}),
                _Snapshot("users/u3", {"name": "C"}),
            ]
        )

        total, matching = cleanup.delete_legacy_user_images(db, execute=False)

        self.assertEqual(total, 3)
        self.assertEqual(matching, 2)
        self.assertEqual(db.batches, [])

    def test_execute_chunks_batches_at_500_and_deletes_only_image_field(self) -> None:
        sentinel = object()
        snapshots = [
            _Snapshot(f"users/u{i}", {"name": f"User {i}", "image": None})
            for i in range(501)
        ] + [_Snapshot("users/clean", {"name": "Clean"})]
        db = _Database(snapshots)

        total, matching = cleanup.delete_legacy_user_images(
            db,
            execute=True,
            delete_sentinel=sentinel,
        )

        self.assertEqual(total, 502)
        self.assertEqual(matching, 501)
        self.assertEqual([len(batch.updates) for batch in db.batches], [500, 1])
        self.assertTrue(all(batch.committed for batch in db.batches))
        self.assertEqual(
            db.batches[0].updates[0],
            ("users/u0", {"image": sentinel}),
        )
        self.assertEqual(
            db.batches[1].updates[0],
            ("users/u500", {"image": sentinel}),
        )


if __name__ == "__main__":
    unittest.main()
