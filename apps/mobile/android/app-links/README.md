# Zoom OAuth Android App Link

Upload `assetlinks.json` unchanged to:

`https://daniel-ong.com/.well-known/assetlinks.json`

The server must return the file directly over HTTPS with a successful `200`
response and without a redirect.

Keep both SHA-256 fingerprints in `sha256_cert_fingerprints`:

- `3B:DC:22…` is the Google Play app signing key, used by installs from the
  Play Store. It is shown in Play Console under **App signing key certificate**.
- `08:A6:B5…` is the upload key configured by `android/key.properties`, used by
  debug and release builds installed from a computer.

If a build's key is missing from the live file, Android does not hand the Zoom
redirect to the app and the browser stays on the login-successful page.
