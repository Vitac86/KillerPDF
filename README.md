# PDF Office for Windows x64

## Portable edition

Extract the ZIP into a writable folder and run `PDF-Office-Portable.exe` as a standard user.
The portable build includes the x64 .NET 10 Desktop Runtime. Its bootstrapper uses Windows'
.NET Framework 4.8. No setup, elevation or machine-wide .NET 10 installation is required.
The launcher extracts verified files under the current user profile for each session.
Keep the adjacent `PDFOffice-Data` folder private as it may contain signatures and settings.
This build is unsigned. Follow your organization's software policy.

To build it locally on Windows with the SDK selected by global.json, run

```powershell
.\build\build-portable.ps1 -Configuration Release -PackageKind Portable
.\build\Test-GuiStartup.ps1 -ExePath 'bin\Release\net10.0-windows\publish\KillerPDF-Portable.exe'
```

The portable workflow validates the runtime and tests both the inner app and the delivered
launcher before archiving the executable with its license and corresponding source.
Rebuild to pick up .NET servicing updates.

## Standard installer and project background

A minimally modified fork of KillerPDF 1.9.8 by Steve the Killer (GPL-3.0 application; MPL-2.0 engine). Neutral red PDF icon, primary display name, disabled in-app update checks, explicit ONNX Runtime telemetry opt-out, and a blank issue form rather than a URL containing crash details. Original editing, URL downloads, links, OCR downloads, electronic signatures, TSA and certificate verification are retained.

This is an unsigned development installer. Primary product folders, settings, uninstall entry, IPC, ProgIDs, URL protocol and preview/Explorer COM identities have been separated. Internal executable filenames and legacy integration paths remain; do not install alongside the original until coexistence is validated. The fork uses pdfoffice:// for browser handoff; the original browser extension may still use killerpdf://. Some internal labels may still use the upstream name. The standard installer requires the Windows .NET 10 Desktop Runtime x64 if not already installed. No independent binary or network audit has been completed.

The ordinary Light and Dark themes now use a neutral office palette and standard Windows UI fonts. Other original themes remain available. No change to PDF processing features.

## Build the standard installer

Install the SDK selected by global.json and the Windows Desktop Runtime if needed, then run from the repository root:

```powershell
.\build\build-portable.ps1 -Configuration Release -PackageKind Installer
```

Output: `bin\Release\net10.0-windows\publish\KillerPDF.exe`. The PDF Office Installer GitHub Actions workflow packages it as PDF-Office-Setup.exe.

## Upstream documentation

<p align="center">
  <a href="https://killerpdf.net"><img src="docs/wordmark.png" height="180" alt="KillerPDF wordmark: a free, open-source PDF editor for Windows"></a>
</p>

# KillerPDF 1.9

KillerPDF is a free, open-source PDF editor for Windows. Read, annotate, edit, organize, sign, redact and convert documents in one app, locally and without an account. Version 1.9 runs on KillerPDF's own PDF engine for rendering, text extraction, editing and document processing.

<p align="center">
  <a href="docs/readme-two-page.png"><img src="docs/readme-two-page.png" width="49%" alt="A six-page guide open in Two-Page view with the Dark theme, the page strip on the left and the full toolbar across the top"></a>
  <a href="docs/readme-markup.png"><img src="docs/readme-markup.png" width="49%" alt="A handwritten-style text box added to a page, with the text tool's font, size, color and Edit paragraph bar docked above it"></a>
  <a href="docs/readme-compare.png"><img src="docs/readme-compare.png" width="49%" alt="Two versions of a guide compared side by side with the changed photo outlined in both panes"></a>
  <a href="docs/readme-sidebar-top.png"><img src="docs/readme-sidebar-top.png" width="49%" alt="The page strip docked across the top of the window with the Greed theme"></a>
</p>

## What you can do

- Read documents in tabs or split panes, search text, follow bookmarks, and inspect comments, attachments, layers and signatures. Dock the sidebar on any side of the window, put the tabs at the top or the bottom, drag a tab into another KillerPDF window, and bring back your open tabs at launch.
- Read EPUB books and DjVu scans without converting them first, and turn either into a PDF when you want one.
- Add text, drawings, highlights, shapes, stamps, images, measurements and reusable signatures. Edit a page's own text line by line or by paragraph, or change matching text everywhere with Find and Replace. Select, move and resize the pictures in a PDF, or lift part of a scan out with Extract Image.
- Merge files in the order you choose, split, extract, reorder, rotate, crop, resize and straighten pages. Compare two documents side by side with the changes marked.
- Run OCR on scans, review the recognized words, and save searchable copies or convert a scan into real text.
- Export to Word, Excel, PowerPoint, HTML, Markdown, text, JSON, EPUB or page images, and review detected tables before they go to XLSX or CSV. Convert Word and Excel files to PDF.
- Create and fill forms, recognize fields, flatten forms, and exchange form data and comments through FDF or XFDF.
- Redact by area, text search or sensitive-data pattern, verify the result, and save a separate redacted copy.
- Protect copies with passwords or certificate recipients. Sign PDFs and inspect signature integrity, certificate chains, timestamps and later changes.
- Check documents with Preflight, including PDF/UA-1 and PDF/UA-2 accessibility checks. Repeat work with guided tasks, macros, watched folders, data merge and the command line.
- View pages color-managed on monitors with a color profile, proof a document against a printer profile, and print with a printer profile.
- Preview PDFs in File Explorer and classic Outlook with an installed copy, with scrolling, zoom and a button that opens the file in KillerPDF.
- Choose from 14 themes and 22 interface languages, customize shortcuts and right-click cards, and scale the whole interface.

Source-text and paragraph editing work on supported layouts and fonts; scanned pages need OCR first. Exported Office files can change layout, so review them before sharing. Signature reports tell failed checks apart from evidence that is unavailable or has not been checked.

## Get KillerPDF

Downloads and the [user guide](https://killerpdf.net/help) are at [killerpdf.net](https://killerpdf.net). Install it, run the portable package, or get it from the Microsoft Store, Chocolatey or WinGet. The [release assets](https://github.com/SteveTheKiller/KillerPDF/releases) include every package and the source archives. KillerPDF needs Windows 10 or later. OCR language models download separately from inside the app.

## Build and test

Use Windows and the .NET SDK selected by [global.json](global.json).

```powershell
dotnet restore KillerPDF.csproj
dotnet build KillerPDF.csproj -c Release
dotnet test engine/KillerPdf.Engine.Tests/KillerPdf.Engine.Tests.csproj
dotnet test KillerPDF.Tests/KillerPDF.Tests.csproj
```

A few app tests open WPF windows. Run them on an unlocked desktop and follow the prerequisites in the [UI smoke guide](tests/KillerPDF.UiSmoke/README.md). Build and test one checkout at a time.

- [Application changelog](CHANGELOG.md)
- [Contributing](CONTRIBUTING.md)
- [Engine documentation](engine/README.md)
- [Engine changelog](engine/CHANGELOG.md)
- [Translation guide](TRANSLATING.md)

## License

KillerPDF is licensed under GPLv3. See [LICENSE](LICENSE) and the [corresponding-source archive](https://github.com/SteveTheKiller/KillerPDF/releases/download/v1.9.8/KillerPDF-1.9.8-src.zip). Third-party licenses and notices ship in the application payload.
