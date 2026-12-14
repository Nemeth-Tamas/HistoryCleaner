# CELLNET History Cleaner v1.4.0
# Windows PowerShell 5.1 / PowerShell 7 on Windows 10 and 11.
# Targeted current-user history, cache and maintenance utility.
# Review before executing. No automatic elevation, telemetry, or downloads.
& {
    $ErrorActionPreference = 'Stop'
    if ($env:OS -ne 'Windows_NT') { Write-Warning 'Windows only.'; return }
    $scriptVersion = '1.4.0'
    $officeRoot = 'HKCU:\Software\Microsoft\Office'
    $officeApps = @('Word','Excel','PowerPoint','Access','Publisher','OneNote','Visio','Project')
    $officeProcesses = @('WINWORD','EXCEL','POWERPNT','MSACCESS','MSPUB','ONENOTE','VISIO','WINPROJ','OUTLOOK','olk')
    $windowsRecent = Join-Path $env:APPDATA 'Microsoft\Windows\Recent'
    $officeRecent = Join-Path $env:APPDATA 'Microsoft\Office\Recent'
    $explorerKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer'
    $os = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
    $build = [int]$os.CurrentBuildNumber
    $winName = if ($build -ge 22000) { 'Windows 11 or later' } else { 'Windows 10' }
    $officeIds = @()
    foreach ($path in @('HKLM:\SOFTWARE\Microsoft\Office\ClickToRun\Configuration','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Office\ClickToRun\Configuration')) {
        if (Test-Path -LiteralPath $path) {
            $info = Get-ItemProperty -LiteralPath $path
            if ($info.ProductReleaseIds) { $officeIds += $info.ProductReleaseIds }
        }
    }
    $officeIds = @($officeIds | Select-Object -Unique)
    $officeLabel = if ($officeIds.Count) { $officeIds -join ', ' } else { 'Not detected via Click-to-Run (MSI or no Office possible)' }

    # Keep script source ASCII for Windows PowerShell 5.1 and raw HTTP delivery.
    $huText = @'
{"Privacy and history":"Adatv\u00e9delem \u00e9s el\u0151zm\u00e9nyek","Browser cleanup":"B\u00f6ng\u00e9sz\u0151k tiszt\u00edt\u00e1sa","Disk space cleanup":"Lemezter\u00fclet felszabad\u00edt\u00e1sa","Repair and maintenance":"Jav\u00edt\u00e1s \u00e9s karbantart\u00e1s","Scan recoverable cache/temp space":"Felszabad\u00edthat\u00f3 gyors\u00edt\u00f3t\u00e1r \u00e9s ideiglenes f\u00e1jlok felm\u00e9r\u00e9se","Standard cache/temp cleanup (preview first)":"\u00c1ltal\u00e1nos gyors\u00edt\u00f3t\u00e1r-tiszt\u00edt\u00e1s (el\u0151zetes felm\u00e9r\u00e9ssel)","Application cleanup and repair":"Alkalmaz\u00e1sok tiszt\u00edt\u00e1sa \u00e9s jav\u00edt\u00e1sa","Network repair":"H\u00e1l\u00f3zati jav\u00edt\u00e1s","System overview (read-only diagnostics)":"Rendszer\u00e1ttekint\u00e9s (csak olvas\u00e1s)","Session report / export":"Munkamenet-jelent\u00e9s / export\u00e1l\u00e1s","Exit":"Kil\u00e9p\u00e9s","Back":"Vissza","LibreOffice recent documents (guided)":"LibreOffice legut\u00f3bbi dokumentumok (\u00fatmutat\u00f3)","VLC recent media (guided)":"VLC legut\u00f3bbi m\u00e9diaf\u00e1jlok (\u00fatmutat\u00f3)","Acrobat/Reader recent PDFs (guided)":"Acrobat/Reader legut\u00f3bbi PDF-ek (\u00fatmutat\u00f3)","WinRAR recent archives (guided)":"WinRAR legut\u00f3bbi arch\u00edvumok (\u00fatmutat\u00f3)","Notepad previous session (guided; save first)":"Jegyzett\u00f6mb el\u0151z\u0151 munkamenete (\u00fatmutat\u00f3; el\u0151bb ment\u00e9s)","Microsoft Teams reset (guided; local app data may be lost)":"Microsoft Teams alaphelyzetbe \u00e1ll\u00edt\u00e1sa (\u00fatmutat\u00f3; helyi adatok elveszhetnek)","OneDrive sync reset (guided)":"OneDrive szinkroniz\u00e1l\u00e1s alaphelyzetbe \u00e1ll\u00edt\u00e1sa (\u00fatmutat\u00f3)","Microsoft Office Quick Repair (guided)":"Microsoft Office gyorsjav\u00edt\u00e1s (\u00fatmutat\u00f3)","Installed application detection":"Telep\u00edtett alkalmaz\u00e1sok felismer\u00e9se","7-Zip folder/copy history (automatic)":"7-Zip mappa- \u00e9s m\u00e1sol\u00e1si el\u0151zm\u00e9nyek (automatikus)","View session report":"Munkamenet-jelent\u00e9s megtekint\u00e9se","Export local text report":"Helyi sz\u00f6veges jelent\u00e9s export\u00e1l\u00e1sa","Flush DNS resolver cache":"DNS-gyors\u00edt\u00f3t\u00e1r \u00fcr\u00edt\u00e9se","Winsock reset (admin, restart required)":"Winsock alaphelyzetbe \u00e1ll\u00edt\u00e1sa (rendszergazda, \u00fajraind\u00edt\u00e1s sz\u00fcks\u00e9ges)","Network troubleshooter (guided)":"H\u00e1l\u00f3zati hibaelh\u00e1r\u00edt\u00e1s (\u00fatmutat\u00f3)","Office history (includes local pins)":"Office-el\u0151zm\u00e9nyek (helyi r\u00f6gz\u00edt\u00e9sekkel egy\u00fctt)","Windows recent documents and Explorer suggestions":"Windows legut\u00f3bbi dokumentumok \u00e9s f\u00e1jlkezel\u0151-javaslatok","Jump Lists / Quick Access reset (includes pins)":"Ugr\u00f3list\u00e1k \u00e9s gyorsel\u00e9r\u00e9s t\u00f6rl\u00e9se (r\u00f6gz\u00edt\u00e9sekkel egy\u00fctt)","Run dialog history":"Futtat\u00e1s p\u00e1rbesz\u00e9dpanel el\u0151zm\u00e9nyei","Paint recent images (classic registry list)":"Paint legut\u00f3bbi k\u00e9pek (klasszikus be\u00e1ll\u00edt\u00e1sjegyz\u00e9klista)","Remote Desktop recent addresses (not credentials)":"T\u00e1voli asztal legut\u00f3bbi c\u00edmei (nem hiteles\u00edt\u0151 adatok)","Activity History settings":"Tev\u00e9kenys\u00e9gel\u0151zm\u00e9nyek be\u00e1ll\u00edt\u00e1sai","Explorer privacy settings":"F\u00e1jlkezel\u0151 adatv\u00e9delmi be\u00e1ll\u00edt\u00e1sai","Clipboard history (Settings)":"V\u00e1g\u00f3lapel\u0151zm\u00e9nyek (G\u00e9ph\u00e1z)","Windows Search history (Settings)":"Windows keres\u00e9si el\u0151zm\u00e9nyek (G\u00e9ph\u00e1z)","Original full Office/Windows history cleanup":"Teljes Office- \u00e9s Windows-el\u0151zm\u00e9nytiszt\u00edt\u00e1s","Chrome cache":"Chrome gyors\u00edt\u00f3t\u00e1r","Edge cache":"Edge gyors\u00edt\u00f3t\u00e1r","Firefox cache":"Firefox gyors\u00edt\u00f3t\u00e1r","All supported browser caches":"Minden t\u00e1mogatott b\u00f6ng\u00e9sz\u0151 gyors\u00edt\u00f3t\u00e1ra","Browsing/download history (guided native UI)":"B\u00f6ng\u00e9sz\u00e9si \u00e9s let\u00f6lt\u00e9si el\u0151zm\u00e9nyek (\u00fatmutat\u00f3)","Scan supported cache/temp categories":"T\u00e1mogatott gyors\u00edt\u00f3t\u00e1rak \u00e9s ideiglenes f\u00e1jlok felm\u00e9r\u00e9se","User temp files older than 7 days":"7 napn\u00e1l r\u00e9gebbi felhaszn\u00e1l\u00f3i ideiglenes f\u00e1jlok","DirectX shader cache":"DirectX shader-gyors\u00edt\u00f3t\u00e1r","Windows Storage settings (system temp, Recycle Bin, Windows.old)":"Windows t\u00e1rhelybe\u00e1ll\u00edt\u00e1sok (rendszerf\u00e1jlok, Lomt\u00e1r, Windows.old)","Delivery Optimization cache (admin)":"K\u00e9zbes\u00edt\u00e9soptimaliz\u00e1l\u00e1s gyors\u00edt\u00f3t\u00e1ra (rendszergazda)","DISM component store cleanup (admin, no ResetBase)":"DISM \u00f6sszetev\u0151t\u00e1r-tiszt\u00edt\u00e1s (rendszergazda, ResetBase n\u00e9lk\u00fcl)","NVIDIA/AMD shader caches older than 7 days (preview)":"7 napn\u00e1l r\u00e9gebbi NVIDIA/AMD shader-gyors\u00edt\u00f3t\u00e1rak (el\u0151n\u00e9zet)","Windows Disk Cleanup (guided thumbnail/system temp)":"Windows Lemezkarbantart\u00f3 (b\u00e9lyegk\u00e9pek, ideiglenes f\u00e1jlok)","Empty current-user Recycle Bin (permanent, separate authorization)":"Aktu\u00e1lis felhaszn\u00e1l\u00f3 Lomt\u00e1r\u00e1nak v\u00e9gleges \u00fcr\u00edt\u00e9se (k\u00fcl\u00f6n j\u00f3v\u00e1hagy\u00e1s)","NuGet HTTP download cache only":"Csak a NuGet HTTP let\u00f6lt\u00e9si gyors\u00edt\u00f3t\u00e1ra","Reset print spooler queue (admin, all pending jobs lost)":"Nyomtat\u00e1si sor \u00fcr\u00edt\u00e9se (rendszergazda, minden f\u00fcgg\u0151 feladat elveszik)","Reset Microsoft Store cache":"Microsoft Store gyors\u00edt\u00f3t\u00e1r alaphelyzetbe \u00e1ll\u00edt\u00e1sa","DISM RestoreHealth (admin)":"DISM RestoreHealth (rendszergazda)","SFC scan and repair (admin)":"SFC ellen\u0151rz\u00e9s \u00e9s jav\u00edt\u00e1s (rendszergazda)","Windows Update troubleshooter (guided)":"Windows Update hibaelh\u00e1r\u00edt\u00e1s (\u00fatmutat\u00f3)","Restart Explorer (guided)":"F\u00e1jlkezel\u0151 \u00fajraind\u00edt\u00e1sa (\u00fatmutat\u00f3)","DISM component store analysis (admin, read-only)":"DISM \u00f6sszetev\u0151t\u00e1r-elemz\u00e9s (rendszergazda, csak olvas\u00e1s)","Select an option":"V\u00e1lasszon egy lehet\u0151s\u00e9get","Privacy":"Adatv\u00e9delem","Applications":"Alkalmaz\u00e1sok","Browser":"B\u00f6ng\u00e9sz\u0151k","Disk":"Lemezter\u00fclet","Repair":"Jav\u00edt\u00e1s","Network":"H\u00e1l\u00f3zat","Report":"Jelent\u00e9s","Proceed? [y/N]":"Folytatja? [i/N]","Invalid option.":"\u00c9rv\u00e9nytelen v\u00e1laszt\u00e1s.","Press Enter to return":"A visszal\u00e9p\u00e9shez nyomja meg az Entert","Type EMPTY to explicitly authorize permanent deletion":"A v\u00e9gleges t\u00f6rl\u00e9s j\u00f3v\u00e1hagy\u00e1s\u00e1hoz \u00edrja be: EMPTY","This permanently removes the current user Recycle Bin contents on all drives. Files cannot be restored from the bin afterward.":"Az aktu\u00e1lis felhaszn\u00e1l\u00f3 Lomt\u00e1r\u00e1nak tartalma minden meghajt\u00f3n v\u00e9gleg t\u00f6rl\u0151dik. A f\u00e1jlok ezut\u00e1n a Lomt\u00e1rb\u00f3l nem \u00e1ll\u00edthat\u00f3k vissza.","Inspect the Recycle Bin yourself before continuing.":"A folytat\u00e1s el\u0151tt ellen\u0151rizze a Lomt\u00e1r tartalm\u00e1t.","Clear only 7-Zip folder and copy destination history? Favorites and archive files are not targeted.":"Csak a 7-Zip mappa- \u00e9s m\u00e1sol\u00e1si el\u0151zm\u00e9nyeit t\u00f6rli? A kedvencek \u00e9s az arch\u00edvumf\u00e1jlok megmaradnak.","Remove local Office recent lists and pins?":"T\u00f6rli az Office helyi el\u0151zm\u00e9nyeit \u00e9s r\u00f6gz\u00edtett elemeit?","Clear Windows recent documents and suggestions?":"T\u00f6rli a Windows legut\u00f3bbi dokumentumlist\u00e1it \u00e9s javaslatait?","Reset Jump Lists and Quick Access, including pins?":"T\u00f6rli az ugr\u00f3list\u00e1kat \u00e9s a gyorsel\u00e9r\u00e9st, a r\u00f6gz\u00edtett elemekkel egy\u00fctt?","Clear Win+R recent command suggestions?":"T\u00f6rli a Win+R parancsel\u0151zm\u00e9nyeket?","Clear classic Paint recent file list?":"T\u00f6rli a klasszikus Paint legut\u00f3bbi f\u00e1jllist\u00e1j\u00e1t?","Clear classic Remote Desktop recent address list?":"T\u00f6rli a klasszikus T\u00e1voli asztal legut\u00f3bbi c\u00edmeit?","Clear Office and Windows recent lists AND pins?":"T\u00f6rli az Office \u00e9s Windows el\u0151zm\u00e9nyeit \u00c9S r\u00f6gz\u00edtett elemeit?","Remove the listed eligible cache/temp files? Save work and close applications first; old temp files can still be in use.":"T\u00f6rli a felsorolt gyors\u00edt\u00f3t\u00e1r- \u00e9s ideiglenes f\u00e1jlokat? El\u0151bb mentse munk\u00e1j\u00e1t \u00e9s z\u00e1rja be az alkalmaz\u00e1sokat; r\u00e9gi ideiglenes f\u00e1jlok is haszn\u00e1latban lehetnek.","Cancel ALL pending print jobs for all users and restart Spooler?":"T\u00f6rli MINDEN felhaszn\u00e1l\u00f3 \u00f6sszes f\u00fcgg\u0151 nyomtat\u00e1si feladat\u00e1t, \u00e9s \u00fajraind\u00edtja a nyomtat\u00e1sisor-kezel\u0151t?","Flush the Windows DNS resolver cache?":"\u00dcr\u00edti a Windows DNS-gyors\u00edt\u00f3t\u00e1r\u00e1t?","Reset Microsoft Store cache? Store may open afterward.":"Alaphelyzetbe \u00e1ll\u00edtja a Microsoft Store gyors\u00edt\u00f3t\u00e1r\u00e1t? Az \u00c1ruh\u00e1z megny\u00edlhat.","Run DISM RestoreHealth? This may download repair content through Windows Update.":"Futtatja a DISM RestoreHealth jav\u00edt\u00e1st? A Windows Update jav\u00edt\u00e1si f\u00e1jlokat t\u00f6lthet le.","Scan and repair Windows system files?":"Ellen\u0151rzi \u00e9s jav\u00edtja a Windows rendszerf\u00e1jljait?","Analyze component store size and cleanup recommendation (no changes)?":"Elemzi az \u00f6sszetev\u0151t\u00e1r m\u00e9ret\u00e9t \u00e9s a tiszt\u00edt\u00e1si javaslatot (m\u00f3dos\u00edt\u00e1s n\u00e9lk\u00fcl)?","Remove unpinned Delivery Optimization cached files?":"T\u00f6rli a k\u00e9zbes\u00edt\u00e9soptimaliz\u00e1l\u00e1s nem r\u00f6gz\u00edtett gyors\u00edt\u00f3t\u00e1rf\u00e1jljait?","Run supported DISM StartComponentCleanup? Avoid during updates; may take time.":"Futtatja a DISM StartComponentCleanup m\u0171veletet? Friss\u00edt\u00e9s k\u00f6zben ne ind\u00edtsa el; hosszabb ideig tarthat.","Reset Winsock catalog? VPN/security network providers may require repair. Do not do this over a remote session. Restart manually afterward.":"Alaphelyzetbe \u00e1ll\u00edtja a Winsock katal\u00f3gust? VPN- \u00e9s biztons\u00e1gi h\u00e1l\u00f3zati \u00f6sszetev\u0151k jav\u00edt\u00e1sra szorulhatnak. T\u00e1voli munkamenetben ne futtassa. Ut\u00e1na k\u00e9zzel ind\u00edtsa \u00fajra a g\u00e9pet.","Clear only the NuGet HTTP download cache? Later restores may need network access. Installed packages and global-packages are not targeted.":"Csak a NuGet HTTP let\u00f6lt\u00e9si gyors\u00edt\u00f3t\u00e1r\u00e1t t\u00f6rli? A k\u00e9s\u0151bbi csomag-vissza\u00e1ll\u00edt\u00e1shoz internetkapcsolat kellhet. A telep\u00edtett \u00e9s glob\u00e1lis csomagok megmaradnak.","Save a local text report containing action names, times and aggregate results? No personal file paths or usernames are included.":"Menti a helyi sz\u00f6veges jelent\u00e9st a m\u0171veletek nev\u00e9vel, idej\u00e9vel \u00e9s \u00f6sszes\u00edtett eredm\u00e9nyeivel? Nem tartalmaz szem\u00e9lyes f\u00e1jl\u00fatvonalakat vagy felhaszn\u00e1l\u00f3neveket."}
'@ | ConvertFrom-Json
    $uiLanguage = if ((Get-UICulture).TwoLetterISOLanguageName -eq 'hu') { 'hu' } else { 'en' }

    function Get-UiText([string]$Text) {
        if ($uiLanguage -eq 'hu') {
            $entry = $huText.PSObject.Properties[$Text]
            if ($entry) { return [string]$entry.Value }
        }
        return $Text
    }

    function Show-MenuText([string]$Text) {
        foreach ($line in ($Text -split '\r?\n')) {
            if ($line -match '^(\s*\[[^\]]+\]\s+)(.*)
        if (-not (Test-AppsClosed @('7zFM','7zG','7z','7za','7zr'))) { return $false }
        # The File Manager stores these two lists as registry values, not subkeys.
        # Do not touch panel paths, favorites, compression settings or other values.
        $key = 'HKCU:\Software\7-Zip\FM'
        try {
            if (Test-Path -LiteralPath $key) {
                $present = (Get-Item -LiteralPath $key).GetValueNames()
                foreach ($name in @('FolderHistory','CopyHistory')) {
                    if ($present -contains $name) {
                        Remove-ItemProperty -LiteralPath $key -Name $name -ErrorAction Stop
                    }
                }
            }
            return $true
        } catch { Write-Warning '7-Zip folder/copy history cleanup incomplete.'; return $false }
    }

    function Confirm-Action([string]$Message) {
        Write-Host (Get-UiText $Message) -ForegroundColor Yellow
        $answer = Read-UiChoice 'Proceed? [y/N]'
        return ($answer -eq 'y' -or ($uiLanguage -eq 'hu' -and $answer -eq 'i'))
    }

    function Remove-HistoryKey([string]$Path) {
        try {
            if (Test-Path -LiteralPath $Path) {
                Remove-Item -LiteralPath $Path -Recurse -Force -ErrorAction Stop
                Write-Host "  Cleared: $Path" -ForegroundColor Green
                return $true
            }
            return $true
        } catch { Write-Warning "Could not clear $Path : $($_.Exception.Message)"; return $false }
    }

    function Remove-ListFiles([string]$Directory, [string[]]$Extensions) {
        $ok = $true
        try {
            if (-not (Test-Path -LiteralPath $Directory -PathType Container)) { return $true }
            if (-not (Test-PlainPath $Directory)) { Write-Warning 'Unsafe recent-list path skipped.'; return $false }
            $files = @(Get-ChildItem -LiteralPath $Directory -File -Force -ErrorAction Stop | Where-Object { $Extensions -contains $_.Extension })
            foreach ($file in $files) {
                try { if (-not (Test-PlainPath $file.FullName)) { $ok = $false; continue }; Remove-Item -LiteralPath $file.FullName -Force -ErrorAction Stop }
                catch { $ok = $false; Write-Warning "Could not remove a list entry in $Directory : $($_.Exception.Message)" }
            }
            Write-Host "  Processed $($files.Count) list file(s) in $Directory"
        } catch { $ok = $false; Write-Warning $_.Exception.Message }
        return $ok
    }

    function Test-OfficeClosed {
        $session = (Get-Process -Id $PID).SessionId
        $running = @(Get-Process -Name $officeProcesses -ErrorAction SilentlyContinue | Where-Object { $_.SessionId -eq $session })
        if ($running.Count) {
            Write-Warning ('Save your work and close: ' + (($running.ProcessName | Sort-Object -Unique) -join ', '))
            return $false
        }
        return $true
    }

    function Clear-OfficeHistory {
        if (-not (Test-OfficeClosed)) { return $false }
        Write-Host 'Office: removing local recent-file and recent-folder lists (including local pins).'
        $ok = $true
        # 14.0 = 2010; 15.0 = 2013; 16.0 = 2016, 2019, 2021, 2024, Microsoft 365.
        foreach ($version in @('14.0','15.0','16.0')) {
            foreach ($app in $officeApps) {
                $base = Join-Path (Join-Path $officeRoot $version) $app
                foreach ($leaf in @('File MRU','Place MRU','Recent Templates')) {
                    if (-not (Remove-HistoryKey (Join-Path $base $leaf))) { $ok = $false }
                }
                $userMru = Join-Path $base 'User MRU'
                # Remove only history subkeys, not the account identity container.
                try {
                    if (Test-Path -LiteralPath $userMru) {
                        foreach ($account in @(Get-ChildItem -LiteralPath $userMru -ErrorAction Stop)) {
                            foreach ($leaf in @('File MRU','Place MRU','Recent Templates')) {
                                if (-not (Remove-HistoryKey (Join-Path $account.PSPath $leaf))) { $ok = $false }
                            }
                        }
                    }
                } catch { $ok = $false; Write-Warning $_.Exception.Message }
            }
        }
        if (-not (Remove-ListFiles $officeRecent @('.lnk','.url'))) { $ok = $false }
        Write-Host '  Cloud recent files/favorites may return when Office synchronizes.' -ForegroundColor Yellow
        return $ok
    }

    function Clear-WindowsRecent {
        Write-Host 'Windows: clearing recent-document usage lists and Explorer address/search suggestions.'
        $ok = $true
        # Supported Windows Shell API. Do not remove arbitrary user files.
        try {
            if (-not ('Cellnet.HistoryShell' -as [type])) {
                Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
namespace Cellnet {
    public static class HistoryShell {
        [DllImport("shell32.dll")]
        public static extern void SHAddToRecentDocs(uint flags, IntPtr item);
    }
}
'@
            }
            [Cellnet.HistoryShell]::SHAddToRecentDocs(2, [IntPtr]::Zero)
            Write-Host '  Windows Shell recent documents cleared.' -ForegroundColor Green
        } catch { $ok = $false; Write-Warning "Shell clear failed: $($_.Exception.Message)" }
        if (-not (Remove-ListFiles $windowsRecent @('.lnk','.url'))) { $ok = $false }
        foreach ($leaf in @('TypedPaths','WordWheelQuery')) {
            if (-not (Remove-HistoryKey (Join-Path $explorerKey $leaf))) { $ok = $false }
        }
        return $ok
    }

    function Reset-JumpLists {
        Write-Host 'Windows: resetting cached Jump Lists, including user-pinned files/folders and Quick Access pins.'
        $ok = $true
        if (-not (Remove-ListFiles (Join-Path $windowsRecent 'AutomaticDestinations') @('.automaticDestinations-ms'))) { $ok = $false }
        if (-not (Remove-ListFiles (Join-Path $windowsRecent 'CustomDestinations') @('.customDestinations-ms'))) { $ok = $false }
        Write-Host '  Pinned applications on the taskbar are not targeted.'
        return $ok
    }

    function Open-ActivitySettings {
        Write-Host 'Windows activity history: finish through the supported Settings page.' -ForegroundColor Cyan
        Write-Host '  Select Clear / Clear history (Torles in Hungarian) if available.'
        Write-Host '  Optionally turn off Store my activity history on this device.'
        Write-Host '  Windows 11 has no Windows 10-style Timeline; settings vary by build.'
        try { Start-Process 'ms-settings:privacy-activityhistory' -ErrorAction Stop }
        catch { Write-Warning 'Could not open Settings. Use Settings > Privacy (and security) > Activity history, if available.' }
    }

    function Open-ExplorerOptions {
        Write-Host 'In File Explorer Options > General > Privacy, click Clear.'
        Write-Host 'You can also turn off recent files and frequently used folders there.'
        try { Start-Process 'control.exe' -ArgumentList 'folders' -ErrorAction Stop }
        catch { Write-Warning 'Open File Explorer Options manually.' }
    }

    function Show-Result([bool]$Ok) {
        if ($Ok) { Write-Host 'Selected automatic cleanup completed.' -ForegroundColor Green }
        else { Write-Warning 'Cleanup was incomplete. Review warnings, close affected apps, sign out/in and retry if needed.' }
        Write-Host 'Sign out and back in if Explorer still shows cached items.'
    }


    $isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    $local = [Environment]::GetFolderPath([Environment+SpecialFolder]::LocalApplicationData)
    if ($isAdmin) { Write-Warning 'Elevated session: use only for authorized system repair. Run user cache cleanup non-elevated.' }
    $report = New-Object 'System.Collections.Generic.List[string]'

    function Add-Report([string]$Label, [string]$Result) {
        $report.Add(('{0:HH:mm:ss} | {1} | {2}' -f (Get-Date), $Label, $Result))
    }

    function Test-AppsClosed([string[]]$Names) {
        $session = (Get-Process -Id $PID).SessionId
        $running = @(Get-Process -Name $Names -ErrorAction SilentlyContinue | Where-Object { $_.SessionId -eq $session })
        if ($running.Count) {
            Write-Warning ('Save work and exit completely: ' + (($running.ProcessName | Sort-Object -Unique) -join ', '))
            return $false
        }
        return $true
    }

    function Test-PlainPath([string]$Path) {
        # Reject UNC, drive roots, junctions/symlinks and missing or inaccessible components.
        try {
            $full = [IO.Path]::GetFullPath($Path)
            if ($full -notmatch '^[A-Za-z]:\\' -or $full -eq [IO.Path]::GetPathRoot($full)) { return $false }
            $current = $full
            while ($current -and $current -ne [IO.Path]::GetPathRoot($current)) {
                $item = Get-Item -LiteralPath $current -Force -ErrorAction Stop
                if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { return $false }
                $current = [IO.Path]::GetDirectoryName($current)
            }
            return $true
        } catch { return $false }
    }

    function Get-CleanupFiles([string]$Root, [datetime]$Before = [datetime]::MaxValue, [string]$Pattern = '*') {
        # Never recurse through directory links. Return files only, not directory deletion commands.
        if (-not (Test-PlainPath $Root)) { return }
        if (-not (Test-Path -LiteralPath $Root -PathType Container)) { return }
        $pending = New-Object 'System.Collections.Generic.Stack[string]'
        $pending.Push($Root)
        while ($pending.Count -gt 0) {
            $dir = $pending.Pop()
            if (-not (Test-PlainPath $dir)) { continue }
            try { $children = @(Get-ChildItem -LiteralPath $dir -Force -ErrorAction Stop) }
            catch { Write-Warning 'An inaccessible cache directory was skipped.'; continue }
            foreach ($item in $children) {
                if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
                if ($item.PSIsContainer) { $pending.Push($item.FullName) }
                elseif ($item.Name -like $Pattern -and $item.LastWriteTimeUtc -lt $Before) { $item }
            }
        }
    }

    function Get-CacheTargets {
        # Standard local profile paths only. No cookie, login, session or history databases.
        if (-not $local) { return }
        [pscustomobject]@{ Label='User temp (older than 7 days)'; Root=(Join-Path $local 'Temp'); Before=[datetime]::UtcNow.AddDays(-7); Apps=@(); Pattern='*' }
        [pscustomobject]@{ Label='DirectX shader cache'; Root=(Join-Path $local 'D3DSCache'); Before=[datetime]::MaxValue; Apps=@(); Pattern='*' }
        foreach ($gpu in @(
            @{ Label='NVIDIA shader cache'; Leaf='NVIDIA\DXCache' },
            @{ Label='NVIDIA shader cache'; Leaf='NVIDIA\GLCache' },
            @{ Label='AMD shader cache'; Leaf='AMD\DxCache' },
            @{ Label='AMD shader cache'; Leaf='AMD\GLCache' },
            @{ Label='AMD shader cache'; Leaf='AMD\VkCache' }
        )) {
            [pscustomobject]@{ Label=$gpu.Label; Root=(Join-Path $local $gpu.Leaf); Before=[datetime]::UtcNow.AddDays(-7); Apps=@(); Pattern='*' }
        }
        foreach ($browser in @(
            @{ Label='Chrome'; Base='Google\Chrome\User Data'; Apps=@('chrome') },
            @{ Label='Edge'; Base='Microsoft\Edge\User Data'; Apps=@('msedge') }
        )) {
            $base = Join-Path $local $browser.Base
            if (-not (Test-PlainPath $base)) { continue }
            foreach ($profile in @(Get-ChildItem -LiteralPath $base -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq 'Default' -or $_.Name -match '^Profile \d+$' })) {
                if (-not (Test-PlainPath $profile.FullName)) { continue }
                foreach ($leaf in @('Cache','Code Cache','GPUCache')) {
                    [pscustomobject]@{ Label=($browser.Label + ' cache'); Root=(Join-Path $profile.FullName $leaf); Before=[datetime]::MaxValue; Apps=$browser.Apps; Pattern='*' }
                }
            }
        }
        $ff = Join-Path $local 'Mozilla\Firefox\Profiles'
        if (Test-PlainPath $ff) {
            foreach ($profile in @(Get-ChildItem -LiteralPath $ff -Directory -Force -ErrorAction SilentlyContinue)) {
                if (-not (Test-PlainPath $profile.FullName)) { continue }
                [pscustomobject]@{ Label='Firefox cache'; Root=(Join-Path $profile.FullName 'cache2'); Before=[datetime]::MaxValue; Apps=@('firefox'); Pattern='*' }
            }
        }
    }

    function Invoke-CacheCleanup([string]$Category = '*', [switch]$ScanOnly) {
        if ($isAdmin -and -not $ScanOnly) {
            Write-Warning 'Run user cache/temp cleanup in a non-elevated PowerShell session. Elevated sessions are reserved for system repairs.'
            return
        }
        $targets = @(Get-CacheTargets | Where-Object { if ($Category -eq 'Browsers') { $_.Label -in @('Chrome cache','Edge cache','Firefox cache') } elseif ($Category -eq 'Standard') { $_.Label -in @('User temp (older than 7 days)','DirectX shader cache','Chrome cache','Edge cache','Firefox cache') } elseif ($Category -eq 'GPU') { $_.Label -in @('NVIDIA shader cache','AMD shader cache') } else { $_.Label -like $Category } })
        $plan = New-Object 'System.Collections.Generic.List[object]'
        $seen = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
        foreach ($target in $targets) {
            if (-not $ScanOnly -and $target.Apps.Count -and -not (Test-AppsClosed $target.Apps)) { continue }
            foreach ($file in @(Get-CleanupFiles $target.Root $target.Before $target.Pattern)) {
                if ($seen.Add($file.FullName)) {
                    $plan.Add([pscustomobject]@{ Label=$target.Label; Path=$file.FullName; Bytes=$file.Length; Before=$target.Before; Apps=$target.Apps })
                }
            }
        }
        if (-not $plan.Count) { Write-Host 'No eligible files found (or paths/apps skipped).'; return }
        Write-Host 'Estimated logical file sizes; locked files may not be removable.' -ForegroundColor Cyan
        foreach ($group in @($plan | Group-Object Label)) {
            $bytes = ($group.Group | Measure-Object Bytes -Sum).Sum
            Write-Host ('  {0,-35} {1,8:N1} MiB ({2} files)' -f $group.Name, ($bytes / 1MB), $group.Count)
        }
        if ($ScanOnly) { return }
        if (-not (Confirm-Action 'Remove the listed eligible cache/temp files? Save work and close applications first; old temp files can still be in use.')) { return }
        $deleted = 0; $skipped = 0; [long]$bytesRemoved = 0
        foreach ($group in @($plan | Group-Object Label)) {
            $apps = $group.Group[0].Apps
            if ($apps.Count -and -not (Test-AppsClosed $apps)) { $skipped += $group.Count; continue }
            foreach ($entry in $group.Group) {
                try {
                    if (-not (Test-PlainPath $entry.Path)) { $skipped++; continue }
                    $item = Get-Item -LiteralPath $entry.Path -Force -ErrorAction Stop
                    if ($item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -or $item.LastWriteTimeUtc -ge $entry.Before) { $skipped++; continue }
                    $size = $item.Length
                    Remove-Item -LiteralPath $entry.Path -Force -ErrorAction Stop
                    $deleted++; $bytesRemoved += $size
                } catch { $skipped++ }
            }
        }
        $summary = '{0} files removed; {1:N1} MiB logical size; {2} skipped/failed' -f $deleted, ($bytesRemoved / 1MB), $skipped
        Write-Host $summary -ForegroundColor Cyan
        Add-Report "Cache cleanup ($Category)" $summary
    }

    function Invoke-PrivacyAction([string]$Label, [string]$Prompt, [scriptblock]$Action) {
        if (-not (Confirm-Action $Prompt)) { return }
        try {
            $ok = & $Action
            Show-Result ([bool]$ok)
            Add-Report $Label $(if ($ok) { 'Completed' } else { 'Incomplete' })
        } catch { Write-Warning $_.Exception.Message; Add-Report $Label 'Failed' }
    }

    function Clear-RdpList {
        if (-not (Test-AppsClosed @('mstsc'))) { return $false }
        $key = 'HKCU:\Software\Microsoft\Terminal Server Client\Default'
        try {
            if (Test-Path -LiteralPath $key) {
                foreach ($name in (Get-Item -LiteralPath $key).GetValueNames()) {
                    if ($name -match '^MRU\d+$') { Remove-ItemProperty -LiteralPath $key -Name $name -ErrorAction Stop }
                }
            }
            return $true
        } catch { Write-Warning 'RDP recent list cleanup incomplete.'; return $false }
    }

    function Open-BrowserHistoryGuide {
        Write-Host 'Open Chrome, Edge or Firefox in the intended profile and press Ctrl+Shift+Delete.'
        Write-Host 'Choose the desired time range and ONLY browsing/download history (and cache if desired).'
        Write-Host 'Leave cookies/site data, passwords, autofill, permissions and other items unchecked.'
        Write-Host 'Review sync settings first: deleting synced history can affect other devices.'
        Write-Host 'Repeat for each profile. This tool does not modify browser history databases.'
    }

    function Invoke-Repair([string]$Label, [string]$Prompt, [scriptblock]$Action, [switch]$Admin) {
        if ($Admin -and [Environment]::Is64BitOperatingSystem -and -not [Environment]::Is64BitProcess) { Write-Warning 'Use 64-bit PowerShell for system maintenance.'; return }
        if ($Admin -and -not $isAdmin) { Write-Warning 'Requires administrator privileges. Reopen PowerShell elevated under the same authorized user.'; return }
        if (-not (Confirm-Action $Prompt)) { return }
        try { & $Action; Write-Host 'Command completed; check application behavior.' -ForegroundColor Green; Add-Report $Label 'Command completed' }
        catch { Write-Warning $_.Exception.Message; Add-Report $Label 'Failed or incomplete' }
    }

    function Reset-PrintQueue {
        # System-wide. Only standard spool directory; refuse nonstandard configuration.
        $root = Join-Path $env:SystemRoot 'System32\spool\PRINTERS'
        $configured = (Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Print\Printers' -ErrorAction Stop).DefaultSpoolDirectory
        if ($configured -and ([Environment]::ExpandEnvironmentVariables($configured).TrimEnd('\') -ne $root.TrimEnd('\'))) { throw 'Custom spool directory detected; use manual repair.' }
        if (-not (Test-PlainPath $root)) { throw 'Spool directory is missing or unsafe.' }
        $service = Get-Service Spooler -ErrorAction Stop
        if ($service.Status -ne 'Running') { throw 'Spooler is not running. Diagnose the service before resetting its queue.' }
        $count = 0
        try {
            Stop-Service Spooler -ErrorAction Stop
            $service.WaitForStatus('Stopped', [TimeSpan]::FromSeconds(15))
            if (-not (Test-PlainPath $root)) { throw 'Spool path changed or became unsafe.' }
            foreach ($file in @(Get-ChildItem -LiteralPath $root -File -Force -ErrorAction Stop)) {
                if ($file.Extension -in @('.spl','.shd') -and (Test-PlainPath $file.FullName)) {
                    Remove-Item -LiteralPath $file.FullName -Force -ErrorAction Stop
                    $count++
                }
            }
        } finally {
            Start-Service Spooler -ErrorAction Stop
            $service.WaitForStatus('Running', [TimeSpan]::FromSeconds(15))
        }
        Write-Host "Removed $count spool files. Spooler restarted."
    }

    function Invoke-NativeCommand([string]$Exe, [string[]]$Arguments) {
        & $Exe @Arguments
        if ($LASTEXITCODE -ne 0) { throw "$Exe returned exit code $LASTEXITCODE" }
    }

    function Show-Guide([string]$Label, [string[]]$Steps, [string]$Settings = '') {
        Write-Host ""
        Write-Host $Label -ForegroundColor Cyan
        foreach ($step in $Steps) { Write-Host "  $step" }
        if ($Settings) {
            try { Start-Process $Settings -ErrorAction Stop }
            catch { Write-Warning 'Could not open the requested page. Follow the manual steps.' }
        }
        Add-Report $Label 'Instructions displayed; manual action not verified'
        [void](Read-UiChoice 'Press Enter to return')
    }

    function Get-AppInventory {
        # Read-only, no Win32_Product (which can trigger MSI repair).
        $names = @()
        foreach ($root in @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall',
                            'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall',
                            'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall')) {
            if (Test-Path -LiteralPath $root) {
                foreach ($entry in @(Get-ChildItem -LiteralPath $root -ErrorAction SilentlyContinue)) {
                    $props = Get-ItemProperty -LiteralPath $entry.PSPath -ErrorAction SilentlyContinue
                    if ($props.DisplayName) { $names += [string]$props.DisplayName }
                }
            }
        }
        foreach ($app in @(
            @{ Name='Google Chrome'; Pattern='Google Chrome' },
            @{ Name='Microsoft Edge'; Pattern='Microsoft Edge' },
            @{ Name='Mozilla Firefox'; Pattern='Mozilla Firefox' },
            @{ Name='LibreOffice'; Pattern='LibreOffice' },
            @{ Name='VLC'; Pattern='VLC media player' },
            @{ Name='Adobe Acrobat/Reader'; Pattern='Adobe Acrobat|Adobe Reader' },
            @{ Name='WinRAR'; Pattern='WinRAR' },
            @{ Name='7-Zip'; Pattern='7-Zip' },
            @{ Name='Microsoft OneDrive'; Pattern='Microsoft OneDrive' },
            @{ Name='Microsoft Teams (desktop)'; Pattern='Microsoft Teams' }
        )) {
            $found = @($names | Where-Object { $_ -match $app.Pattern }).Count -gt 0
            [pscustomobject]@{ Name=$app.Name; Detected=$found }
        }
    }

    function Show-AppInventory {
        Write-Host 'Installed application hints (registry registrations only; portable/Store apps may not appear).'
        foreach ($app in @(Get-AppInventory)) {
            $status = if ($app.Detected) { 'Detected' } else { 'Not detected' }
            Write-Host ('  {0,-28} {1}' -f $app.Name,$status)
        }
        if (Get-Command dotnet.exe -CommandType Application -ErrorAction SilentlyContinue) { Write-Host '  .NET CLI available on PATH (SDK availability not verified)' }
        Write-Host 'No installation, repair or inventory upload was performed.'
        [void](Read-UiChoice 'Press Enter to return')
    }

    function Clear-UserRecycleBin {
        if ($isAdmin) { Write-Warning 'Use a non-elevated session for current-user Recycle Bin cleanup.'; return }
        if (-not (Get-Command Clear-RecycleBin -ErrorAction SilentlyContinue)) { Write-Warning 'Recycle Bin cmdlet unavailable. Use Windows Storage settings.'; return }
        Write-Warning (Get-UiText 'This permanently removes the current user Recycle Bin contents on all drives. Files cannot be restored from the bin afterward.')
        Write-Host (Get-UiText 'Inspect the Recycle Bin yourself before continuing.')
        if ((Read-UiChoice 'Type EMPTY to explicitly authorize permanent deletion') -cne 'EMPTY') { return }
        try {
            Clear-RecycleBin -Confirm:$false -ErrorAction Stop
            Add-Report 'Recycle Bin' 'Command completed (current user)'
            Write-Host 'Recycle Bin clear command completed.' -ForegroundColor Green
        } catch { Write-Warning 'Recycle Bin clear did not complete; check the bin manually.'; Add-Report 'Recycle Bin' 'Incomplete or unavailable' }
    }

    function Clear-NuGetHttpCache {
        if ($isAdmin) { Write-Warning 'Use non-elevated PowerShell for developer cache cleanup.'; return }
        $cmd = Get-Command dotnet.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $cmd) { Write-Warning '.NET CLI not found. No cleanup performed.'; return }
        if (-not (Test-AppsClosed @('devenv','MSBuild','dotnet','nuget'))) { return }
        if (-not (Confirm-Action 'Clear only the NuGet HTTP download cache? Later restores may need network access. Installed packages and global-packages are not targeted.')) { return }
        try {
            Invoke-NativeCommand $cmd.Source @('nuget','locals','http-cache','--clear')
            Add-Report 'NuGet HTTP cache' 'Command completed'
        } catch { Write-Warning 'NuGet HTTP cache command failed; an installed SDK is required.'; Add-Report 'NuGet HTTP cache' 'Failed' }
    }

    function Show-SystemOverview {
        Write-Host 'Read-only diagnostic snapshot (no serial numbers or product keys).' -ForegroundColor Cyan
        Write-Host ('Windows: {0} | build {1}' -f $winName,$build)
        Write-Host ('PowerShell: {0} | 64-bit process: {1}' -f $PSVersionTable.PSVersion,[Environment]::Is64BitProcess)
        Write-Host ('Office: {0}' -f $officeLabel)
        try {
            $ram = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop
            Write-Host ('RAM: {0:N1} GiB total, {1:N1} GiB free' -f ($ram.TotalVisibleMemorySize / 1MB),($ram.FreePhysicalMemory / 1MB))
        } catch { Write-Warning 'Memory information unavailable.' }
        try {
            Get-CimInstance -ClassName Win32_LogicalDisk -Filter 'DriveType = 3' -ErrorAction Stop | ForEach-Object {
                Write-Host ('Drive {0} : {1:N1} GiB free / {2:N1} GiB' -f $_.DeviceID,($_.FreeSpace / 1GB),($_.Size / 1GB))
            }
        } catch { Write-Warning 'Disk information unavailable.' }
        foreach ($name in @('Spooler','wuauserv','BITS')) {
            $svc = Get-Service -Name $name -ErrorAction SilentlyContinue
            if ($svc) { Write-Host ('Service {0}: {1}' -f $name,$svc.Status) }
        }
        [void](Read-UiChoice 'Press Enter to return')
    }

    function Show-ApplicationMenu {
        while ($true) {
            Show-MenuText "
 [1] LibreOffice recent documents (guided)
 [2] VLC recent media (guided)
 [3] Acrobat/Reader recent PDFs (guided)
 [4] WinRAR recent archives (guided)
 [5] Notepad previous session (guided; save first)
 [6] Microsoft Teams reset (guided; local app data may be lost)
 [7] OneDrive sync reset (guided)
 [8] Microsoft Office Quick Repair (guided)
 [9] Installed application detection
 [A] 7-Zip folder/copy history (automatic)
 [0] Back"
            switch (Read-UiChoice 'Applications') {
                '1' { Show-Guide 'LibreOffice recent documents' @('Open LibreOffice Start Center with no document open.','Open the Recent Documents dropdown and select Clear Recent Documents.','Do not remove documents from disk.') }
                '2' { Show-Guide 'VLC recent media' @('Open VLC > Media > Open Recent Media > Clear.','Windows Jump Lists are handled separately in Privacy and history.') }
                '3' { Show-Guide 'Acrobat/Reader recent PDFs' @('Open Home > Recent. Select the desired entries and choose Remove from Recent if offered.','Do not choose Delete. Cloud and starred entries may be separate.') }
                '4' { Show-Guide 'WinRAR recent archives' @('Open WinRAR > Options > Clear history (supported versions).','Choose only the recent archive/path lists you want cleared.') }
                '5' { Show-Guide 'Notepad session' @('Save every open tab that contains needed content before closing it.','On supported Windows 11 Notepad versions, open Settings and choose the option to start a new session.','Do not delete the TabState or session storage; it can contain unsaved text.') }
                '6' { Show-Guide 'Microsoft Teams reset' @('Save work, fully quit Teams and check that any important local data is backed up.','For new Teams: Installed apps > Microsoft Teams > Advanced options > Reset.','Reset removes local app data/preferences and may require signing in again.','Use only for client problems, not missing server-side chats/messages.') 'ms-settings:appsfeatures' }
                '7' { Show-Guide 'OneDrive sync reset' @('Check sync status first; safeguard unsynced changes and pause other file operations.','Use the official OneDrive /reset procedure in the current user session.','A reset causes a full sync and you may need to select folders again.','Open the following official instructions in a browser:','https://support.microsoft.com/en-us/onedrive/reset-onedrive') }
                '9' { Show-AppInventory }
                'a' { Invoke-PrivacyAction '7-Zip folder/copy history' 'Clear only 7-Zip folder and copy destination history? Favorites and archive files are not targeted.' { Clear-SevenZipHistory } }
                '8' { Show-Guide 'Office Quick Repair' @('Save and close all Office applications.','Installed apps > Microsoft 365 / Microsoft Office > Modify > Quick Repair.','For MSI installations use Programs and Features > Change > Repair.','This repairs the installed suite; do not select uninstall.') 'ms-settings:appsfeatures' }
                '0' { return }
                default { Write-Host (Get-UiText 'Invalid option.') }
            }
        }
    }

    function Export-SessionReport {
        if ($isAdmin) { Write-Warning 'Export reports from a non-elevated session.'; return }
        if (-not $report.Count) { Write-Host 'No recorded actions yet.'; return }
        if (-not (Confirm-Action 'Save a local text report containing action names, times and aggregate results? No personal file paths or usernames are included.')) { return }
        if (-not $local -or -not (Test-PlainPath $local)) { throw 'Local application data path unavailable or unsafe.' }
        $parent = Join-Path $local 'CELLNET-HistoryCleaner-Reports'
        if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -ErrorAction Stop | Out-Null }
        if (-not (Test-PlainPath $parent) -or -not (Test-Path -LiteralPath $parent -PathType Container)) { throw 'Report folder is not a plain directory.' }
        $name = 'report-{0}-{1}.txt' -f (Get-Date -Format 'yyyyMMdd-HHmmss'),([guid]::NewGuid().ToString('N').Substring(0,8))
        $dest = Join-Path $parent $name
        $lines = @("CELLNET History Cleaner v$scriptVersion", ('Generated: ' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')), "Windows build: $build", 'Results are local action summaries, not proof of secure erasure or repair success.', '') + $report.ToArray()
        $stream = [IO.File]::Open($dest,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
        try {
            $data = [Text.Encoding]::UTF8.GetBytes(($lines -join [Environment]::NewLine) + [Environment]::NewLine)
            $stream.Write($data,0,$data.Length)
        } finally { $stream.Dispose() }
        Write-Host "Saved: $dest" -ForegroundColor Green
    }

    function Show-ReportMenu {
        while ($true) {
            Show-MenuText "
 [1] View session report
 [2] Export local text report
 [0] Back"
            switch (Read-UiChoice 'Report') {
                '1' { if ($report.Count) { $report | ForEach-Object { Write-Host $_ } } else { Write-Host 'No recorded actions yet.' } }
                '2' { Export-SessionReport }
                '0' { return }
                default { Write-Host (Get-UiText 'Invalid option.') }
            }
        }
    }

    function Show-NetworkMenu {
        while ($true) {
            Show-MenuText "
 [1] Flush DNS resolver cache
 [2] Winsock reset (admin, restart required)
 [3] Network troubleshooter (guided)
 [0] Back"
            switch (Read-UiChoice 'Network') {
                '1' { Invoke-Repair 'DNS flush' 'Flush the Windows DNS resolver cache?' { Clear-DnsClientCache -ErrorAction Stop } }
                '2' { Invoke-Repair 'Winsock reset' 'Reset Winsock catalog? VPN/security network providers may require repair. Do not do this over a remote session. Restart manually afterward.' { Invoke-NativeCommand 'netsh.exe' @('winsock','reset'); Write-Host 'Restart Windows when ready.' } -Admin }
                '3' { Show-Guide 'Network troubleshooter' @('Open Settings > Network & Internet and run the network troubleshooter where available.','Avoid Network reset unless specifically needed; it can remove adapter and VPN configuration.') 'ms-settings:network-status' }
                '0' { return }
                default { Write-Host (Get-UiText 'Invalid option.') }
            }
        }
    }

    function Show-PrivacyMenu {
        while ($true) {
            Show-MenuText "
 [1] Office history (includes local pins)
 [2] Windows recent documents and Explorer suggestions
 [3] Jump Lists / Quick Access reset (includes pins)
 [4] Run dialog history
 [5] Paint recent images (classic registry list)
 [6] Remote Desktop recent addresses (not credentials)
 [7] Activity History settings
 [8] Explorer privacy settings
 [9] Clipboard history (Settings)
 [S] Windows Search history (Settings)
 [F] Original full Office/Windows history cleanup
 [0] Back"
            switch (Read-UiChoice 'Privacy') {
                '1' { Invoke-PrivacyAction 'Office history' 'Remove local Office recent lists and pins?' { Clear-OfficeHistory } }
                '2' { Invoke-PrivacyAction 'Windows recent' 'Clear Windows recent documents and suggestions?' { Clear-WindowsRecent } }
                '3' { Invoke-PrivacyAction 'Jump Lists' 'Reset Jump Lists and Quick Access, including pins?' { Reset-JumpLists } }
                '4' { Invoke-PrivacyAction 'Run history' 'Clear Win+R recent command suggestions?' { Remove-HistoryKey (Join-Path $explorerKey 'RunMRU') } }
                '5' { Invoke-PrivacyAction 'Paint history' 'Clear classic Paint recent file list?' { if (Test-AppsClosed @('mspaint')) { Remove-HistoryKey 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Applets\Paint\Recent File List' } else { $false } } }
                '6' { Invoke-PrivacyAction 'RDP history' 'Clear classic Remote Desktop recent address list?' { Clear-RdpList } }
                '7' { Open-ActivitySettings }
                '8' { Open-ExplorerOptions }
                '9' { Write-Host 'Use Clear clipboard data and Win+V to review pinned items.'; Start-Process 'ms-settings:clipboard' }
                's' { Write-Host 'Find Search history on this device and select Clear device search history.'; Start-Process 'ms-settings:search-permissions' }
                'f' {
                    if (Confirm-Action 'Clear Office and Windows recent lists AND pins?') {
                        if (Test-OfficeClosed) {
                            $a = Clear-OfficeHistory; $b = Clear-WindowsRecent; $c = Reset-JumpLists
                            Show-Result ($a -and $b -and $c)
                            Add-Report 'Full history' $(if ($a -and $b -and $c) {'Automatic steps completed'} else {'Incomplete'})
                            Open-ExplorerOptions
                            [void](Read-Host 'Complete Explorer settings, then press Enter')
                            Open-ActivitySettings
                        }
                    }
                }
                '0' { return }
                default { Write-Host (Get-UiText 'Invalid option.') }
            }
        }
    }

    function Show-BrowserMenu {
        while ($true) {
            Show-MenuText "
 [1] Chrome cache
 [2] Edge cache
 [3] Firefox cache
 [4] All supported browser caches
 [5] Browsing/download history (guided native UI)
 [0] Back"
            switch (Read-UiChoice 'Browser') {
                '1' { Invoke-CacheCleanup 'Chrome cache' }
                '2' { Invoke-CacheCleanup 'Edge cache' }
                '3' { Invoke-CacheCleanup 'Firefox cache' }
                '4' { Invoke-CacheCleanup 'Browsers' }
                '5' { Open-BrowserHistoryGuide }
                '0' { return }
                default { Write-Host (Get-UiText 'Invalid option.') }
            }
        }
    }

    function Show-DiskMenu {
        while ($true) {
            Show-MenuText "
 [1] Scan supported cache/temp categories
 [2] User temp files older than 7 days
 [3] DirectX shader cache
 [4] Windows Storage settings (system temp, Recycle Bin, Windows.old)
 [5] Delivery Optimization cache (admin)
 [6] DISM component store cleanup (admin, no ResetBase)
 [7] NVIDIA/AMD shader caches older than 7 days (preview)
 [8] Windows Disk Cleanup (guided thumbnail/system temp)
 [9] Empty current-user Recycle Bin (permanent, separate authorization)
 [N] NuGet HTTP download cache only
 [0] Back"
            switch (Read-UiChoice 'Disk') {
                '1' { Invoke-CacheCleanup -ScanOnly }
                '2' { Invoke-CacheCleanup 'User temp*' }
                '3' { Invoke-CacheCleanup 'DirectX shader cache' }
                '4' { Write-Host 'Review categories carefully; do not select Downloads unless explicitly authorized.'; Start-Process 'ms-settings:storagesense' }
                '5' { Invoke-Repair 'Delivery Optimization cache' 'Remove unpinned Delivery Optimization cached files?' { if (-not (Get-Command Delete-DeliveryOptimizationCache -ErrorAction SilentlyContinue)) { throw 'Cmdlet unavailable.' }; Delete-DeliveryOptimizationCache -Force -ErrorAction Stop } -Admin }
                '6' { Invoke-Repair 'Component store' 'Run supported DISM StartComponentCleanup? Avoid during updates; may take time.' { Invoke-NativeCommand 'dism.exe' @('/Online','/Cleanup-Image','/StartComponentCleanup') } -Admin }
                '7' { Invoke-CacheCleanup 'GPU' }
                '9' { Clear-UserRecycleBin }
                'n' { Clear-NuGetHttpCache }
                '8' { Show-Guide 'Windows Disk Cleanup' @('Choose the system drive, then select Thumbnails or Temporary files as intended.','Review every checkbox. Do not select Downloads, Recycle Bin or previous Windows installations without authorization.') 'cleanmgr.exe' }
                '0' { return }
                default { Write-Host (Get-UiText 'Invalid option.') }
            }
        }
    }

    function Show-RepairMenu {
        while ($true) {
            Show-MenuText "
 [1] Flush DNS resolver cache
 [2] Reset print spooler queue (admin, all pending jobs lost)
 [3] Reset Microsoft Store cache
 [4] DISM RestoreHealth (admin)
 [5] SFC scan and repair (admin)
 [6] Windows Update troubleshooter (guided)
 [7] Restart Explorer (guided)
 [8] DISM component store analysis (admin, read-only)
 [0] Back"
            switch (Read-UiChoice 'Repair') {
                '1' { Invoke-Repair 'DNS flush' 'Flush the Windows DNS resolver cache?' { Clear-DnsClientCache -ErrorAction Stop } }
                '2' { Invoke-Repair 'Print queue reset' 'Cancel ALL pending print jobs for all users and restart Spooler?' { Reset-PrintQueue } -Admin }
                '3' { Invoke-Repair 'Store cache' 'Reset Microsoft Store cache? Store may open afterward.' { $p = Start-Process 'wsreset.exe' -Wait -PassThru; if ($p.ExitCode -ne 0) { throw "wsreset exited $($p.ExitCode)" } } }
                '4' { Invoke-Repair 'DISM repair' 'Run DISM RestoreHealth? This may download repair content through Windows Update.' { Invoke-NativeCommand 'dism.exe' @('/Online','/Cleanup-Image','/RestoreHealth') } -Admin }
                '5' { Invoke-Repair 'SFC' 'Scan and repair Windows system files?' { Invoke-NativeCommand 'sfc.exe' @('/scannow') } -Admin }
                '6' { Show-Guide 'Windows Update troubleshooting' @('Make sure no update is actively installing and restart if Windows requests it.','Open Settings > Troubleshoot > Other troubleshooters > Windows Update (or Get Help on newer builds).','This tool does not delete the SoftwareDistribution folder or update history.') 'ms-settings:troubleshoot' }
                '7' { Show-Guide 'Restart Explorer' @('Finish any file copies and save work.','Open Task Manager (Ctrl+Shift+Esc), select Windows Explorer, then Restart.','This interrupts Explorer windows and the taskbar temporarily.') }
                '8' { Invoke-Repair 'Component store analysis' 'Analyze component store size and cleanup recommendation (no changes)?' { Invoke-NativeCommand 'dism.exe' @('/Online','/Cleanup-Image','/AnalyzeComponentStore') } -Admin }
                '0' { return }
                default { Write-Host (Get-UiText 'Invalid option.') }
            }
        }
    }

    while ($true) {
        Write-Host ''
        Write-Host '======================================================' -ForegroundColor Cyan
        Write-Host "              CELLNET HISTORY CLEANER v$scriptVersion" -ForegroundColor Cyan
        Write-Host '======================================================' -ForegroundColor Cyan
        Write-Host " OS:     $winName | Build $build"
        Write-Host " Office: $officeLabel"
        Write-Host " User:   $env:USERDOMAIN\$env:USERNAME | Admin: $isAdmin"
        Write-Host " UI:     $uiLanguage (menus and confirmations; detailed output in English)"
        try {
            $drive = Get-PSDrive -Name ($env:SystemDrive.TrimEnd(':')) -ErrorAction Stop
            Write-Host (' Disk:   {0:N1} GiB free' -f ($drive.Free / 1GB))
        } catch { }
        Show-MenuText "
 [1] Privacy and history
 [2] Browser cleanup
 [3] Disk space cleanup
 [4] Repair and maintenance
 [5] Scan recoverable cache/temp space
 [6] Standard cache/temp cleanup (preview first)
 [7] Application cleanup and repair
 [8] Network repair
 [9] System overview (read-only diagnostics)
 [R] Session report / export
 [L] Language / Nyelv
 [0] Exit"
        try {
            switch (Read-UiChoice 'Select an option') {
                '1' { Show-PrivacyMenu }
                '2' { Show-BrowserMenu }
                '3' { Show-DiskMenu }
                '4' { Show-RepairMenu }
                '5' { Invoke-CacheCleanup -ScanOnly }
                '6' { Invoke-CacheCleanup 'Standard' }
                '7' { Show-ApplicationMenu }
                '8' { Show-NetworkMenu }
                '9' { Show-SystemOverview }
                'r' { Show-ReportMenu }
                'l' { $languageChoice = Read-Host 'English [E] / Magyar [H]'; if ($languageChoice -eq 'h') { $uiLanguage = 'hu' } elseif ($languageChoice -eq 'e') { $uiLanguage = 'en' } }
                '0' { return }
                default { Write-Host (Get-UiText 'Invalid option.') }
            }
        } catch { Write-Warning $_.Exception.Message }
    }
}
) {
                Write-Host ($Matches[1] + (Get-UiText $Matches[2]))
            } else { Write-Host $line }
        }
    }

    function Read-UiChoice([string]$Prompt) {
        return (Read-Host (Get-UiText $Prompt))
    }

    function Clear-SevenZipHistory {
        if (-not (Test-AppsClosed @('7zFM','7zG','7z','7za','7zr'))) { return $false }
        # The File Manager stores these two lists as registry values, not subkeys.
        # Do not touch panel paths, favorites, compression settings or other values.
        $key = 'HKCU:\Software\7-Zip\FM'
        try {
            if (Test-Path -LiteralPath $key) {
                $present = (Get-Item -LiteralPath $key).GetValueNames()
                foreach ($name in @('FolderHistory','CopyHistory')) {
                    if ($present -contains $name) {
                        Remove-ItemProperty -LiteralPath $key -Name $name -ErrorAction Stop
                    }
                }
            }
            return $true
        } catch { Write-Warning '7-Zip folder/copy history cleanup incomplete.'; return $false }
    }

    function Confirm-Action([string]$Message) {
        Write-Host $Message -ForegroundColor Yellow
        return ((Read-Host 'Proceed? [y/N]') -eq 'y')
    }

    function Remove-HistoryKey([string]$Path) {
        try {
            if (Test-Path -LiteralPath $Path) {
                Remove-Item -LiteralPath $Path -Recurse -Force -ErrorAction Stop
                Write-Host "  Cleared: $Path" -ForegroundColor Green
                return $true
            }
            return $true
        } catch { Write-Warning "Could not clear $Path : $($_.Exception.Message)"; return $false }
    }

    function Remove-ListFiles([string]$Directory, [string[]]$Extensions) {
        $ok = $true
        try {
            if (-not (Test-Path -LiteralPath $Directory -PathType Container)) { return $true }
            if (-not (Test-PlainPath $Directory)) { Write-Warning 'Unsafe recent-list path skipped.'; return $false }
            $files = @(Get-ChildItem -LiteralPath $Directory -File -Force -ErrorAction Stop | Where-Object { $Extensions -contains $_.Extension })
            foreach ($file in $files) {
                try { if (-not (Test-PlainPath $file.FullName)) { $ok = $false; continue }; Remove-Item -LiteralPath $file.FullName -Force -ErrorAction Stop }
                catch { $ok = $false; Write-Warning "Could not remove a list entry in $Directory : $($_.Exception.Message)" }
            }
            Write-Host "  Processed $($files.Count) list file(s) in $Directory"
        } catch { $ok = $false; Write-Warning $_.Exception.Message }
        return $ok
    }

    function Test-OfficeClosed {
        $session = (Get-Process -Id $PID).SessionId
        $running = @(Get-Process -Name $officeProcesses -ErrorAction SilentlyContinue | Where-Object { $_.SessionId -eq $session })
        if ($running.Count) {
            Write-Warning ('Save your work and close: ' + (($running.ProcessName | Sort-Object -Unique) -join ', '))
            return $false
        }
        return $true
    }

    function Clear-OfficeHistory {
        if (-not (Test-OfficeClosed)) { return $false }
        Write-Host 'Office: removing local recent-file and recent-folder lists (including local pins).'
        $ok = $true
        # 14.0 = 2010; 15.0 = 2013; 16.0 = 2016, 2019, 2021, 2024, Microsoft 365.
        foreach ($version in @('14.0','15.0','16.0')) {
            foreach ($app in $officeApps) {
                $base = Join-Path (Join-Path $officeRoot $version) $app
                foreach ($leaf in @('File MRU','Place MRU','Recent Templates')) {
                    if (-not (Remove-HistoryKey (Join-Path $base $leaf))) { $ok = $false }
                }
                $userMru = Join-Path $base 'User MRU'
                # Remove only history subkeys, not the account identity container.
                try {
                    if (Test-Path -LiteralPath $userMru) {
                        foreach ($account in @(Get-ChildItem -LiteralPath $userMru -ErrorAction Stop)) {
                            foreach ($leaf in @('File MRU','Place MRU','Recent Templates')) {
                                if (-not (Remove-HistoryKey (Join-Path $account.PSPath $leaf))) { $ok = $false }
                            }
                        }
                    }
                } catch { $ok = $false; Write-Warning $_.Exception.Message }
            }
        }
        if (-not (Remove-ListFiles $officeRecent @('.lnk','.url'))) { $ok = $false }
        Write-Host '  Cloud recent files/favorites may return when Office synchronizes.' -ForegroundColor Yellow
        return $ok
    }

    function Clear-WindowsRecent {
        Write-Host 'Windows: clearing recent-document usage lists and Explorer address/search suggestions.'
        $ok = $true
        # Supported Windows Shell API. Do not remove arbitrary user files.
        try {
            if (-not ('Cellnet.HistoryShell' -as [type])) {
                Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
namespace Cellnet {
    public static class HistoryShell {
        [DllImport("shell32.dll")]
        public static extern void SHAddToRecentDocs(uint flags, IntPtr item);
    }
}
'@
            }
            [Cellnet.HistoryShell]::SHAddToRecentDocs(2, [IntPtr]::Zero)
            Write-Host '  Windows Shell recent documents cleared.' -ForegroundColor Green
        } catch { $ok = $false; Write-Warning "Shell clear failed: $($_.Exception.Message)" }
        if (-not (Remove-ListFiles $windowsRecent @('.lnk','.url'))) { $ok = $false }
        foreach ($leaf in @('TypedPaths','WordWheelQuery')) {
            if (-not (Remove-HistoryKey (Join-Path $explorerKey $leaf))) { $ok = $false }
        }
        return $ok
    }

    function Reset-JumpLists {
        Write-Host 'Windows: resetting cached Jump Lists, including user-pinned files/folders and Quick Access pins.'
        $ok = $true
        if (-not (Remove-ListFiles (Join-Path $windowsRecent 'AutomaticDestinations') @('.automaticDestinations-ms'))) { $ok = $false }
        if (-not (Remove-ListFiles (Join-Path $windowsRecent 'CustomDestinations') @('.customDestinations-ms'))) { $ok = $false }
        Write-Host '  Pinned applications on the taskbar are not targeted.'
        return $ok
    }

    function Open-ActivitySettings {
        Write-Host 'Windows activity history: finish through the supported Settings page.' -ForegroundColor Cyan
        Write-Host '  Select Clear / Clear history (Torles in Hungarian) if available.'
        Write-Host '  Optionally turn off Store my activity history on this device.'
        Write-Host '  Windows 11 has no Windows 10-style Timeline; settings vary by build.'
        try { Start-Process 'ms-settings:privacy-activityhistory' -ErrorAction Stop }
        catch { Write-Warning 'Could not open Settings. Use Settings > Privacy (and security) > Activity history, if available.' }
    }

    function Open-ExplorerOptions {
        Write-Host 'In File Explorer Options > General > Privacy, click Clear.'
        Write-Host 'You can also turn off recent files and frequently used folders there.'
        try { Start-Process 'control.exe' -ArgumentList 'folders' -ErrorAction Stop }
        catch { Write-Warning 'Open File Explorer Options manually.' }
    }

    function Show-Result([bool]$Ok) {
        if ($Ok) { Write-Host 'Selected automatic cleanup completed.' -ForegroundColor Green }
        else { Write-Warning 'Cleanup was incomplete. Review warnings, close affected apps, sign out/in and retry if needed.' }
        Write-Host 'Sign out and back in if Explorer still shows cached items.'
    }


    $isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    $local = [Environment]::GetFolderPath([Environment+SpecialFolder]::LocalApplicationData)
    if ($isAdmin) { Write-Warning 'Elevated session: use only for authorized system repair. Run user cache cleanup non-elevated.' }
    $report = New-Object 'System.Collections.Generic.List[string]'

    function Add-Report([string]$Label, [string]$Result) {
        $report.Add(('{0:HH:mm:ss} | {1} | {2}' -f (Get-Date), $Label, $Result))
    }

    function Test-AppsClosed([string[]]$Names) {
        $session = (Get-Process -Id $PID).SessionId
        $running = @(Get-Process -Name $Names -ErrorAction SilentlyContinue | Where-Object { $_.SessionId -eq $session })
        if ($running.Count) {
            Write-Warning ('Save work and exit completely: ' + (($running.ProcessName | Sort-Object -Unique) -join ', '))
            return $false
        }
        return $true
    }

    function Test-PlainPath([string]$Path) {
        # Reject UNC, drive roots, junctions/symlinks and missing or inaccessible components.
        try {
            $full = [IO.Path]::GetFullPath($Path)
            if ($full -notmatch '^[A-Za-z]:\\' -or $full -eq [IO.Path]::GetPathRoot($full)) { return $false }
            $current = $full
            while ($current -and $current -ne [IO.Path]::GetPathRoot($current)) {
                $item = Get-Item -LiteralPath $current -Force -ErrorAction Stop
                if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { return $false }
                $current = [IO.Path]::GetDirectoryName($current)
            }
            return $true
        } catch { return $false }
    }

    function Get-CleanupFiles([string]$Root, [datetime]$Before = [datetime]::MaxValue, [string]$Pattern = '*') {
        # Never recurse through directory links. Return files only, not directory deletion commands.
        if (-not (Test-PlainPath $Root)) { return }
        if (-not (Test-Path -LiteralPath $Root -PathType Container)) { return }
        $pending = New-Object 'System.Collections.Generic.Stack[string]'
        $pending.Push($Root)
        while ($pending.Count -gt 0) {
            $dir = $pending.Pop()
            if (-not (Test-PlainPath $dir)) { continue }
            try { $children = @(Get-ChildItem -LiteralPath $dir -Force -ErrorAction Stop) }
            catch { Write-Warning 'An inaccessible cache directory was skipped.'; continue }
            foreach ($item in $children) {
                if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
                if ($item.PSIsContainer) { $pending.Push($item.FullName) }
                elseif ($item.Name -like $Pattern -and $item.LastWriteTimeUtc -lt $Before) { $item }
            }
        }
    }

    function Get-CacheTargets {
        # Standard local profile paths only. No cookie, login, session or history databases.
        if (-not $local) { return }
        [pscustomobject]@{ Label='User temp (older than 7 days)'; Root=(Join-Path $local 'Temp'); Before=[datetime]::UtcNow.AddDays(-7); Apps=@(); Pattern='*' }
        [pscustomobject]@{ Label='DirectX shader cache'; Root=(Join-Path $local 'D3DSCache'); Before=[datetime]::MaxValue; Apps=@(); Pattern='*' }
        foreach ($gpu in @(
            @{ Label='NVIDIA shader cache'; Leaf='NVIDIA\DXCache' },
            @{ Label='NVIDIA shader cache'; Leaf='NVIDIA\GLCache' },
            @{ Label='AMD shader cache'; Leaf='AMD\DxCache' },
            @{ Label='AMD shader cache'; Leaf='AMD\GLCache' },
            @{ Label='AMD shader cache'; Leaf='AMD\VkCache' }
        )) {
            [pscustomobject]@{ Label=$gpu.Label; Root=(Join-Path $local $gpu.Leaf); Before=[datetime]::UtcNow.AddDays(-7); Apps=@(); Pattern='*' }
        }
        foreach ($browser in @(
            @{ Label='Chrome'; Base='Google\Chrome\User Data'; Apps=@('chrome') },
            @{ Label='Edge'; Base='Microsoft\Edge\User Data'; Apps=@('msedge') }
        )) {
            $base = Join-Path $local $browser.Base
            if (-not (Test-PlainPath $base)) { continue }
            foreach ($profile in @(Get-ChildItem -LiteralPath $base -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq 'Default' -or $_.Name -match '^Profile \d+$' })) {
                if (-not (Test-PlainPath $profile.FullName)) { continue }
                foreach ($leaf in @('Cache','Code Cache','GPUCache')) {
                    [pscustomobject]@{ Label=($browser.Label + ' cache'); Root=(Join-Path $profile.FullName $leaf); Before=[datetime]::MaxValue; Apps=$browser.Apps; Pattern='*' }
                }
            }
        }
        $ff = Join-Path $local 'Mozilla\Firefox\Profiles'
        if (Test-PlainPath $ff) {
            foreach ($profile in @(Get-ChildItem -LiteralPath $ff -Directory -Force -ErrorAction SilentlyContinue)) {
                if (-not (Test-PlainPath $profile.FullName)) { continue }
                [pscustomobject]@{ Label='Firefox cache'; Root=(Join-Path $profile.FullName 'cache2'); Before=[datetime]::MaxValue; Apps=@('firefox'); Pattern='*' }
            }
        }
    }

    function Invoke-CacheCleanup([string]$Category = '*', [switch]$ScanOnly) {
        if ($isAdmin -and -not $ScanOnly) {
            Write-Warning 'Run user cache/temp cleanup in a non-elevated PowerShell session. Elevated sessions are reserved for system repairs.'
            return
        }
        $targets = @(Get-CacheTargets | Where-Object { if ($Category -eq 'Browsers') { $_.Label -in @('Chrome cache','Edge cache','Firefox cache') } elseif ($Category -eq 'Standard') { $_.Label -in @('User temp (older than 7 days)','DirectX shader cache','Chrome cache','Edge cache','Firefox cache') } elseif ($Category -eq 'GPU') { $_.Label -in @('NVIDIA shader cache','AMD shader cache') } else { $_.Label -like $Category } })
        $plan = New-Object 'System.Collections.Generic.List[object]'
        $seen = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
        foreach ($target in $targets) {
            if (-not $ScanOnly -and $target.Apps.Count -and -not (Test-AppsClosed $target.Apps)) { continue }
            foreach ($file in @(Get-CleanupFiles $target.Root $target.Before $target.Pattern)) {
                if ($seen.Add($file.FullName)) {
                    $plan.Add([pscustomobject]@{ Label=$target.Label; Path=$file.FullName; Bytes=$file.Length; Before=$target.Before; Apps=$target.Apps })
                }
            }
        }
        if (-not $plan.Count) { Write-Host 'No eligible files found (or paths/apps skipped).'; return }
        Write-Host 'Estimated logical file sizes; locked files may not be removable.' -ForegroundColor Cyan
        foreach ($group in @($plan | Group-Object Label)) {
            $bytes = ($group.Group | Measure-Object Bytes -Sum).Sum
            Write-Host ('  {0,-35} {1,8:N1} MiB ({2} files)' -f $group.Name, ($bytes / 1MB), $group.Count)
        }
        if ($ScanOnly) { return }
        if (-not (Confirm-Action 'Remove the listed eligible cache/temp files? Save work and close applications first; old temp files can still be in use.')) { return }
        $deleted = 0; $skipped = 0; [long]$bytesRemoved = 0
        foreach ($group in @($plan | Group-Object Label)) {
            $apps = $group.Group[0].Apps
            if ($apps.Count -and -not (Test-AppsClosed $apps)) { $skipped += $group.Count; continue }
            foreach ($entry in $group.Group) {
                try {
                    if (-not (Test-PlainPath $entry.Path)) { $skipped++; continue }
                    $item = Get-Item -LiteralPath $entry.Path -Force -ErrorAction Stop
                    if ($item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -or $item.LastWriteTimeUtc -ge $entry.Before) { $skipped++; continue }
                    $size = $item.Length
                    Remove-Item -LiteralPath $entry.Path -Force -ErrorAction Stop
                    $deleted++; $bytesRemoved += $size
                } catch { $skipped++ }
            }
        }
        $summary = '{0} files removed; {1:N1} MiB logical size; {2} skipped/failed' -f $deleted, ($bytesRemoved / 1MB), $skipped
        Write-Host $summary -ForegroundColor Cyan
        Add-Report "Cache cleanup ($Category)" $summary
    }

    function Invoke-PrivacyAction([string]$Label, [string]$Prompt, [scriptblock]$Action) {
        if (-not (Confirm-Action $Prompt)) { return }
        try {
            $ok = & $Action
            Show-Result ([bool]$ok)
            Add-Report $Label $(if ($ok) { 'Completed' } else { 'Incomplete' })
        } catch { Write-Warning $_.Exception.Message; Add-Report $Label 'Failed' }
    }

    function Clear-RdpList {
        if (-not (Test-AppsClosed @('mstsc'))) { return $false }
        $key = 'HKCU:\Software\Microsoft\Terminal Server Client\Default'
        try {
            if (Test-Path -LiteralPath $key) {
                foreach ($name in (Get-Item -LiteralPath $key).GetValueNames()) {
                    if ($name -match '^MRU\d+$') { Remove-ItemProperty -LiteralPath $key -Name $name -ErrorAction Stop }
                }
            }
            return $true
        } catch { Write-Warning 'RDP recent list cleanup incomplete.'; return $false }
    }

    function Open-BrowserHistoryGuide {
        Write-Host 'Open Chrome, Edge or Firefox in the intended profile and press Ctrl+Shift+Delete.'
        Write-Host 'Choose the desired time range and ONLY browsing/download history (and cache if desired).'
        Write-Host 'Leave cookies/site data, passwords, autofill, permissions and other items unchecked.'
        Write-Host 'Review sync settings first: deleting synced history can affect other devices.'
        Write-Host 'Repeat for each profile. This tool does not modify browser history databases.'
    }

    function Invoke-Repair([string]$Label, [string]$Prompt, [scriptblock]$Action, [switch]$Admin) {
        if ($Admin -and [Environment]::Is64BitOperatingSystem -and -not [Environment]::Is64BitProcess) { Write-Warning 'Use 64-bit PowerShell for system maintenance.'; return }
        if ($Admin -and -not $isAdmin) { Write-Warning 'Requires administrator privileges. Reopen PowerShell elevated under the same authorized user.'; return }
        if (-not (Confirm-Action $Prompt)) { return }
        try { & $Action; Write-Host 'Command completed; check application behavior.' -ForegroundColor Green; Add-Report $Label 'Command completed' }
        catch { Write-Warning $_.Exception.Message; Add-Report $Label 'Failed or incomplete' }
    }

    function Reset-PrintQueue {
        # System-wide. Only standard spool directory; refuse nonstandard configuration.
        $root = Join-Path $env:SystemRoot 'System32\spool\PRINTERS'
        $configured = (Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Print\Printers' -ErrorAction Stop).DefaultSpoolDirectory
        if ($configured -and ([Environment]::ExpandEnvironmentVariables($configured).TrimEnd('\') -ne $root.TrimEnd('\'))) { throw 'Custom spool directory detected; use manual repair.' }
        if (-not (Test-PlainPath $root)) { throw 'Spool directory is missing or unsafe.' }
        $service = Get-Service Spooler -ErrorAction Stop
        if ($service.Status -ne 'Running') { throw 'Spooler is not running. Diagnose the service before resetting its queue.' }
        $count = 0
        try {
            Stop-Service Spooler -ErrorAction Stop
            $service.WaitForStatus('Stopped', [TimeSpan]::FromSeconds(15))
            if (-not (Test-PlainPath $root)) { throw 'Spool path changed or became unsafe.' }
            foreach ($file in @(Get-ChildItem -LiteralPath $root -File -Force -ErrorAction Stop)) {
                if ($file.Extension -in @('.spl','.shd') -and (Test-PlainPath $file.FullName)) {
                    Remove-Item -LiteralPath $file.FullName -Force -ErrorAction Stop
                    $count++
                }
            }
        } finally {
            Start-Service Spooler -ErrorAction Stop
            $service.WaitForStatus('Running', [TimeSpan]::FromSeconds(15))
        }
        Write-Host "Removed $count spool files. Spooler restarted."
    }

    function Invoke-NativeCommand([string]$Exe, [string[]]$Arguments) {
        & $Exe @Arguments
        if ($LASTEXITCODE -ne 0) { throw "$Exe returned exit code $LASTEXITCODE" }
    }

    function Show-Guide([string]$Label, [string[]]$Steps, [string]$Settings = '') {
        Write-Host ""
        Write-Host $Label -ForegroundColor Cyan
        foreach ($step in $Steps) { Write-Host "  $step" }
        if ($Settings) {
            try { Start-Process $Settings -ErrorAction Stop }
            catch { Write-Warning 'Could not open the requested page. Follow the manual steps.' }
        }
        Add-Report $Label 'Instructions displayed; manual action not verified'
        [void](Read-UiChoice 'Press Enter to return')
    }

    function Get-AppInventory {
        # Read-only, no Win32_Product (which can trigger MSI repair).
        $names = @()
        foreach ($root in @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall',
                            'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall',
                            'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall')) {
            if (Test-Path -LiteralPath $root) {
                foreach ($entry in @(Get-ChildItem -LiteralPath $root -ErrorAction SilentlyContinue)) {
                    $props = Get-ItemProperty -LiteralPath $entry.PSPath -ErrorAction SilentlyContinue
                    if ($props.DisplayName) { $names += [string]$props.DisplayName }
                }
            }
        }
        foreach ($app in @(
            @{ Name='Google Chrome'; Pattern='Google Chrome' },
            @{ Name='Microsoft Edge'; Pattern='Microsoft Edge' },
            @{ Name='Mozilla Firefox'; Pattern='Mozilla Firefox' },
            @{ Name='LibreOffice'; Pattern='LibreOffice' },
            @{ Name='VLC'; Pattern='VLC media player' },
            @{ Name='Adobe Acrobat/Reader'; Pattern='Adobe Acrobat|Adobe Reader' },
            @{ Name='WinRAR'; Pattern='WinRAR' },
            @{ Name='7-Zip'; Pattern='7-Zip' },
            @{ Name='Microsoft OneDrive'; Pattern='Microsoft OneDrive' },
            @{ Name='Microsoft Teams (desktop)'; Pattern='Microsoft Teams' }
        )) {
            $found = @($names | Where-Object { $_ -match $app.Pattern }).Count -gt 0
            [pscustomobject]@{ Name=$app.Name; Detected=$found }
        }
    }

    function Show-AppInventory {
        Write-Host 'Installed application hints (registry registrations only; portable/Store apps may not appear).'
        foreach ($app in @(Get-AppInventory)) {
            $status = if ($app.Detected) { 'Detected' } else { 'Not detected' }
            Write-Host ('  {0,-28} {1}' -f $app.Name,$status)
        }
        if (Get-Command dotnet.exe -CommandType Application -ErrorAction SilentlyContinue) { Write-Host '  .NET CLI available on PATH (SDK availability not verified)' }
        Write-Host 'No installation, repair or inventory upload was performed.'
        [void](Read-UiChoice 'Press Enter to return')
    }

    function Clear-UserRecycleBin {
        if ($isAdmin) { Write-Warning 'Use a non-elevated session for current-user Recycle Bin cleanup.'; return }
        if (-not (Get-Command Clear-RecycleBin -ErrorAction SilentlyContinue)) { Write-Warning 'Recycle Bin cmdlet unavailable. Use Windows Storage settings.'; return }
        Write-Warning 'This permanently removes the current user Recycle Bin contents on all drives. Files cannot be restored from the bin afterward.'
        Write-Host 'Inspect the Recycle Bin yourself before continuing.'
        if ((Read-Host 'Type EMPTY to explicitly authorize permanent deletion') -cne 'EMPTY') { return }
        try {
            Clear-RecycleBin -Confirm:$false -ErrorAction Stop
            Add-Report 'Recycle Bin' 'Command completed (current user)'
            Write-Host 'Recycle Bin clear command completed.' -ForegroundColor Green
        } catch { Write-Warning 'Recycle Bin clear did not complete; check the bin manually.'; Add-Report 'Recycle Bin' 'Incomplete or unavailable' }
    }

    function Clear-NuGetHttpCache {
        if ($isAdmin) { Write-Warning 'Use non-elevated PowerShell for developer cache cleanup.'; return }
        $cmd = Get-Command dotnet.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $cmd) { Write-Warning '.NET CLI not found. No cleanup performed.'; return }
        if (-not (Test-AppsClosed @('devenv','MSBuild','dotnet','nuget'))) { return }
        if (-not (Confirm-Action 'Clear only the NuGet HTTP download cache? Later restores may need network access. Installed packages and global-packages are not targeted.')) { return }
        try {
            Invoke-NativeCommand $cmd.Source @('nuget','locals','http-cache','--clear')
            Add-Report 'NuGet HTTP cache' 'Command completed'
        } catch { Write-Warning 'NuGet HTTP cache command failed; an installed SDK is required.'; Add-Report 'NuGet HTTP cache' 'Failed' }
    }

    function Show-SystemOverview {
        Write-Host 'Read-only diagnostic snapshot (no serial numbers or product keys).' -ForegroundColor Cyan
        Write-Host ('Windows: {0} | build {1}' -f $winName,$build)
        Write-Host ('PowerShell: {0} | 64-bit process: {1}' -f $PSVersionTable.PSVersion,[Environment]::Is64BitProcess)
        Write-Host ('Office: {0}' -f $officeLabel)
        try {
            $ram = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop
            Write-Host ('RAM: {0:N1} GiB total, {1:N1} GiB free' -f ($ram.TotalVisibleMemorySize / 1MB),($ram.FreePhysicalMemory / 1MB))
        } catch { Write-Warning 'Memory information unavailable.' }
        try {
            Get-CimInstance -ClassName Win32_LogicalDisk -Filter 'DriveType = 3' -ErrorAction Stop | ForEach-Object {
                Write-Host ('Drive {0} : {1:N1} GiB free / {2:N1} GiB' -f $_.DeviceID,($_.FreeSpace / 1GB),($_.Size / 1GB))
            }
        } catch { Write-Warning 'Disk information unavailable.' }
        foreach ($name in @('Spooler','wuauserv','BITS')) {
            $svc = Get-Service -Name $name -ErrorAction SilentlyContinue
            if ($svc) { Write-Host ('Service {0}: {1}' -f $name,$svc.Status) }
        }
        [void](Read-UiChoice 'Press Enter to return')
    }

    function Show-ApplicationMenu {
        while ($true) {
            Show-MenuText "
 [1] LibreOffice recent documents (guided)
 [2] VLC recent media (guided)
 [3] Acrobat/Reader recent PDFs (guided)
 [4] WinRAR recent archives (guided)
 [5] Notepad previous session (guided; save first)
 [6] Microsoft Teams reset (guided; local app data may be lost)
 [7] OneDrive sync reset (guided)
 [8] Microsoft Office Quick Repair (guided)
 [9] Installed application detection
 [A] 7-Zip folder/copy history (automatic)
 [0] Back"
            switch (Read-UiChoice 'Applications') {
                '1' { Show-Guide 'LibreOffice recent documents' @('Open LibreOffice Start Center with no document open.','Open the Recent Documents dropdown and select Clear Recent Documents.','Do not remove documents from disk.') }
                '2' { Show-Guide 'VLC recent media' @('Open VLC > Media > Open Recent Media > Clear.','Windows Jump Lists are handled separately in Privacy and history.') }
                '3' { Show-Guide 'Acrobat/Reader recent PDFs' @('Open Home > Recent. Select the desired entries and choose Remove from Recent if offered.','Do not choose Delete. Cloud and starred entries may be separate.') }
                '4' { Show-Guide 'WinRAR recent archives' @('Open WinRAR > Options > Clear history (supported versions).','Choose only the recent archive/path lists you want cleared.') }
                '5' { Show-Guide 'Notepad session' @('Save every open tab that contains needed content before closing it.','On supported Windows 11 Notepad versions, open Settings and choose the option to start a new session.','Do not delete the TabState or session storage; it can contain unsaved text.') }
                '6' { Show-Guide 'Microsoft Teams reset' @('Save work, fully quit Teams and check that any important local data is backed up.','For new Teams: Installed apps > Microsoft Teams > Advanced options > Reset.','Reset removes local app data/preferences and may require signing in again.','Use only for client problems, not missing server-side chats/messages.') 'ms-settings:appsfeatures' }
                '7' { Show-Guide 'OneDrive sync reset' @('Check sync status first; safeguard unsynced changes and pause other file operations.','Use the official OneDrive /reset procedure in the current user session.','A reset causes a full sync and you may need to select folders again.','Open the following official instructions in a browser:','https://support.microsoft.com/en-us/onedrive/reset-onedrive') }
                '9' { Show-AppInventory }
                'a' { Invoke-PrivacyAction '7-Zip folder/copy history' 'Clear only 7-Zip folder and copy destination history? Favorites and archive files are not targeted.' { Clear-SevenZipHistory } }
                '8' { Show-Guide 'Office Quick Repair' @('Save and close all Office applications.','Installed apps > Microsoft 365 / Microsoft Office > Modify > Quick Repair.','For MSI installations use Programs and Features > Change > Repair.','This repairs the installed suite; do not select uninstall.') 'ms-settings:appsfeatures' }
                '0' { return }
                default { Write-Host (Get-UiText 'Invalid option.') }
            }
        }
    }

    function Export-SessionReport {
        if ($isAdmin) { Write-Warning 'Export reports from a non-elevated session.'; return }
        if (-not $report.Count) { Write-Host 'No recorded actions yet.'; return }
        if (-not (Confirm-Action 'Save a local text report containing action names, times and aggregate results? No personal file paths or usernames are included.')) { return }
        if (-not $local -or -not (Test-PlainPath $local)) { throw 'Local application data path unavailable or unsafe.' }
        $parent = Join-Path $local 'CELLNET-HistoryCleaner-Reports'
        if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -ErrorAction Stop | Out-Null }
        if (-not (Test-PlainPath $parent) -or -not (Test-Path -LiteralPath $parent -PathType Container)) { throw 'Report folder is not a plain directory.' }
        $name = 'report-{0}-{1}.txt' -f (Get-Date -Format 'yyyyMMdd-HHmmss'),([guid]::NewGuid().ToString('N').Substring(0,8))
        $dest = Join-Path $parent $name
        $lines = @("CELLNET History Cleaner v$scriptVersion", ('Generated: ' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')), "Windows build: $build", 'Results are local action summaries, not proof of secure erasure or repair success.', '') + $report.ToArray()
        $stream = [IO.File]::Open($dest,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
        try {
            $data = [Text.Encoding]::UTF8.GetBytes(($lines -join [Environment]::NewLine) + [Environment]::NewLine)
            $stream.Write($data,0,$data.Length)
        } finally { $stream.Dispose() }
        Write-Host "Saved: $dest" -ForegroundColor Green
    }

    function Show-ReportMenu {
        while ($true) {
            Show-MenuText "
 [1] View session report
 [2] Export local text report
 [0] Back"
            switch (Read-UiChoice 'Report') {
                '1' { if ($report.Count) { $report | ForEach-Object { Write-Host $_ } } else { Write-Host 'No recorded actions yet.' } }
                '2' { Export-SessionReport }
                '0' { return }
                default { Write-Host (Get-UiText 'Invalid option.') }
            }
        }
    }

    function Show-NetworkMenu {
        while ($true) {
            Show-MenuText "
 [1] Flush DNS resolver cache
 [2] Winsock reset (admin, restart required)
 [3] Network troubleshooter (guided)
 [0] Back"
            switch (Read-UiChoice 'Network') {
                '1' { Invoke-Repair 'DNS flush' 'Flush the Windows DNS resolver cache?' { Clear-DnsClientCache -ErrorAction Stop } }
                '2' { Invoke-Repair 'Winsock reset' 'Reset Winsock catalog? VPN/security network providers may require repair. Do not do this over a remote session. Restart manually afterward.' { Invoke-NativeCommand 'netsh.exe' @('winsock','reset'); Write-Host 'Restart Windows when ready.' } -Admin }
                '3' { Show-Guide 'Network troubleshooter' @('Open Settings > Network & Internet and run the network troubleshooter where available.','Avoid Network reset unless specifically needed; it can remove adapter and VPN configuration.') 'ms-settings:network-status' }
                '0' { return }
                default { Write-Host (Get-UiText 'Invalid option.') }
            }
        }
    }

    function Show-PrivacyMenu {
        while ($true) {
            Show-MenuText "
 [1] Office history (includes local pins)
 [2] Windows recent documents and Explorer suggestions
 [3] Jump Lists / Quick Access reset (includes pins)
 [4] Run dialog history
 [5] Paint recent images (classic registry list)
 [6] Remote Desktop recent addresses (not credentials)
 [7] Activity History settings
 [8] Explorer privacy settings
 [9] Clipboard history (Settings)
 [S] Windows Search history (Settings)
 [F] Original full Office/Windows history cleanup
 [0] Back"
            switch (Read-UiChoice 'Privacy') {
                '1' { Invoke-PrivacyAction 'Office history' 'Remove local Office recent lists and pins?' { Clear-OfficeHistory } }
                '2' { Invoke-PrivacyAction 'Windows recent' 'Clear Windows recent documents and suggestions?' { Clear-WindowsRecent } }
                '3' { Invoke-PrivacyAction 'Jump Lists' 'Reset Jump Lists and Quick Access, including pins?' { Reset-JumpLists } }
                '4' { Invoke-PrivacyAction 'Run history' 'Clear Win+R recent command suggestions?' { Remove-HistoryKey (Join-Path $explorerKey 'RunMRU') } }
                '5' { Invoke-PrivacyAction 'Paint history' 'Clear classic Paint recent file list?' { if (Test-AppsClosed @('mspaint')) { Remove-HistoryKey 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Applets\Paint\Recent File List' } else { $false } } }
                '6' { Invoke-PrivacyAction 'RDP history' 'Clear classic Remote Desktop recent address list?' { Clear-RdpList } }
                '7' { Open-ActivitySettings }
                '8' { Open-ExplorerOptions }
                '9' { Write-Host 'Use Clear clipboard data and Win+V to review pinned items.'; Start-Process 'ms-settings:clipboard' }
                's' { Write-Host 'Find Search history on this device and select Clear device search history.'; Start-Process 'ms-settings:search-permissions' }
                'f' {
                    if (Confirm-Action 'Clear Office and Windows recent lists AND pins?') {
                        if (Test-OfficeClosed) {
                            $a = Clear-OfficeHistory; $b = Clear-WindowsRecent; $c = Reset-JumpLists
                            Show-Result ($a -and $b -and $c)
                            Add-Report 'Full history' $(if ($a -and $b -and $c) {'Automatic steps completed'} else {'Incomplete'})
                            Open-ExplorerOptions
                            [void](Read-Host 'Complete Explorer settings, then press Enter')
                            Open-ActivitySettings
                        }
                    }
                }
                '0' { return }
                default { Write-Host (Get-UiText 'Invalid option.') }
            }
        }
    }

    function Show-BrowserMenu {
        while ($true) {
            Show-MenuText "
 [1] Chrome cache
 [2] Edge cache
 [3] Firefox cache
 [4] All supported browser caches
 [5] Browsing/download history (guided native UI)
 [0] Back"
            switch (Read-UiChoice 'Browser') {
                '1' { Invoke-CacheCleanup 'Chrome cache' }
                '2' { Invoke-CacheCleanup 'Edge cache' }
                '3' { Invoke-CacheCleanup 'Firefox cache' }
                '4' { Invoke-CacheCleanup 'Browsers' }
                '5' { Open-BrowserHistoryGuide }
                '0' { return }
                default { Write-Host (Get-UiText 'Invalid option.') }
            }
        }
    }

    function Show-DiskMenu {
        while ($true) {
            Show-MenuText "
 [1] Scan supported cache/temp categories
 [2] User temp files older than 7 days
 [3] DirectX shader cache
 [4] Windows Storage settings (system temp, Recycle Bin, Windows.old)
 [5] Delivery Optimization cache (admin)
 [6] DISM component store cleanup (admin, no ResetBase)
 [7] NVIDIA/AMD shader caches older than 7 days (preview)
 [8] Windows Disk Cleanup (guided thumbnail/system temp)
 [9] Empty current-user Recycle Bin (permanent, separate authorization)
 [N] NuGet HTTP download cache only
 [0] Back"
            switch (Read-UiChoice 'Disk') {
                '1' { Invoke-CacheCleanup -ScanOnly }
                '2' { Invoke-CacheCleanup 'User temp*' }
                '3' { Invoke-CacheCleanup 'DirectX shader cache' }
                '4' { Write-Host 'Review categories carefully; do not select Downloads unless explicitly authorized.'; Start-Process 'ms-settings:storagesense' }
                '5' { Invoke-Repair 'Delivery Optimization cache' 'Remove unpinned Delivery Optimization cached files?' { if (-not (Get-Command Delete-DeliveryOptimizationCache -ErrorAction SilentlyContinue)) { throw 'Cmdlet unavailable.' }; Delete-DeliveryOptimizationCache -Force -ErrorAction Stop } -Admin }
                '6' { Invoke-Repair 'Component store' 'Run supported DISM StartComponentCleanup? Avoid during updates; may take time.' { Invoke-NativeCommand 'dism.exe' @('/Online','/Cleanup-Image','/StartComponentCleanup') } -Admin }
                '7' { Invoke-CacheCleanup 'GPU' }
                '9' { Clear-UserRecycleBin }
                'n' { Clear-NuGetHttpCache }
                '8' { Show-Guide 'Windows Disk Cleanup' @('Choose the system drive, then select Thumbnails or Temporary files as intended.','Review every checkbox. Do not select Downloads, Recycle Bin or previous Windows installations without authorization.') 'cleanmgr.exe' }
                '0' { return }
                default { Write-Host (Get-UiText 'Invalid option.') }
            }
        }
    }

    function Show-RepairMenu {
        while ($true) {
            Show-MenuText "
 [1] Flush DNS resolver cache
 [2] Reset print spooler queue (admin, all pending jobs lost)
 [3] Reset Microsoft Store cache
 [4] DISM RestoreHealth (admin)
 [5] SFC scan and repair (admin)
 [6] Windows Update troubleshooter (guided)
 [7] Restart Explorer (guided)
 [8] DISM component store analysis (admin, read-only)
 [0] Back"
            switch (Read-UiChoice 'Repair') {
                '1' { Invoke-Repair 'DNS flush' 'Flush the Windows DNS resolver cache?' { Clear-DnsClientCache -ErrorAction Stop } }
                '2' { Invoke-Repair 'Print queue reset' 'Cancel ALL pending print jobs for all users and restart Spooler?' { Reset-PrintQueue } -Admin }
                '3' { Invoke-Repair 'Store cache' 'Reset Microsoft Store cache? Store may open afterward.' { $p = Start-Process 'wsreset.exe' -Wait -PassThru; if ($p.ExitCode -ne 0) { throw "wsreset exited $($p.ExitCode)" } } }
                '4' { Invoke-Repair 'DISM repair' 'Run DISM RestoreHealth? This may download repair content through Windows Update.' { Invoke-NativeCommand 'dism.exe' @('/Online','/Cleanup-Image','/RestoreHealth') } -Admin }
                '5' { Invoke-Repair 'SFC' 'Scan and repair Windows system files?' { Invoke-NativeCommand 'sfc.exe' @('/scannow') } -Admin }
                '6' { Show-Guide 'Windows Update troubleshooting' @('Make sure no update is actively installing and restart if Windows requests it.','Open Settings > Troubleshoot > Other troubleshooters > Windows Update (or Get Help on newer builds).','This tool does not delete the SoftwareDistribution folder or update history.') 'ms-settings:troubleshoot' }
                '7' { Show-Guide 'Restart Explorer' @('Finish any file copies and save work.','Open Task Manager (Ctrl+Shift+Esc), select Windows Explorer, then Restart.','This interrupts Explorer windows and the taskbar temporarily.') }
                '8' { Invoke-Repair 'Component store analysis' 'Analyze component store size and cleanup recommendation (no changes)?' { Invoke-NativeCommand 'dism.exe' @('/Online','/Cleanup-Image','/AnalyzeComponentStore') } -Admin }
                '0' { return }
                default { Write-Host (Get-UiText 'Invalid option.') }
            }
        }
    }

    while ($true) {
        Write-Host ''
        Write-Host '======================================================' -ForegroundColor Cyan
        Write-Host "              CELLNET HISTORY CLEANER v$scriptVersion" -ForegroundColor Cyan
        Write-Host '======================================================' -ForegroundColor Cyan
        Write-Host " OS:     $winName | Build $build"
        Write-Host " Office: $officeLabel"
        Write-Host " User:   $env:USERDOMAIN\$env:USERNAME | Admin: $isAdmin"
        try {
            $drive = Get-PSDrive -Name ($env:SystemDrive.TrimEnd(':')) -ErrorAction Stop
            Write-Host (' Disk:   {0:N1} GiB free' -f ($drive.Free / 1GB))
        } catch { }
        Show-MenuText "
 [1] Privacy and history
 [2] Browser cleanup
 [3] Disk space cleanup
 [4] Repair and maintenance
 [5] Scan recoverable cache/temp space
 [6] Standard cache/temp cleanup (preview first)
 [7] Application cleanup and repair
 [8] Network repair
 [9] System overview (read-only diagnostics)
 [R] Session report / export
 [L] Language / Nyelv
 [0] Exit"
        try {
            switch (Read-UiChoice 'Select an option') {
                '1' { Show-PrivacyMenu }
                '2' { Show-BrowserMenu }
                '3' { Show-DiskMenu }
                '4' { Show-RepairMenu }
                '5' { Invoke-CacheCleanup -ScanOnly }
                '6' { Invoke-CacheCleanup 'Standard' }
                '7' { Show-ApplicationMenu }
                '8' { Show-NetworkMenu }
                '9' { Show-SystemOverview }
                'r' { Show-ReportMenu }
                'l' { $languageChoice = Read-Host 'English [E] / Magyar [H]'; if ($languageChoice -eq 'h') { $uiLanguage = 'hu' } elseif ($languageChoice -eq 'e') { $uiLanguage = 'en' } }
                '0' { return }
                default { Write-Host (Get-UiText 'Invalid option.') }
            }
        } catch { Write-Warning $_.Exception.Message }
    }
}
