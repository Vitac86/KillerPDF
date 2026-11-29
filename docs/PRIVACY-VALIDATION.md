# PDF Office — privacy validation (development)

## Source review and remaining controls

The app is a GPL-3.0 fork of KillerPDF; the underlying engine uses MPL-2.0. Preserve both licenses and all original notices.

| Component | Reviewed status |
| --- | --- |
| App update service | Runtime release check/download disabled |
| OCR model service | Runtime downloads disabled; build uses pinned English/Russian Tesseract models |
| PDF/EPUB external links and remote PDF handoff | External launches and URL downloads blocked in reviewed GUI code |
| Crash report | Public GitHub error-report link removed; logs stay local and may contain sensitive data |
| TSA and certificates | Remote TSA refused, reviewed X509 chain paths use local caches / no downloads. Local verification may be incomplete |
| ONNX Runtime 1.32.0 | Local CPU inference; process environment and DisableTelemetryEvents API added. Official native binary still includes telemetry; build from audited source with --no_telemetry before claiming telemetry-free code |
| Tesseract, Leptonica, NTwain, OpenJPEG | Local-purpose native libraries; no comprehensive source/binary audit yet. TWAIN drivers may use network devices |
| .NET / WPF / OS / crypto providers | Can interact with Windows services, shell and network storage; firewall per app alone is not a complete boundary |
| Upstream landing site | Contains analytics; do not deploy |

## Candidate artifacts

The CI emits an unsigned self-extracting portable EXE and a fixed-path ZIP after the tests. The fixed path is preferable for firewall rules: the original portable launcher extracts the child executable to a new random directory every launch, so blocking the outer EXE alone is insufficient. The fixed-path payload runs the self-contained KillerPDF.App.exe directly.

Use a disconnected Windows VM or an isolated environment approved by IT; do not use confidential documents during qualification. No need to run the app as administrator.

1. Verify the SHA-256 manifest and source commit. Extract the fixed-path ZIP to a new local folder (not a network share or a cloud-sync directory). Do not start the editor yet.
2. From administrator PowerShell in that folder run .\Protect-PdfOffice.ps1. It adds named per-executable inbound/outbound block rules and verifies them in ActiveStore. It does not alter default firewall policy. Enterprise group policy may require IT approval. Close elevated PowerShell.
3. In a normal user session, launch KillerPDF.App.exe. Test reading, editing, saving, conversion, OCR with English and Russian, signing with a local certificate and redaction. Exercise About, missing OCR languages, external links and timestamp requests. Verify that links and remote downloads are refused.
4. Capture process tree, DNS, TCP/UDP, ETW and Windows service activity via an isolated monitor (e.g. Wireshark plus Windows event tracing). Compare with an idle baseline; never capture real client PDFs. Check native libraries, printing, network paths, crash dialogs, startup, shutdown and helpers.
5. If moving the folder, apply new rules before opening. Do not assume blocking only the self-extracting launcher protects the child. Network paths, spoolers, browser/OS services and cloud KSPs remain outside app-scoped firewall guarantees.

A successful build and tests do not certify no data egress. Require no-telemetry ONNX build provenance, full dependency review, verified local-only test matrix and security approval before production.
