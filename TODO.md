# HistoryCleaner roadmap

Status: v1.1.0 menu verified by operator on Windows 11 build 26300 with Microsoft 365. v1.2.0 development code committed; Earlier CI runs reported failure without exposed job details; latest validation and disposable Windows profile acceptance remain pending. Checked items denote implementation, not live verification.

## v1.1 — targeted privacy
- [x] Office recent files/folders and local pins (v1.0)
- [x] Explorer recent files, Jump Lists and Quick Access reset (v1.0)
- [x] Guided Windows Activity History and Explorer settings (v1.0)
- [x] Run dialog, Paint MRU and RDP recent connection lists (preserve saved credentials)
- [x] Windows Search and clipboard history through supported Settings/UI
- [x] Guided native UI steps for Acrobat, LibreOffice, VLC, Notepad and WinRAR
- [ ] 7-Zip and version-specific direct app history operations where reliable; never delete unsaved sessions or configuration wholesale.

## v1.2 — browsers
- [x] Chrome, Edge and Firefox standard-profile cache-only cleanup
- [x] Guided native browsing/download history cleanup (do not delete browser databases; preserve cookies, passwords, bookmarks and sessions; explain sync).
- [ ] Validate portable/custom profiles and multi-profile installs; skip unknown layouts.

## v1.3 — space recovery
- [x] Read-only scan with per-category estimates and explicit confirmation
- [x] Age-limited user temp; skip reparse points, inaccessible and locked files
- [x] DirectX shader cache and supported Delivery Optimization cleanup
- [x] Optional age-limited standard NVIDIA and AMD shader cache paths; guided Disk Cleanup for thumbnails and system temp
- [ ] Intel/other GPU and package-manager caches via scoped/supported methods; validate actual driver layouts
- [x] Guided Storage settings for Recycle Bin, Windows.old and system temp
- [ ] Consider separate direct actions with distinct confirmation (never in safe cleanup)
- [x] Supported component store cleanup (no ResetBase); warn to avoid ongoing servicing
- [x] Report logical bytes removed, not falsely equating them with free-space change

## v1.4 — repair
- [x] DNS flush, print spooler queue reset (all pending jobs lost), Store cache reset
- [x] DISM RestoreHealth and SFC
- [x] Winsock reset (admin, separate confirmation); guided Office Quick Repair, Teams and OneDrive reset
- [ ] Consider direct app repair actions only after acceptance testing and explicit scope checks
- [x] Guided Explorer restart, Windows Update troubleshooter and DISM component store analysis
- [ ] Icon cache repair; consider direct thumbnail repair after testing
- [x] Administrator-only system operations; no automatic elevation under a different user

## v1.5 / v2.0 — technician workflow
- [x] Categorized menu, current user/admin/disk indicator
- [x] Standard safe cleanup (no history, credentials, pins, Recycle Bin or repair operations by default)
- [x] Session-only action summary, no personal filenames in report
- [x] Explicit local text report export (non-elevated, unique file; no personal filenames)
- [ ] English/Hungarian UI, installed application detection, noninteractive mode with explicit confirmation flags
- [x] Automated syntax, isolated fixture and deployment smoke test definitions; GPU age limit, refused confirmation and elevation guard cases
- [ ] Investigate CI failures: runs 49345787597 and 49346648340 reported failure, but connector returned no jobs. Inspect Actions annotations/billing/workflow configuration; do not assume syntax errors or a passing build.
- [ ] Confirm CI passes; manual disposable-profile acceptance across Windows 10/11 and Office 2021/2024/365
- [ ] Review and tag tested release; deploy deliberately (no auto-update)

## Guardrails
Current authorized user only; no telemetry; no credential, account, event log, security tool, restore point, user document or Downloads deletion; no generic registry cleaner or debloat. No recursive deletion through reparse points. Never kill apps automatically. Separate history/pin/repair actions from standard cache cleanup. Preview file deletions, report errors, use supported APIs where practical. Do not claim secure erasure or cloud-history deletion.
