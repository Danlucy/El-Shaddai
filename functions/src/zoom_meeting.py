"""Create prayer-watch meetings for browser clients that cannot call Zoom."""

import json
import re
from datetime import datetime
from http.client import HTTPException, HTTPSConnection

from firebase_functions import https_fn

Code = https_fn.FunctionsErrorCode
INVALID = "Check the Zoom meeting details and passcode."
UNKNOWN = "Could not confirm creation. Check your Zoom meetings before retrying."


def _positive(value: object) -> bool:
    return type(value) is int and value > 0


def _meeting_payload(meeting: object) -> dict:
    """Allow only the scheduled and recurring fields used by the booking form."""
    if not isinstance(meeting, dict):
        raise TypeError
    start = meeting.get("start_time")
    if not isinstance(start, str) or "T" not in start:
        raise ValueError
    datetime.fromisoformat(start)
    kind = meeting.get("type")
    if (
        type(kind) is not int
        or kind not in (2, 8)
        or not _positive(meeting.get("duration"))
    ):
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
        repeat = meeting.get("recurrence")
        if (
            not isinstance(repeat, dict)
            or type(repeat.get("type")) is not int
            or repeat.get("type") not in (1, 2)
            or not _positive(repeat.get("end_times"))
            or not _positive(repeat.get("repeat_interval"))
        ):
            raise ValueError
        recurrence = {k: repeat[k] for k in ("type", "end_times", "repeat_interval")}
        if repeat["type"] == 2:
            day = repeat.get("weekly_days")
            if not _positive(day) or day > 7:
                raise ValueError
            recurrence["weekly_days"] = str(day)
        payload["recurrence"] = recurrence
    return payload


def _booking_fields(result: object) -> dict:
    # In particular, never return the host's start_url or the raw response.
    if not isinstance(result, dict):
        raise TypeError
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
            if not isinstance(identifier, (str, int)) or not identifier:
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
    except (TypeError, ValueError):
        raise https_fn.HttpsError(Code.INVALID_ARGUMENT, INVALID) from None

    # Only the caller's Zoom account. Do not follow redirects, log the token,
    # or retry POSTs when the outcome is uncertain.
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
            # Only an explicit Zoom 401 may cause the client to refresh and replay.
            raise https_fn.HttpsError(
                Code.FAILED_PRECONDITION, "Zoom rejected the access token."
            )
        if response.status == 429:
            raise https_fn.HttpsError(
                Code.RESOURCE_EXHAUSTED, "Zoom rate limit reached."
            )
        if response.status == 403:
            raise https_fn.HttpsError(
                Code.PERMISSION_DENIED, "Zoom denied meeting creation."
            )
        if response.status in (400, 422):
            raise https_fn.HttpsError(Code.INVALID_ARGUMENT, INVALID)
        if response.status != 201:
            raise https_fn.HttpsError(Code.UNAVAILABLE, UNKNOWN)
        return _booking_fields(json.load(response))
    except (OSError, HTTPException, TypeError, ValueError):
        raise https_fn.HttpsError(Code.UNAVAILABLE, UNKNOWN) from None
    finally:
        connection.close()
