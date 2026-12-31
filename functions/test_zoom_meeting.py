import inspect
import io
import json
import unittest
from types import SimpleNamespace
from unittest.mock import patch

from firebase_functions import https_fn
from flask import Flask, request

from src.zoom_meeting import createZoomMeeting


class ZoomMeetingTests(unittest.TestCase):
    def setUp(self):
        self.call = inspect.unwrap(createZoomMeeting)
        self.meeting = {
            "topic": "Prayer watch",
            "agenda": "Prayer points",
            "duration": 60,
            "type": 2,
            "start_time": "2026-12-31T20:00:00.000",
            "password": None,
            "recurrence": None,
        }
        self.data = {"access_token": "test-token", "meeting": self.meeting}
        self.request = SimpleNamespace(auth=object(), data=self.data)
        self.connect = self.enterContext(patch("src.zoom_meeting.HTTPSConnection"))
        self.connection = self.connect.return_value

    def reply(self, status, data):
        response = io.BytesIO(json.dumps(data).encode())
        response.status = status
        self.connection.getresponse.return_value = response

    def test_browser_preflight_is_handled_before_authentication(self):
        origin = "https://el-shadd.web.app"
        headers = {
            "Origin": origin,
            "Access-Control-Request-Method": "POST",
            "Access-Control-Request-Headers": "authorization,content-type",
        }
        with Flask(__name__).test_request_context(
            "/createZoomMeeting", method="OPTIONS", headers=headers
        ):
            response = createZoomMeeting(request)
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.headers["Access-Control-Allow-Origin"], origin)
        self.assertIn("POST", response.headers["Access-Control-Allow-Methods"])
        allowed = response.headers["Access-Control-Allow-Headers"].lower()
        self.assertIn("authorization", allowed)
        self.assertIn("content-type", allowed)
        self.connect.assert_not_called()

    def test_requires_firebase_login(self):
        self.request.auth = None
        with self.assertRaises(https_fn.HttpsError) as error:
            self.call(self.request)
        self.assertEqual(
            error.exception.code, https_fn.FunctionsErrorCode.UNAUTHENTICATED
        )
        self.assertIsNone(error.exception.details)
        self.connect.assert_not_called()

    def test_invalid_input_never_reaches_zoom(self):
        for data in (
            None,
            {},
            {**self.data, "access_token": "x\r\ny"},
            {**self.data, "meeting": {**self.meeting, "type": 1}},
            {**self.data, "meeting": {**self.meeting, "type": 8}},
            {**self.data, "meeting": {**self.meeting, "duration": False}},
            {**self.data, "meeting": {**self.meeting, "start_time": "invalid"}},
        ):
            self.request.data = data
            with self.assertRaises(https_fn.HttpsError) as error:
                self.call(self.request)
            self.assertEqual(
                error.exception.code, https_fn.FunctionsErrorCode.INVALID_ARGUMENT
            )
        self.connect.assert_not_called()

    def test_scheduled_meeting_uses_fixed_endpoint_and_only_returns_join_data(self):
        self.meeting.update(settings={"alternative_hosts": "other"}, user_id="other")
        expected = {"join_url": "https://zoom.us/j/123", "password": "abc"}
        self.reply(201, {**expected, "start_url": "private", "host_email": "private"})
        self.assertEqual(self.call(self.request), expected)
        self.connect.assert_called_once_with("api.zoom.us", timeout=20)
        args = self.connection.request.call_args
        self.assertEqual(args.args, ("POST", "/v2/users/me/meetings"))
        self.assertEqual(args.kwargs["headers"]["Authorization"], "Bearer test-token")
        payload = json.loads(args.kwargs["body"])
        self.assertNotIn("user_id", payload)
        self.assertNotIn("access_token", payload)
        self.assertEqual(
            payload["settings"],
            {"join_before_host": True, "jbh_time": 0, "waiting_room": False},
        )
        self.assertEqual(payload["topic"], self.meeting["topic"])
        self.connection.close.assert_called_once()

    def test_recurring_meetings_keep_ordered_occurrence_ids(self):
        for kind, day in [(1, None), (2, 5)]:
            repeat = {"type": kind, "repeat_interval": 1, "end_times": 2}
            self.meeting.update(type=8, recurrence={**repeat, "weekly_days": day})
            self.reply(
                201,
                {
                    "join_url": "https://zoom.us/j/123",
                    "occurrences": [
                        {"occurrence_id": "20", "extra": 1},
                        {"occurrence_id": "10"},
                    ],
                },
            )
            self.assertEqual(
                self.call(self.request)["occurrences"],
                [{"occurrence_id": "20"}, {"occurrence_id": "10"}],
            )
            sent = json.loads(self.connection.request.call_args.kwargs["body"])
            if day:
                repeat["weekly_days"] = str(day)
            self.assertEqual(sent["recurrence"], repeat)

    def test_only_a_zoom_401_requests_refresh(self):
        codes = https_fn.FunctionsErrorCode
        for status, code in [
            (401, codes.UNAUTHENTICATED),
            (403, codes.PERMISSION_DENIED),
            (400, codes.INVALID_ARGUMENT),
            (429, codes.RESOURCE_EXHAUSTED),
            (503, codes.UNAVAILABLE),
            (302, codes.UNAVAILABLE),
            (201, codes.UNAVAILABLE),
        ]:
            with self.subTest(status=status):
                self.reply(status, {"error": "sensitive upstream message"})
                with self.assertRaises(https_fn.HttpsError) as error:
                    self.call(self.request)
                self.assertEqual(error.exception.code, code)
                self.assertEqual(
                    error.exception.details,
                    "zoom-access-token-rejected" if status == 401 else None,
                )
                self.assertNotIn("sensitive", error.exception.message)

    def test_no_automatic_retry_on_timeout(self):
        self.connection.getresponse.side_effect = TimeoutError
        with self.assertRaises(https_fn.HttpsError) as error:
            self.call(self.request)
        self.assertEqual(error.exception.code, https_fn.FunctionsErrorCode.UNAVAILABLE)
        self.connection.request.assert_called_once()
        self.connection.close.assert_called_once()
