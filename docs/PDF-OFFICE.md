# PDF Office: fork roadmap

Base: KillerPDF 1.9.8, GPL-3.0. Preserve original copyright, LICENSE, notices and engine. Keep upstream main unchanged; work on pdf-office/offline-rebrand.

## Changes in this branch
- Red PDF icon: app ICO, document ICO, PNG and editable SVG.
- Visible primary app name and assembly metadata: PDF Office. Internal namespaces, engine identifiers, storage paths and launcher filename intentionally unchanged pending compatibility review.
- In-app release checking and download disabled at the service boundary, including About checks. Manual web links remain.

## Remaining gates
- Review all visible strings, custom theme wordmarks, shell and installer branding.
- Local OCR: bundle pinned eng/rus models, support offline import of other models, prevent runtime model downloads.
- Network audit: external PDF URL opening, timestamp authority (document hash), certificate revocation/AIA, signature verification, external links and PDF actions, launcher/helper processes, native and transitive dependencies; review upstream website analytics separately, do not deploy upstream landing pages.
- Verify build and functional regressions on Windows 10/11; verify process-tree traffic with network monitoring and deny-by-default firewall. Offline certificate checks must report unavailable/unknown evidence rather than valid.
- Windows CI, dependency inventory, portable artifact plus matching source archive and SHA256. No upstream secrets, signing identity or automatic upstream releases.

Not a security certification. No runtime network traffic or Windows tests have been observed yet.
