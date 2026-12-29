"""One-time migration that marks existing bookings as clashing.

Preview-only by default. Pass `--execute` to set `allowsClash: true` on every
`churches/{organization}/bookings` document that does not have the field yet.
Bookings that already have a value keep it, so the script is safe to run again.

Deploy the `submitBooking` version that saves `allowsClash` first: older
versions rewrite the whole document on edit and would drop the field.
"""

from __future__ import annotations

import argparse
from typing import Any

from firebase_admin import firestore, initialize_app

from src.booking import BOOKINGS_COLLECTION, CHURCHES_COLLECTION

_BATCH_LIMIT = 500
_FIELD = "allowsClash"


def mark_legacy_bookings_clashing(
    db: Any,
    *,
    execute: bool,
) -> dict[str, tuple[int, int]]:
    """Return `{organization: (total_bookings, bookings_without_the_field)}`."""
    results: dict[str, tuple[int, int]] = {}

    for organization_ref in db.collection(CHURCHES_COLLECTION).list_documents():
        bookings = list(
            organization_ref.collection(BOOKINGS_COLLECTION)
            .select([_FIELD])
            .stream()
        )
        legacy = [
            booking
            for booking in bookings
            if _FIELD not in (booking.to_dict() or {})
        ]

        if execute:
            for start in range(0, len(legacy), _BATCH_LIMIT):
                batch = db.batch()
                for booking in legacy[start : start + _BATCH_LIMIT]:
                    # Fail instead of overwriting a booking edited since the read.
                    batch.update(
                        booking.reference,
                        {_FIELD: True},
                        option=db.write_option(
                            last_update_time=booking.update_time
                        ),
                    )
                batch.commit()

        results[organization_ref.id] = (len(bookings), len(legacy))

    return results


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--project", required=True, help="Firebase project ID.")
    parser.add_argument(
        "--execute",
        action="store_true",
        help="Apply changes. Without this flag, runs as a read-only preview.",
    )
    args = parser.parse_args()

    initialize_app(options={"projectId": args.project})
    results = mark_legacy_bookings_clashing(
        firestore.client(),
        execute=args.execute,
    )

    label = "Done" if args.execute else "Preview"
    action = "marked as clashing" if args.execute else "would become clashing"
    for organization_id, (total, legacy) in results.items():
        print(
            f"{label} ({args.project}/{organization_id}): "
            f"{total} booking(s), {legacy} {action}."
        )
    if not results:
        print(f"{label} ({args.project}): no organizations found.")
    if not args.execute:
        print("Re-run with --execute to apply.")


if __name__ == "__main__":
    main()
