"""One-time cleanup script to remove the legacy `image` field from `users/*`.

Preview-only by default. Pass `--execute` to delete the `image` field using
`firestore.DELETE_FIELD` in batches of 500 while leaving all other user fields
untouched.
"""

from __future__ import annotations

import argparse
from typing import Any

from firebase_admin import credentials, firestore, initialize_app

_BATCH_LIMIT = 500
_LEGACY_FIELD = "image"


def delete_legacy_user_images(
    db: Any,
    *,
    execute: bool,
    delete_sentinel: Any = firestore.DELETE_FIELD,
) -> tuple[int, int]:
    """Scan `users` docs and optionally remove the legacy `image` field.

    Returns `(total_users, matching_users)`.
    """
    users_collection = db.collection("users")
    total_users = 0
    matching_refs: list[Any] = []

    for snapshot in users_collection.stream():
        total_users += 1
        data = snapshot.to_dict() or {}
        if _LEGACY_FIELD in data:
            matching_refs.append(snapshot.reference)

    if execute and matching_refs:
        for start in range(0, len(matching_refs), _BATCH_LIMIT):
            chunk = matching_refs[start : start + _BATCH_LIMIT]
            batch = db.batch()
            for doc_ref in chunk:
                batch.update(doc_ref, {_LEGACY_FIELD: delete_sentinel})
            batch.commit()

    return total_users, len(matching_refs)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--project", default="el-shadd", help="Firebase project ID.")
    parser.add_argument(
        "--service-account",
        default=None,
        help="Optional path to a Firebase Admin SDK service account JSON file.",
    )
    parser.add_argument(
        "--execute",
        action="store_true",
        help="Apply changes. Without this flag, runs as a read-only preview.",
    )
    args = parser.parse_args()

    cred = (
        credentials.Certificate(args.service_account)
        if args.service_account
        else None
    )
    initialize_app(credential=cred, options={"projectId": args.project})
    db = firestore.client()

    total_users, matching_users = delete_legacy_user_images(
        db,
        execute=args.execute,
    )

    if not args.execute:
        print(
            f"Preview ({args.project}): scanned {total_users} user doc(s); "
            f"{matching_users} have a legacy '{_LEGACY_FIELD}' field."
        )
        print("Re-run with --execute to delete the 'image' field from those docs.")
        return

    print(
        f"Done ({args.project}): scanned {total_users} user doc(s); "
        f"deleted '{_LEGACY_FIELD}' from {matching_users} doc(s)."
    )


if __name__ == "__main__":
    main()
