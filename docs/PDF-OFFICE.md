# PDF Office: fork roadmap

Base: KillerPDF 1.9.8, GPL-3.0. Preserve original copyright, LICENSE, notices and engine. Keep upstream main unchanged; work on pdf-office/offline-rebrand.

## Changes in this branch
- Red PDF icon: app ICO, document ICO, PNG and editable SVG.
- Visible primary app name and assembly metadata: PDF Office. Internal namespaces, engine identifiers, storage paths and launcher filename intentionally unchanged pending compatibility review.
- In-app release checking and download disabled at the service boundary, including About checks. Manual web links remain.

- OCR: build preparation fetches pinned Tesseract best English/Russian data; resources embed into the executable. Other models may be imported from local files; runtime download client refuses network. CLI download of missing data is disabled; manually copy other models into the app's tessdata directory.

## Remaining gates
- Review all visible strings, custom theme wordmarks, shell and installer branding.
- Validate embedded OCR models and local imports on Windows, including CLI and watched folders.
- Network audit: external PDF URL opening, timestamp authority (document hash), certificate revocation/AIA, signature verification, external links and PDF actions, launcher/helper processes, native and transitive dependencies; review upstream website analytics separately, do not deploy upstream landing pages.
- Verify build and functional regressions on Windows 10/11; verify process-tree traffic with network monitoring and deny-by-default firewall. Offline certificate checks must report unavailable/unknown evidence rather than valid.
- Windows CI, dependency inventory, portable artifact plus matching source archive and SHA256. No upstream secrets, signing identity or automatic upstream releases.

Not a security certification. No runtime network traffic or Windows tests have been observed yet.
