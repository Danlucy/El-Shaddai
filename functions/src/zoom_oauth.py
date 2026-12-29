"""Authenticated Zoom token transport for the mobile and web apps.

It keeps the Zoom client secret off devices, and gives browsers a way to reach
Zoom's token endpoint, which does not enable CORS.
"""

import base64
import json
import re
from urllib.error import HTTPError, URLError
from urllib.parse import urlencode
from urllib.request import Request, urlopen

from firebase_functions import https_fn, logger
from firebase_functions.params import SecretParam


CLIENT_REDIRECTS = {
    "OLnqfeWuS1yQDh2alJOTQ": {
        "https://daniel-ong.com/zoom-login-successful/",
        "https://daniel-ong.com/zoom-login-successful",
        "https://daniel-ong.com/",
        "https://daniel-ong.com",
    },
    "tFVInLKQUez_GgvV3PTg": {"http://127.0.0.1:7537/auth.html"},
    "jotNDwMdQ1uqVCjfqqmz7w": {
        "https://247.elshaddaiprayeraltar.asia/auth.html"
    },
}

# Both apps sign in with this confidential client. Zoom requires its secret on
# every token request, so the value is read from Secret Manager at call time and
# must never appear in source or in an app build.
CONFIDENTIAL_CLIENT_ID = "OLnqfeWuS1yQDh2alJOTQ"
ZOOM_CLIENT_SECRET = SecretParam("ZOOM_CLIENT_SECRET")


def _invalid():
    raise https_fn.HttpsError(
        https_fn.FunctionsErrorCode.INVALID_ARGUMENT,
        "Invalid Zoom token request.",
    )


def _misconfigured() -> https_fn.HttpsError:
    return https_fn.HttpsError(
        https_fn.FunctionsErrorCode.INTERNAL,
        "Zoom sign-in is not set up correctly. Please contact an admin.",
    )


def _confidential_authorization() -> str:
    # A secret piped in from a file or shell often carries a trailing newline.
    secret = ZOOM_CLIENT_SECRET.value.strip()
    if not secret:
        logger.error("ZOOM_CLIENT_SECRET is not set")
        raise _misconfigured()
    credentials = f"{CONFIDENTIAL_CLIENT_ID}:{secret}".encode("utf-8")
    return f"Basic {base64.b64encode(credentials).decode('ascii')}"


def _zoom_error_code(error: HTTPError) -> str | None:
    """Return the OAuth error code in Zoom's reply, such as "invalid_grant"."""
    try:
        body = json.loads(error.read())
    except (OSError, ValueError):
        return None
    code = body.get("error") if isinstance(body, dict) else None
    return code if isinstance(code, str) else None


def _upstream_error(error: HTTPError) -> https_fn.HttpsError:
    """Separate a sign-in Zoom refused from a fault on Zoom's side or ours.

    The apps delete the stored Zoom sign-in on FAILED_PRECONDITION, so that code
    is reserved for a refused authorization code or refresh token. Zoom answers
    a wrong client secret with HTTP 400 as well; only the body tells them apart.
    """
    zoom_error = _zoom_error_code(error)
    if error.code in (400, 401) and zoom_error != "invalid_client":
        return https_fn.HttpsError(
            https_fn.FunctionsErrorCode.FAILED_PRECONDITION,
            "Zoom rejected the login or refresh. Please reconnect Zoom.",
        )
    logger.error(
        "Zoom token request failed", status=error.code, zoom_error=zoom_error
    )
    if zoom_error == "invalid_client":
        return _misconfigured()
    return https_fn.HttpsError(
        https_fn.FunctionsErrorCode.UNAVAILABLE,
        "Zoom is unavailable. Please try again.",
    )


@https_fn.on_call(
    region="asia-southeast1", max_instances=5, secrets=[ZOOM_CLIENT_SECRET]
)
def zoomOAuthToken(request: https_fn.CallableRequest) -> dict:
    if request.auth is None:
        raise https_fn.HttpsError(
            https_fn.FunctionsErrorCode.UNAUTHENTICATED,
            "Sign in to El Shaddai before connecting Zoom.",
        )
    data = request.data
    if not isinstance(data, dict):
        _invalid()
    client = data.get("client_id")
    if not isinstance(client, str) or client not in CLIENT_REDIRECTS:
        _invalid()
    grant = data.get("grant_type")
    payload = {"client_id": client, "grant_type": grant}
    if grant == "authorization_code":
        redirect = data.get("redirect_uri")
        verifier = data.get("code_verifier")
        code = data.get("code")
        if (not isinstance(redirect, str) or redirect not in CLIENT_REDIRECTS[client]
                or not isinstance(verifier, str)
                or not re.fullmatch(r"[A-Za-z0-9._~-]{43,128}", verifier)
                or not isinstance(code, str) or not 1 <= len(code) <= 4096):
            _invalid()
        payload.update(redirect_uri=redirect, code_verifier=verifier, code=code)
    elif grant == "refresh_token":
        token = data.get("refresh_token")
        if not isinstance(token, str) or not 1 <= len(token) <= 8192:
            _invalid()
        payload["refresh_token"] = token
    else:
        _invalid()

    headers = {"Content-Type": "application/x-www-form-urlencoded"}
    if client == CONFIDENTIAL_CLIENT_ID:
        headers["Authorization"] = _confidential_authorization()

    upstream = Request(
        "https://zoom.us/oauth/token",
        data=urlencode(payload).encode("utf-8"),
        headers=headers,
        method="POST",
    )
    try:
        with urlopen(upstream, timeout=20) as response:
            result = json.load(response)
    except HTTPError as error:
        raise _upstream_error(error) from error
    except (URLError, TimeoutError, ValueError) as error:
        raise https_fn.HttpsError(
            https_fn.FunctionsErrorCode.UNAVAILABLE,
            "Zoom is unavailable. Please try again.",
        ) from error
    if (not isinstance(result, dict)
            or not isinstance(result.get("access_token"), str)
            or not isinstance(result.get("refresh_token"), str)
            or not isinstance(result.get("expires_in"), (int, float))):
        raise https_fn.HttpsError(
            https_fn.FunctionsErrorCode.INTERNAL, "Invalid Zoom token response."
        )
    # Never log or persist OAuth codes, verifiers or tokens in the function.
    return {key: result[key] for key in ("access_token", "refresh_token", "expires_in")}
