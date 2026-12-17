"""Authoritative participation changes and durable, organisation-scoped history."""

from __future__ import annotations

from datetime import datetime, timezone
from hashlib import sha256
from typing import Any

from firebase_admin import firestore
from firebase_functions import https_fn, logger

from src.booking import FUNCTION_REGIONS


def _error(code: https_fn.FunctionsErrorCode, message: str) -> None:
    raise https_fn.HttpsError(code=code, message=message)


def parse_request(data: Any) -> dict[str, Any]:
    if not isinstance(data, dict) or set(data) != {
        "organizationId", "bookingId", "joined", "requestId"
    }:
        _error(https_fn.FunctionsErrorCode.INVALID_ARGUMENT, "Invalid participation request.")
    for key in ("organizationId", "bookingId", "requestId"):
        value = data[key]
        if (not isinstance(value, str) or not value.strip() or len(value) > 128
                or "/" in value or value in {".", ".."}):
            _error(https_fn.FunctionsErrorCode.INVALID_ARGUMENT, f"Invalid {key}.")
    if not isinstance(data["joined"], bool):
        _error(https_fn.FunctionsErrorCode.INVALID_ARGUMENT, "joined must be a boolean.")
    return data


def booking_snapshot(booking: dict[str, Any]) -> dict[str, Any]:
    location = booking.get("location") or {}
    address = location.get("address") or ""
    online = bool(location.get("web"))
    venue = (f"{address} · Online" if online else address) if address else (
        "Online" if online else "Venue not specified"
    )
    time_range = booking.get("timeRange") or {}
    return {
        "title": booking.get("title", "Untitled booking"),
        "host": booking.get("host", ""),
        "startsAt": time_range.get("start"),
        "endsAt": time_range.get("end"),
        "venue": venue,
    }


@https_fn.on_call(region=FUNCTION_REGIONS)
def setBookingParticipation(request: https_fn.CallableRequest) -> dict[str, Any]:
    if request.auth is None or not request.auth.uid:
        _error(https_fn.FunctionsErrorCode.UNAUTHENTICATED, "Please sign in again.")
    parsed = parse_request(request.data)
    try:
        db = firestore.client()
        return firestore.transactional(_change_participation)(
            db.transaction(), db, request.auth.uid, parsed
        )
    except https_fn.HttpsError:
        raise
    except Exception:
        logger.error("Participation transaction failed", request_id=parsed["requestId"])
        _error(https_fn.FunctionsErrorCode.INTERNAL,
               "Participation could not be saved. Please retry.")


def _change_participation(transaction: Any, db: Any, uid: str,
                          request: dict[str, Any]) -> dict[str, Any]:
    org_id, booking_id = request["organizationId"], request["bookingId"]
    joined, request_id = request["joined"], request["requestId"]
    org = db.collection("churches").document(org_id)
    receipt_ref = org.collection("participationRequests").document(request_id)
    receipt = receipt_ref.get(transaction=transaction)
    if receipt.exists:
        saved = receipt.to_dict()
        if any(saved.get(k) != v for k, v in {
            "userId": uid, "bookingId": booking_id, "joined": joined
        }.items()):
            _error(https_fn.FunctionsErrorCode.ALREADY_EXISTS,
                   "This request ID was already used for a different action.")
        return saved["result"]

    booking_ref = org.collection("bookings").document(booking_id)
    booking_doc = booking_ref.get(transaction=transaction)
    user_doc = db.collection("users").document(uid).get(transaction=transaction)
    participant_ref = db.collection("participant").document(booking_id)
    participant_doc = participant_ref.get(transaction=transaction)
    config = org.collection("system").document("participationHistory").get(
        transaction=transaction
    ).to_dict() or {}
    summary_id = sha256(f"{uid}\0{booking_id}".encode()).hexdigest()
    summary_ref = org.collection("participationSummaries").document(summary_id)
    summary = summary_ref.get(transaction=transaction).to_dict() or {}

    if not booking_doc.exists:
        _error(https_fn.FunctionsErrorCode.NOT_FOUND, "This booking no longer exists.")
    booking = booking_doc.to_dict()
    user = user_doc.to_dict() or {}
    participant_data = participant_doc.to_dict() or {}
    if participant_data.get("organizationId", org_id) != org_id:
        _error(https_fn.FunctionsErrorCode.FAILED_PRECONDITION,
               "This participation record belongs to a different organisation.")
    participants = participant_data.get("participantsId", [])
    was_joined = any(p.get("userId") == uid for p in participants)
    role = (user.get("roles") or {}).get(org_id, "observer")
    if not user_doc.exists:
        _error(https_fn.FunctionsErrorCode.PERMISSION_DENIED, "Your user profile is unavailable.")
    if joined and (role not in {"admin", "watchman", "watchLeader", "intercessor"}
                   or booking.get("userId") == uid):
        _error(https_fn.FunctionsErrorCode.PERMISSION_DENIED,
               "You cannot join this booking with your current role.")
    if not joined and not was_joined and role == "observer":
        _error(https_fn.FunctionsErrorCode.PERMISSION_DENIED,
               "You are not a participant in this organisation's booking.")

    changed = was_joined != joined
    started_at = config.get("startedAt")
    tracking = isinstance(started_at, datetime) and started_at <= datetime.now(timezone.utc)
    event_id = request_id if changed and tracking else None
    result = {"joined": joined, "changed": changed, "eventId": event_id}
    now = firestore.SERVER_TIMESTAMP
    if changed:
        updated = [p for p in participants if p.get("userId") != uid]
        if joined:
            # Preserve the legacy participant display's wire format.
            updated.append({"userId": uid, "timestamp": datetime.now(timezone.utc).isoformat()})
        transaction.set(participant_ref, {
            "participantsId": updated, "organizationId": org_id,
        }, merge=True)
        if tracking:
            snapshot = booking_snapshot(booking)
            transaction.create(org.collection("participationEvents").document(event_id), {
                "userId": uid, "userName": user.get("lastName") or user.get("name") or uid,
                "bookingId": booking_id, "action": "joined" if joined else "left",
                "occurredAt": now, "booking": snapshot,
            })
            summary_data = {
                "userId": uid, "bookingId": booking_id, "joined": joined,
                "lastActivityAt": now, "booking": snapshot,
                "firstRecordedJoinAt": summary.get("firstRecordedJoinAt"),
            }
            if joined and summary_data["firstRecordedJoinAt"] is None:
                summary_data["firstRecordedJoinAt"] = now
            transaction.set(summary_ref, summary_data)
    transaction.create(receipt_ref, {
        "userId": uid, "bookingId": booking_id, "joined": joined,
        "createdAt": now, "result": result,
    })
    return result
