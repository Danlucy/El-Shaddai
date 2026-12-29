import base64
import inspect
import io
import json
import os
from types import SimpleNamespace
import unittest
from unittest.mock import patch
from urllib.parse import parse_qs
from urllib.error import HTTPError, URLError

from firebase_functions import https_fn
from src.zoom_oauth import CONFIDENTIAL_CLIENT_ID, zoomOAuthToken


class ZoomOAuthTests(unittest.TestCase):
    def setUp(self):
        self.call = inspect.unwrap(zoomOAuthToken)
        self.data = {
            "client_id": "tFVInLKQUez_GgvV3PTg",
            "grant_type": "authorization_code",
            "redirect_uri": "http://127.0.0.1:7537/auth.html",
            "code": "test-code",
            "code_verifier": "a" * 43,
        }

    def request(self, auth=True):
        return SimpleNamespace(data=self.data, auth=object() if auth else None)

    def test_requires_firebase_login(self):
        with patch("src.zoom_oauth.urlopen") as upstream:
            with self.assertRaises(https_fn.HttpsError):
                self.call(self.request(False))
            upstream.assert_not_called()

    def test_rejects_other_clients_redirects_grants_and_invalid_verifiers(self):
        for key, value in [("client_id", "other"), ("redirect_uri", "https://evil.test"),
                           ("grant_type", "client_credentials"), ("code_verifier", "short")]:
            with self.subTest(key=key), patch("src.zoom_oauth.urlopen") as upstream:
                original = self.data[key]
                self.data[key] = value
                with self.assertRaises(https_fn.HttpsError):
                    self.call(self.request())
                upstream.assert_not_called()
                self.data[key] = original

    def test_exchanges_with_fixed_zoom_endpoint_without_secret(self):
        response = {"access_token": "token", "refresh_token": "refresh", "expires_in": 3600}
        with patch("src.zoom_oauth.urlopen", return_value=io.BytesIO(json.dumps(response).encode())) as upstream:
            self.assertEqual(self.call(self.request()), response)
            request = upstream.call_args.args[0]
            self.assertEqual(request.full_url, "https://zoom.us/oauth/token")
            self.assertNotIn("Authorization", request.headers)
            self.assertEqual(parse_qs(request.data.decode())["code_verifier"], ["a" * 43])

    def test_refresh_sends_only_allowed_fields(self):
        self.data = {"client_id": "tFVInLKQUez_GgvV3PTg", "grant_type": "refresh_token",
                     "refresh_token": "refresh", "url": "https://evil.test"}
        response = {"access_token": "token", "refresh_token": "next", "expires_in": 3600}
        with patch("src.zoom_oauth.urlopen", return_value=io.BytesIO(json.dumps(response).encode())) as upstream:
            self.call(self.request())
            body = parse_qs(upstream.call_args.args[0].data.decode())
            self.assertEqual(set(body), {"client_id", "grant_type", "refresh_token"})

    def test_upstream_errors_do_not_echo_secrets(self):
        with patch("src.zoom_oauth.urlopen", side_effect=HTTPError("url", 400, "secret", {}, None)):
            with self.assertRaises(https_fn.HttpsError) as error:
                self.call(self.request())
            self.assertNotIn("secret", error.exception.message)

    def refresh_error(self, upstream_error):
        """Refresh against a failing Zoom and return the callable error code."""
        self.data = {"client_id": "tFVInLKQUez_GgvV3PTg", "grant_type": "refresh_token",
                     "refresh_token": "refresh"}
        with patch("src.zoom_oauth.urlopen", side_effect=upstream_error):
            with self.assertRaises(https_fn.HttpsError) as error:
                self.call(self.request())
        return error.exception.code

    def test_only_a_refused_sign_in_asks_the_app_to_reconnect(self):
        # The apps delete the stored Zoom sign-in on FAILED_PRECONDITION.
        codes = https_fn.FunctionsErrorCode
        refused = b'{"reason":"Invalid refresh token","error":"invalid_grant"}'
        wrong_secret = b'{"reason":"Invalid client_id or client_secret","error":"invalid_client"}'
        for name, status, body, expected in [
            ("refused token", 400, refused, codes.FAILED_PRECONDITION),
            ("refused token, 401", 401, refused, codes.FAILED_PRECONDITION),
            ("refused, unreadable body", 400, b"<html>", codes.FAILED_PRECONDITION),
            ("wrong client secret", 400, wrong_secret, codes.INTERNAL),
            ("rate limited", 429, b"", codes.UNAVAILABLE),
            ("Zoom error", 500, b"", codes.UNAVAILABLE),
            ("Zoom outage", 503, b"<html>", codes.UNAVAILABLE),
        ]:
            with self.subTest(name):
                error = HTTPError("url", status, "message", {}, io.BytesIO(body))
                self.assertEqual(self.refresh_error(error), expected)
        with self.subTest("offline"):
            self.assertEqual(self.refresh_error(URLError("down")), codes.UNAVAILABLE)

    def confidential_refresh(self):
        self.data = {"client_id": CONFIDENTIAL_CLIENT_ID, "grant_type": "refresh_token",
                     "refresh_token": "refresh"}
        response = {"access_token": "token", "refresh_token": "next", "expires_in": 3600}
        with patch("src.zoom_oauth.urlopen", return_value=io.BytesIO(json.dumps(response).encode())) as upstream:
            try:
                self.call(self.request())
            finally:
                self.upstream = upstream

    def test_confidential_client_authenticates_with_the_managed_secret(self):
        with patch.dict(os.environ, {"ZOOM_CLIENT_SECRET": "managed-secret\n"}):
            self.confidential_refresh()
        request = self.upstream.call_args.args[0]
        scheme, _, credentials = request.headers["Authorization"].partition(" ")
        self.assertEqual(scheme, "Basic")
        self.assertEqual(base64.b64decode(credentials).decode(),
                         f"{CONFIDENTIAL_CLIENT_ID}:managed-secret")
        self.assertNotIn("managed-secret", request.data.decode())

    def test_missing_secret_fails_without_calling_zoom(self):
        with patch.dict(os.environ):
            os.environ.pop("ZOOM_CLIENT_SECRET", None)
            with self.assertRaises(https_fn.HttpsError) as error:
                self.confidential_refresh()
        self.assertEqual(error.exception.code, https_fn.FunctionsErrorCode.INTERNAL)
        self.upstream.assert_not_called()

    def test_deployment_binds_the_secret_to_this_function(self):
        secrets = zoomOAuthToken.__firebase_endpoint__.secretEnvironmentVariables
        self.assertEqual([secret["key"] for secret in secrets], ["ZOOM_CLIENT_SECRET"])


if __name__ == "__main__":
    unittest.main()
