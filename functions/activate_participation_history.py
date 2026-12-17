"""One-time launch boundary. Preview by default; never backfills history."""
import argparse

from firebase_admin import firestore, initialize_app


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--project', required=True)
    parser.add_argument('--organization', required=True, choices=['elShaddai', 'flamingFire'])
    parser.add_argument('--activate', action='store_true')
    args = parser.parse_args()
    path = f'churches/{args.organization}/system/participationHistory'
    if not args.activate:
        print(f'Preview: create {args.project}/{path} with a server launch timestamp.')
        print('Activate only after updated clients are released and cutover rules are deployed.')
        return
    initialize_app(options={'projectId': args.project})
    # Never reset the boundary: create fails if already activated.
    firestore.client().document(path).create({'startedAt': firestore.SERVER_TIMESTAMP})
    print(f'Activated history for {args.organization}. Existing participation was not imported.')


if __name__ == '__main__':
    main()
