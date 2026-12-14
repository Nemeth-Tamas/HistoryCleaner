# HistoryCleaner roadmap

Status: v1.0 deployed on delta3; HTTPS launcher and menu verified by operator. Cleanup behavior on real Windows profiles still needs acceptance testing.

## v1.1 — targeted privacy
- [x] Office recent files/folders and local pins (v1.0)
- [x] Explorer recent files, Jump Lists and Quick Access reset (v1.0)
- [x] Guided Windows Activity History and Explorer settings (v1.0)
- [ ] Run dialog, Paint MRU and RDP recent connection lists (preserve saved credentials)
- [ ] Windows Search and clipboard history through supported Settings/UI
- [ ] Acrobat, LibreOffice, VLC, Notepad, 7-Zip, WinRAR: research version-specific supported mechanisms; never delete unsaved sessions or configuration wholesale.

## v1.2 — browsers
- [ ] Chrome, Edge and Firefox standard-profile cache-only cleanup
- [ ] Guided native browsing/download history cleanup (do not delete browser databases; preserve cookies, passwords, bookmarks and sessions; explain sync).
- [ ] Validate portable/custom profiles and multi-profile installs; skip unknown layouts.

## v1.3 — space recovery
- [ ] Read-only scan with per-category estimates and explicit confirmation
- [ ] Age-limited user temp; skip reparse points, inaccessible and locked files
- [ ] Windows temp, DirectX and GPU caches, thumbnails, Delivery Optimization, package-manager caches via scoped/supported methods
- [ ] Recycle Bin and Windows.old as separately confirmed actions
- [ ] Supported component store cleanup (no ResetBase); avoid Windows update repair during ongoing servicing
- [ ] Report logical bytes removed, not falsely equating them with free-space change

## v1.4 — repair
- [ ] DNS flush, print spooler queue reset (all pending jobs lost), Store cache reset
- [ ] DISM/SFC, Winsock reset, Office Quick Repair, Teams and OneDrive supported reset
- [ ] Icon/thumbnail repair and Explorer restart, warn about interruptions
- [ ] Administrator-only system operations; no automatic elevation under a different user

## v1.5 / v2.0 — technician workflow
- [ ] Categorized menu, current user/admin/disk indicator
- [ ] Standard safe cleanup (no history, credentials, pins, Recycle Bin or repair operations by default)
- [ ] English/Hungarian UI, app detection, local summary report, noninteractive mode with explicit confirmation flags
- [ ] Automated syntax, isolated fixture and deployment smoke tests; manual disposable-profile acceptance across Windows 10/11 and Office 2021/2024/365
- [ ] Review and tag tested release; deploy deliberately (no auto-update)

## Guardrails
Current authorized user only; no telemetry; no credential, account, event log, security tool, restore point, user document or Downloads deletion; no generic registry cleaner or debloat. No recursive deletion through reparse points. Never kill apps automatically. Separate history/pin/repair actions from standard cache cleanup. Preview file deletions, report errors, use supported APIs where practical. Do not claim secure erasure or cloud-history deletion.
