# CELLNET History Cleaner

Interactive local history, cache and maintenance utility for Windows 10 and Windows 11, including Office 2016, 2019, 2021, 2024 and Microsoft 365 (Office 16.0 registry family). Older Office 14.0 and 15.0 local MRU keys are also targeted if present.

The tool runs as the current Windows user, asks before cleaning, and does not target actual documents, activation, email or credentials. It can remove local pinned documents and Quick Access folders. Close Office first. Windows Activity History and Explorer privacy settings require manual confirmation in Windows Settings. Cloud-synced recent items may return. This is visible history cleanup, not a forensic erase or secure disposal tool.

## v1.7.0 development build

The operator verified the HTTPS launcher and v1.1.0 menu on Windows 11 with Microsoft 365. The v1.4.0 CLI/launcher and fixture checks passed ([run 49350610983](https://github.com/Nemeth-Tamas/HistoryCleaner/actions/runs/49350610983)). v1.5.0 added Hungarian defaults and expanded localization. The v1.5.0 code CI passed all three jobs ([run 49352308765](https://github.com/Nemeth-Tamas/HistoryCleaner/actions/runs/49352308765)). v1.6 CI passed ([run 49353640804](https://github.com/Nemeth-Tamas/HistoryCleaner/actions/runs/49353640804)). Check v1.7 CI separately. Test a disposable Windows profile before deploying to customers; see [acceptance checklist](docs/acceptance.md).

| Menu | Functionality |
| --- | --- |
| Privacy and history | Existing Office/Explorer tools, classic Run, Paint and RDP MRU, guided Search/clipboard/Timeline settings |
| Browser cleanup | Cache-only cleanup for standard Chrome, Edge, Firefox and Brave profiles; guided native history UI |
| Disk space | Read-only estimated size scan, user temp older than seven days, DirectX cache, Storage settings, Delivery Optimization and DISM component cleanup |
| Repair | DNS flush, standard print spooler reset, Store reset, DISM RestoreHealth, SFC |
| Standard cleanup | Preview and confirm ordinary cache/temp only; does not automatically clear history, pins, recycle bin, optional vendor GPU caches or run repairs |
| Applications | Guided LibreOffice, VLC, Acrobat, WinRAR, Notepad, Teams, OneDrive and Office repair steps; automatic 7-Zip folder/copy history only |
| Network | DNS flush, separately confirmed admin Winsock reset, guided troubleshooter |
| Session report | In-memory summary and optional local text export to LocalAppData/CELLNET-HistoryCleaner-Reports; no upload |
| Additional disk and maintenance | Optional age-limited NVIDIA/AMD shader caches, guided Disk Cleanup, Explorer restart, Windows Update troubleshooter, DISM AnalyzeComponentStore |
| Optional disk cleanup | Current-user Recycle Bin (requires typing EMPTY), NuGet HTTP cache only; neither included in standard cleanup |
| Diagnostics | Registry and selected current-user Store app hints (Teams and Notepad when Appx queries are available), PowerShell version, RAM and fixed disk capacity, Spooler/Windows Update/BITS status; no serial numbers or product keys |
| Language | Hungarian by default regardless of Windows UI language; L switches to English; translated menus, confirmations, guided instructions and many status messages. Cache estimates, diagnostics and report summaries are also localized. Native command output and some dynamic messages remain in their original language; changing the interface language mid-session may produce a mixed-language report. |

The cache scanner skips reparse points (including ancestors), enumerates only files, and rechecks paths before deleting. These checks are best effort; they are not a security sandbox. Save work and close applications first. Browsers must be closed for cache deletion. Locked files are skipped, old temp files can still be useful, and nonstandard profiles are not scanned. User cache deletion and report export require a non-elevated session. System-wide maintenance requires an already elevated, native-bitness PowerShell session under the intended user, and is never part of standard cleanup. Print queue reset cancels pending print jobs for all users.

Browser history is handled through the native browser UI to avoid corrupting profile databases. Review sync before clearing history. Never select cookies, passwords or autofill unless separately intended.

## References for guided operations

- Teams: https://learn.microsoft.com/en-us/microsoftteams/troubleshoot/teams-administration/clear-teams-cache
- OneDrive: https://support.microsoft.com/en-us/onedrive/reset-onedrive
- Office repair: https://support.microsoft.com/en-gb/office/lifecycle/repair-an-office-application
- Winsock: https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/netsh-winsock
- LibreOffice Start Center: https://help.libreoffice.org/latest/en-US/text/shared/guide/startcenter.html
- WinRAR history: https://www.rarlab.com/rarnew.htm
- Recycle Bin: https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/clear-recyclebin
- NuGet HTTP cache: https://learn.microsoft.com/en-us/nuget/consume-packages/managing-the-global-packages-and-cache-folders
- 7-Zip folder/copy history: https://sourceforge.net/p/sevenzip/discussion/45797/thread/dc2ac53d/
- UI culture: https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.utility/get-uiculture

## Deploy on delta3

Clone via SSH using a configured GitHub key (or clone the public repository via HTTPS):

```sh
git clone git@github.com:Nemeth-Tamas/HistoryCleaner.git ~/HistoryCleaner
cd ~/HistoryCleaner
cp .env.example .env
```

Edit .env: set HISTORY_BIND to delta3's current LAN IP if Nginx Proxy Manager runs in a separate container. Keep loopback if the reverse proxy runs directly on the same host. The default backend port is 18765; check that it is free.

```sh
docker compose config
docker compose up -d --build
docker compose ps
docker compose logs --tail=50
```

The HTTP backend serves the exact PowerShell source at / and /HistoryCleaner.ps1, a SHA-256 digest at /HistoryCleaner.ps1.sha256, and a health check at /healthz. It is not a PowerShell runtime and receives no customer history data.

## Public HTTPS

Production hostname: clean.ntsexp.site. The Cloudflare proxied (orange cloud) record is verified working. DNS-only resolved to the router public IP on the home LAN, which caused WebFig/HTTPS failure because WAN-only forwarding did not match local traffic. No router NAT changes were necessary.

1. In Cloudflare, use a proxied A record named clean pointing to the existing public IPv4 address. Use HTTPS with valid origin TLS (Full (strict)), and avoid browser challenges or access pages for the raw script and health endpoint. Disable caching for this hostname or at least the script/checksum endpoints.
2. In Nginx Proxy Manager, add a public Proxy Host for clean.ntsexp.site, scheme http, delta3's reachable LAN IP and port 18765. Use a valid origin certificate and Force SSL. The deployed delta3 service listens on 0.0.0.0:18765 at operator request; prefer a restricted LAN binding if practical.
3. Do not forward the backend port from the WAN. Restrict its LAN access to trusted sources / the reverse proxy as appropriate.
4. Verify HTTPS returns actual script text, not an HTML login or challenge page.

```sh
curl -fsS https://clean.ntsexp.site/healthz
curl -fsS https://clean.ntsexp.site/ -o /tmp/historycleaner-check.ps1
curl -fsS https://clean.ntsexp.site/HistoryCleaner.ps1.sha256
sha256sum /tmp/historycleaner-check.ps1
```

## Windows usage

Review the source and verify the host before executing remote code. Run in the Windows account being cleaned, not a different admin account.

Convenience launcher, after the hostname and TLS are configured:

```powershell
irm https://clean.ntsexp.site | iex
```

Recommended for first use: download, review, then run locally.

```powershell
$p = Join-Path $env:TEMP 'HistoryCleaner.ps1'
Invoke-WebRequest -UseBasicParsing https://clean.ntsexp.site/HistoryCleaner.ps1 -OutFile $p
Get-FileHash $p -Algorithm SHA256
notepad $p
# Once reviewed, run the file under your normal execution policy:
& $p
```

The served checksum is useful for detecting transfer errors; compare with the reviewed GitHub source for independent integrity verification. HTTPS and a trusted deployment are necessary for the convenience launcher.

## v1.6 additions

- Main menu P: printer diagnostics and repair. Read-only diagnostics list registered printers, their reported status, and pending queue counts; job titles and owners are not displayed or exported. Availability and counts depend on PrintManagement and user permissions.
- Disk menu 7: optional, age-limited Intel shader cache at LocalAppData/Intel/ShaderCache, alongside NVIDIA and AMD. Nonstandard driver layouts are not targeted. Vendor caches remain excluded from standard cleanup.
- Disk menu N: developer cache submenu with existing NuGet HTTP cache action and guided pip cache info/purge and npm cache verify. Review cache ownership and location before using external package-manager commands; npm verify also garbage collects data.
- Disk scans now display a grand total of eligible logical bytes, not a guarantee of recovered disk space.

References: [pip cache](https://pip.pypa.io/en/stable/cli/pip_cache/), [npm cache](https://docs.npmjs.com/cli/v11/commands/npm-cache/), [Unity GPU cache troubleshooting](https://docs.unity.com/engine/6000.3/manual/platform-specific/windows/develop/troubleshoot-gpu-crash).

## v1.7 additions

- Main menu D: advanced, read-only diagnostics. Storage provider health and optional reliability counters, battery status and capacity where available, Windows licensing indicators, pending restart hints, Defender status, Device Manager problem codes, and network adapter link status.
- These are best-effort provider queries, not a full SMART test, malware scan, activation verification, or proof that Windows is up to date. Unavailable data is reported separately. No serials, partial product keys, IP or MAC addresses, or pending file paths are printed by these diagnostics.
- Guided Windows battery report and startup app review, plus Windows Update settings. Native battery reports may contain personal device identifiers and usage history; review before sharing.
- Report menu R > 3 exports a printable, self-contained UTF-8 HTML maintenance report. Like text export, it records session actions and aggregate results, not full diagnostic dumps. Dynamic text is escaped, no external resources are loaded, and export requires confirmation.

## Local read-only command-line modes

Download and review the script first. These modes do not delete files, modify settings, or run repairs and do not pause for input:

```powershell
.\HistoryCleaner.ps1 -Mode Scan
.\HistoryCleaner.ps1 -Mode Inventory
.\HistoryCleaner.ps1 -Mode Overview
.\HistoryCleaner.ps1 -Mode Health
.\HistoryCleaner.ps1 -Language hu
```

The default mode is Menu. Language defaults to hu; en selects English and Auto follows Windows UI culture. The HTTP launcher still defaults to the interactive menu. Destructive actions cannot be selected by command-line arguments.

7-Zip cleanup is limited to the File Manager's two current-user registry values FolderHistory and CopyHistory. It does not remove archive history, archives, preferences, favorites, or panel paths; close 7-Zip first.

## Update

```sh
cd ~/HistoryCleaner
git pull --ff-only
docker compose up -d --build
docker compose ps
```

No automatic deployment or updates: the public script changes only when the operator rebuilds the container. Use a reviewed commit when deploying. CI includes parser checks in Windows PowerShell 5.1 and PowerShell 7, a synthetic cache fixture, and Docker smoke tests. CI has passed v1.4.0 launcher, CLI and localization/registry mock tests. Check v1.5.0 results and live Windows acceptance separately. See TODO.md for remaining work.
