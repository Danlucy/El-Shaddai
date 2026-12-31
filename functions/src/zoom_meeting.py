"""Authenticated Zoom meeting creation for browser-based bookings."""

import json
import re
from datetime import datetime
from http.client import HTTPException, HTTPSConnection

from firebase_functions import https_fn


Code = https_fn.FunctionsErrorCode
INVALID = "Check the Zoom meeting details and passcode."
UNKNOWN = "Could not confirm meeting creation. Check Zoom before retrying."


def _positive(value: object) -> bool:
    return type(value) is int and value > 0


def _recurrence(value: object) -> dict:
    """Only daily or weekly series with a fixed number of occurrences."""
    if not isinstance(value, dict):
        raise ValueError
    kind = value.get("type")
    if (
        type(kind) is not int or kind not in (1, 2)
        or not _positive(value.get("end_times"))
        or not _positive(value.get("repeat_interval"))
    ):
        raise ValueError
    repeat = {key: value[key] for key in ("type", "end_times", "repeat_interval")}
    if kind == 2:
        day = value.get("weekly_days")
        if not _positive(day) or day > 7:
            raise ValueError
        repeat["weekly_days"] = str(day)
    return repeat


def _meeting_payload(meeting: object) -> dict:
    """Restrict the request to the booking form's fields and meeting settings."""
    if not isinstance(meeting, dict):
        raise ValueError
    start = meeting.get("start_time")
    if not isinstance(start, str) or "T" not in start:
        raise ValueError
    datetime.fromisoformat(start)
    kind = meeting.get("type")
    if type(kind) is not int or kind not in (2, 8) or not _positive(meeting.get("duration")):
        raise ValueError
    payload = {
        "start_time": start,
        "duration": meeting["duration"],
        "type": kind,
        "default_password": False,
        "settings": {"join_before_host": True, "jbh_time": 0, "waiting_room": False},
    }
    for key in ("topic", "agenda", "password"):
        value = meeting.get(key)
        if value is not None:
            if not isinstance(value, str) or len(value) > 16384:
                raise ValueError
            if value:
                payload[key] = value
    if kind == 8:
        payload["recurrence"] = _recurrence(meeting.get("recurrence"))
    return payload


def _booking_fields(result: object) -> dict:
    # Never forward the host's start_url or the full meeting response.
    if not isinstance(result, dict):
        raise ValueError
    url = result.get("join_url")
    password = result.get("password")
    if not isinstance(url, str) or not url.startswith("https://"):
        raise ValueError
    if password is not None and not isinstance(password, str):
        raise ValueError
    fields = {"join_url": url, "password": password}
    occurrences = result.get("occurrences")
    if occurrences is not None:
        if not isinstance(occurrences, list):
            raise ValueError
        fields["occurrences"] = []
        for item in occurrences:
            identifier = item.get("occurrence_id") if isinstance(item, dict) else None
            if type(identifier) not in (str, int) or not identifier:
                raise ValueError
            fields["occurrences"].append({"occurrence_id": str(identifier)})
    return fields


@https_fn.on_call(region="asia-southeast1", max_instances=5)
def createZoomMeeting(request: https_fn.CallableRequest) -> dict:
    if request.auth is None:
        raise https_fn.HttpsError(Code.UNAUTHENTICATED, "Sign in to El Shaddai.")
    data = request.data if isinstance(request.data, dict) else {}
    token = data.get("access_token")
    if not isinstance(token, str) or not re.fullmatch(r"[!-~]{1,8192}", token):
        raise https_fn.HttpsError(Code.INVALID_ARGUMENT, INVALID)
    try:
        payload = _meeting_payload(data.get("meeting"))
    except ValueError:
        raise https_fn.HttpsError(Code.INVALID_ARGUMENT, INVALID) from None

    # Use the caller's Zoom account only. Never redirect, log tokens, or retry
    # a POST that may already have created a meeting.
    connection = HTTPSConnection("api.zoom.us", timeout=20)
    try:
        connection.request(
            "POST",
            "/v2/users/me/meetings",
            body=json.dumps(payload).encode(),
            headers={
                "Authorization": f"Bearer {token}",
                "Content-Type": "application/json",
            },
        )
        response = connection.getresponse()
        if response.status == 401:
            # Distinguish a Zoom 401 from a missing Firebase login.
            raise https_fn.HttpsError(
                Code.UNAUTHENTICATED,
                "Zoom rejected the access token.",
                details="zoom-access-token-rejected",
            )
        if response.status == 429:
            raise https_fn.HttpsError(Code.RESOURCE_EXHAUSTED, "Zoom rate limit reached.")
        if response.status == 403:
            raise https_fn.HttpsError(Code.PERMISSION_DENIED, "Zoom denied meeting creation.")
        if response.status in (400, 422):
            raise https_fn.HttpsError(Code.INVALID_ARGUMENT, INVALID)
        if response.status != 201:
            raise https_fn.HttpsError(Code.UNAVAILABLE, UNKNOWN)
        return _booking_fields(json.load(response))
    except (OSError, HTTPException, ValueError):
        raise https_fn.HttpsError(Code.UNAVAILABLE, UNKNOWN) from None
    finally:
        connection.close()
