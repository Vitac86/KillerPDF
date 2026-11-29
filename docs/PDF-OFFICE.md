# PDF Office: fork roadmap

Base: KillerPDF 1.9.8, GPL-3.0. Preserve original copyright, LICENSE, notices and engine. Keep upstream main unchanged; work on pdf-office/offline-rebrand.

## Changes in this branch
- Red PDF icon: app ICO, document ICO, PNG and editable SVG.
- Visible primary app name and assembly metadata: PDF Office. Internal namespaces, engine identifiers, storage paths and launcher filename intentionally unchanged pending compatibility review.
- In-app release checking and download disabled at the service boundary, including About checks. External browser links and remote PDF handoff are disabled.

- OCR: build preparation fetches pinned Tesseract best English/Russian data; resources embed into the executable. Other models may be imported from local files; runtime download client refuses network. CLI download of missing data is disabled; manually copy other models into the app's tessdata directory.

- Removed the crash-report button that passed exception text to a public GitHub URL. Local logs remain available and may still contain sensitive data.
- Disabled ONNX Runtime telemetry via process environment and C# API before OCR inference. The official native package may still contain telemetry implementation code; a no-telemetry native build and runtime traffic test remain release gates.
- Separated primary named pipe, image-conversion IPC, main settings, native OCR cache, portable data and launcher extraction root from upstream. Automatic URL protocol registration removed. Installer, file associations and other integration identifiers still require review.
- Remote TSA requests fail explicitly before signing; ordinary local signatures remain supported. CMS supplies only locally available chain certificates. Existing signature inspection uses offline certificate revocation and disables downloads.

## Remaining gates
- Review all visible strings, custom theme wordmarks, shell and installer branding.
- Validate embedded OCR models and local imports on Windows, including CLI and watched folders.
- Network audit: native ONNX Runtime no-telemetry build; all native/transitive dependencies, operating-system services, crypto providers, network drives, PDF actions and launcher/helper processes. Do not deploy the upstream landing site (web analytics).
- Verify build and functional regressions on Windows 10/11; verify process-tree traffic with network monitoring and deny-by-default firewall. Offline certificate checks must report unavailable/unknown evidence rather than valid.
- Windows CI, dependency inventory, portable artifact plus matching source archive and SHA256. No upstream secrets, signing identity or automatic upstream releases.

Not a security certification. No runtime network traffic or Windows tests have been observed yet.

See [privacy validation and fixed-path package instructions](PRIVACY-VALIDATION.md) for the candidate's security gates and firewall limitations.
