# CELLNET Service Toolkit roadmap (HistoryCleaner repository)

Status: v1.7 CI passed (run 49358608020). v1.8 features and v2.0.0-rc.1 branding committed. Expanded v2 candidate source and fixture CI passed all three jobs (run 49360738750). Live Windows acceptance is required before stable v2.

## v1.1 — targeted privacy
- [x] Office recent files/folders and local pins (v1.0)
- [x] Explorer recent files, Jump Lists and Quick Access reset (v1.0)
- [x] Guided Windows Activity History and Explorer settings (v1.0)
- [x] Run dialog, Paint MRU and RDP recent connection lists (preserve saved credentials)
- [x] Windows Search and clipboard history through supported Settings/UI
- [x] Guided native UI steps for Acrobat, LibreOffice, VLC, Notepad and WinRAR
- [x] 7-Zip File Manager folder/copy history: remove only FolderHistory and CopyHistory values when app is closed; mock test preserves favorites and panel paths
- [ ] Other version-specific direct app history operations where reliable; never delete unsaved sessions or configuration wholesale.

## v1.2 — browsers
- [x] Chrome, Edge, Firefox and Brave standard-profile cache-only cleanup
- [x] Guided native browsing/download history cleanup (do not delete browser databases; preserve cookies, passwords, bookmarks and sessions; explain sync).
- [ ] Validate portable/custom profiles and multi-profile installs; skip unknown layouts.

## v1.3 — space recovery
- [x] Read-only scan with per-category estimates and explicit confirmation
- [x] Age-limited user temp; skip reparse points, inaccessible and locked files
- [x] DirectX shader cache and supported Delivery Optimization cleanup
- [x] Optional age-limited standard NVIDIA and AMD shader cache paths; guided Disk Cleanup for thumbnails and system temp
- [x] Optional NuGet HTTP download cache via supported .NET CLI; no global package removal
- [x] Optional Intel LocalAppData/Intel/ShaderCache cleanup with seven-day age limit; exclude from standard cleanup
- [x] Guided pip cache info/purge and npm cache verify; explicit ownership/location review
- [ ] Validate actual GPU driver layouts; consider additional cache tools only with documented scope
- [x] Guided Storage settings for Recycle Bin, Windows.old and system temp
- [x] Current-user Recycle Bin direct cleanup with separate typed EMPTY authorization (never in standard cleanup)
- [ ] Consider additional direct actions only after acceptance testing
- [x] Supported component store cleanup (no ResetBase); warn to avoid ongoing servicing
- [x] Report logical bytes removed, not falsely equating them with free-space change; display grand total in scan preview

## v1.4 — repair
- [x] DNS flush, print spooler queue reset (all pending jobs lost), Store cache reset
- [x] Dedicated printer menu with read-only printer status and queue counts; no job titles or owners displayed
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
- [x] Read-only installed application hints from uninstall registry, .NET CLI presence and system diagnostic overview
- [x] English/Hungarian menu labels and confirmation text, automatic UI culture selection, in-session language switch and local language override; ASCII JSON escapes for Windows PowerShell 5.1
- [x] Hungarian default independent of OS; translate guided steps and many status/warning messages; fix I/Y confirmation path and localized EMPTY prompt
- [x] Translate cache estimates, report summaries and diagnostic labels; mixed-language reports possible after switching language mid-session
- [ ] Translate remaining dynamic errors and miscellaneous status text; native Windows utility output follows its own language
- [x] Read-only noninteractive local modes: Scan, Inventory, Overview; no CLI deletion or repair
- [x] Best-effort current-user Store detection for Teams and Notepad when Get-AppxPackage is available
- [ ] Portable and broader Store application detection; evaluate explicitly authorized noninteractive mutation separately
- [x] Automated syntax, isolated fixture and deployment smoke test definitions; GPU age limit, refused confirmation and elevation guard cases
- [x] Fix CI workflow validation: operator reported unrecognized matrix.shell in shell field. Replace matrix expression with two explicit jobs using powershell and pwsh. Run 49347141740 passed all three jobs (Windows PowerShell, PowerShell 7, Docker smoke).
- [x] v1.3.0 source CI passes (run 49347278856: PowerShell 5.1, PowerShell 7 and Docker)
- [x] Additional mocked Recycle Bin authorization tests passed (run 49347434250)
- [x] Hungarian dictionary and 7-Zip scoped registry mocks passed (run 49350484281)
- [x] Local CLI / remote-style menu invocation smoke tests passed (run 49350610983)
- [x] v1.5 CI passed (run 49352308765): default-language, real confirmation function with mocked input, Brave cache fixture, both PowerShell editions and Docker
- [x] Manual acceptance matrix and release gate documented in docs/acceptance.md
- [x] v1.6 CI passed (run 49353640804): Intel cache exclusion/age limit, printer diagnostics privacy mocks, both PowerShell editions and Docker
- [ ] Manual disposable-profile acceptance across Windows 10/11 and Office 2021/2024/365
- [ ] Review and tag tested release; deploy deliberately (no auto-update)

## v1.7 — service diagnostics and reporting
- [x] Storage health and optional reliability counters (not full SMART)
- [x] Battery status/capacity where WMI provides it; guided native battery report
- [x] Windows licensing indicators, restart hints, Defender status and update service status
- [x] Device Manager problem codes and adapter link status
- [x] Guided startup app review and Windows Update settings
- [x] Read-only Health CLI mode
- [x] Printable HTML session report, escaped dynamic content and no remote assets
- [x] Expanded diagnostic mock/HTML encoding CI passed (run 49358608020: both PowerShell editions and Docker)
- [ ] Live diagnostic acceptance on physical laptop, SSD/NVMe and USB/RAID storage; compare with native tools
- [x] Optional aggregate before/after system-drive and RAM measurements in HTML reports

## v1.8 / v2 release candidate
- [x] Hardware inventory: CPU, GPU, motherboard, RAM, Windows install date and uptime
- [x] Hotfix and signed-driver inventory
- [x] Opt-in DNS and HTTPS connectivity test, no automatic network requests
- [x] In-memory before/after measurements with separately confirmed HTML inclusion
- [x] Guided file-system checks and system restore point creation
- [x] Rebrand as CELLNET Service Toolkit, preserve original repository, launcher and Docker compatibility
- [x] Candidate CI and expanded mock fixtures passed (run 49360738750)
- [ ] Complete physical-machine and disposable-profile acceptance checklist; record issues and limitations
- [ ] Review and tag stable v2.0.0 after acceptance; no automatic deployment

## Guardrails
Current authorized user only; no telemetry; no credential, account, event log, security tool, restore point, user document or Downloads deletion; no generic registry cleaner or debloat. No recursive deletion through reparse points. Never kill apps automatically. Separate history/pin/repair actions from standard cache cleanup. Preview file deletions, report errors, use supported APIs where practical. Do not claim secure erasure or cloud-history deletion.
