# CELLNET History Cleaner v1.1.0
# Windows PowerShell 5.1 / PowerShell 7 on Windows 10 and 11.
# Targeted current-user history, cache and maintenance utility.
# Review before executing. No automatic elevation, telemetry, or downloads.
& {
    $ErrorActionPreference = 'Stop'
    if ($env:OS -ne 'Windows_NT') { Write-Warning 'Windows only.'; return }
    $scriptVersion = '1.1.0'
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
        $targets = @(Get-CacheTargets | Where-Object { if ($Category -eq 'Browsers') { $_.Label -in @('Chrome cache','Edge cache','Firefox cache') } else { $_.Label -like $Category } })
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
                    if ($item.PSIsContainer -or $item.LastWriteTimeUtc -ge $entry.Before) { $skipped++; continue }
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

    function Show-PrivacyMenu {
        while ($true) {
            Write-Host "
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
            switch (Read-Host 'Privacy') {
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
                default { Write-Host 'Invalid option.' }
            }
        }
    }

    function Show-BrowserMenu {
        while ($true) {
            Write-Host "
 [1] Chrome cache
 [2] Edge cache
 [3] Firefox cache
 [4] All supported browser caches
 [5] Browsing/download history (guided native UI)
 [0] Back"
            switch (Read-Host 'Browser') {
                '1' { Invoke-CacheCleanup 'Chrome cache' }
                '2' { Invoke-CacheCleanup 'Edge cache' }
                '3' { Invoke-CacheCleanup 'Firefox cache' }
                '4' { Invoke-CacheCleanup 'Browsers' }
                '5' { Open-BrowserHistoryGuide }
                '0' { return }
                default { Write-Host 'Invalid option.' }
            }
        }
    }

    function Show-DiskMenu {
        while ($true) {
            Write-Host "
 [1] Scan supported cache/temp categories
 [2] User temp files older than 7 days
 [3] DirectX shader cache
 [4] Windows Storage settings (system temp, Recycle Bin, Windows.old)
 [5] Delivery Optimization cache (admin)
 [6] DISM component store cleanup (admin, no ResetBase)
 [0] Back"
            switch (Read-Host 'Disk') {
                '1' { Invoke-CacheCleanup -ScanOnly }
                '2' { Invoke-CacheCleanup 'User temp*' }
                '3' { Invoke-CacheCleanup 'DirectX shader cache' }
                '4' { Write-Host 'Review categories carefully; do not select Downloads unless explicitly authorized.'; Start-Process 'ms-settings:storagesense' }
                '5' { Invoke-Repair 'Delivery Optimization cache' 'Remove unpinned Delivery Optimization cached files?' { if (-not (Get-Command Delete-DeliveryOptimizationCache -ErrorAction SilentlyContinue)) { throw 'Cmdlet unavailable.' }; Delete-DeliveryOptimizationCache -Force -ErrorAction Stop } -Admin }
                '6' { Invoke-Repair 'Component store' 'Run supported DISM StartComponentCleanup? Avoid during updates; may take time.' { Invoke-NativeCommand 'dism.exe' @('/Online','/Cleanup-Image','/StartComponentCleanup') } -Admin }
                '0' { return }
                default { Write-Host 'Invalid option.' }
            }
        }
    }

    function Show-RepairMenu {
        while ($true) {
            Write-Host "
 [1] Flush DNS resolver cache
 [2] Reset print spooler queue (admin, all pending jobs lost)
 [3] Reset Microsoft Store cache
 [4] DISM RestoreHealth (admin)
 [5] SFC scan and repair (admin)
 [0] Back"
            switch (Read-Host 'Repair') {
                '1' { Invoke-Repair 'DNS flush' 'Flush the Windows DNS resolver cache?' { Clear-DnsClientCache -ErrorAction Stop } }
                '2' { Invoke-Repair 'Print queue reset' 'Cancel ALL pending print jobs for all users and restart Spooler?' { Reset-PrintQueue } -Admin }
                '3' { Invoke-Repair 'Store cache' 'Reset Microsoft Store cache? Store may open afterward.' { $p = Start-Process 'wsreset.exe' -Wait -PassThru; if ($p.ExitCode -ne 0) { throw "wsreset exited $($p.ExitCode)" } } }
                '4' { Invoke-Repair 'DISM repair' 'Run DISM RestoreHealth? This may download repair content through Windows Update.' { Invoke-NativeCommand 'dism.exe' @('/Online','/Cleanup-Image','/RestoreHealth') } -Admin }
                '5' { Invoke-Repair 'SFC' 'Scan and repair Windows system files?' { Invoke-NativeCommand 'sfc.exe' @('/scannow') } -Admin }
                '0' { return }
                default { Write-Host 'Invalid option.' }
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
        Write-Host "
 [1] Privacy and history
 [2] Browser cleanup
 [3] Disk space cleanup
 [4] Repair and maintenance
 [5] Scan recoverable cache/temp space
 [6] Standard cache/temp cleanup (preview first)
 [R] Session report
 [0] Exit"
        try {
            switch (Read-Host 'Select an option') {
                '1' { Show-PrivacyMenu }
                '2' { Show-BrowserMenu }
                '3' { Show-DiskMenu }
                '4' { Show-RepairMenu }
                '5' { Invoke-CacheCleanup -ScanOnly }
                '6' { Invoke-CacheCleanup }
                'r' { if ($report.Count) { $report | ForEach-Object { Write-Host $_ } } else { Write-Host 'No recorded actions yet.' } }
                '0' { return }
                default { Write-Host 'Invalid option.' }
            }
        } catch { Write-Warning $_.Exception.Message }
    }
}
