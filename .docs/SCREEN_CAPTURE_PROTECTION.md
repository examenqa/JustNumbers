# Screen capture protection

JustNumbers enables screen capture protection by default. The setting is stored
locally with the encrypted-ledger security configuration and is available under
Settings > App lock > Prevent screen capture.

## Platform behavior

- Windows: the top-level window uses `WDA_EXCLUDEFROMCAPTURE`. Compliant Windows
  capture APIs omit the window. Microsoft documents this as best-effort window
  content protection, not DRM.
- Android: the activity uses `FLAG_SECURE`, which blocks screenshots, recording,
  casting to non-secure displays, and recent-app imagery.
- iOS: the app observes active capture and covers its windows during recording,
  mirroring, and screen sharing. iOS does not expose an equivalent reliable
  still-screenshot blocking flag.

Protection is set before the first visible frame on Windows and Android. After
the local security configuration loads, the native runner receives the user's
persisted choice through `app.justnumbers/screen_capture_protection`.

## Lifecycle behavior

Stabilization Phase 6 connects Windows workstation lock/disconnect and suspend
notifications to the configured sleep/session-lock policy. Settings shows whether
Windows session notification registration succeeded; resume retries registration.
Native C++ builds and mocked-message tests pass. Physical session/suspend/RDP and
capture timing remain unverified, so this is not a guarantee against every capture.

An ordinary desktop focus change no longer shows the privacy shield. It starts
the configured auto-lock grace period so users can consult spreadsheets or other
applications. Hidden, paused, minimized, detached, and app-switcher states still
cover financial content immediately.

## Limits

Capture protection cannot stop a physical camera, a compromised operating
system, privileged malware, or unsupported capture implementations. It should be
described as defense in depth.

## Sharing financial information

The Reports screen exports the selected factual period to a user-chosen local
CSV file. PDF/image export and field-level redaction are not currently offered;
those controls should be added explicitly rather than weakening native capture
protection.
