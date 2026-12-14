# CELLNET History Cleaner v1.0
# Windows PowerShell 5.1 / PowerShell 7 on Windows 10 and 11.
# Clears current user's visible recent-file lists, not actual documents.
# Review the source before executing. No elevation, telemetry, or downloads.
& {
    $ErrorActionPreference = 'Stop'
    if ($env:OS -ne 'Windows_NT') { Write-Warning 'Windows only.'; return }
    $scriptVersion = '1.0'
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
            $files = @(Get-ChildItem -LiteralPath $Directory -File -Force -ErrorAction Stop | Where-Object { $Extensions -contains $_.Extension })
            foreach ($file in $files) {
                try { Remove-Item -LiteralPath $file.FullName -Force -ErrorAction Stop }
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

    while ($true) {
        Write-Host ''
        Write-Host '======================================================' -ForegroundColor Cyan
        Write-Host "              CELLNET HISTORY CLEANER v$scriptVersion" -ForegroundColor Cyan
        Write-Host '======================================================' -ForegroundColor Cyan
        Write-Host " OS:     $winName | Build $build"
        Write-Host " Office: $officeLabel"
        Write-Host " User:   $env:USERDOMAIN\$env:USERNAME"
        Write-Host ''
        Write-Host ' [1] Office recent files, folders and local pins'
        Write-Host ' [2] Windows recent files and Explorer suggestions'
        Write-Host ' [3] Reset Jump Lists and Quick Access pins'
        Write-Host ' [4] Windows activity history / Timeline (Settings)'
        Write-Host ' [5] Full cleanup (1-3 + guided Settings steps)' -ForegroundColor Green
        Write-Host ' [6] File Explorer privacy settings'
        Write-Host ' [0] Exit'
        Write-Host ''
        $choice = Read-Host 'Select an option'
        switch ($choice) {
            '1' { if (Confirm-Action 'Remove Office recent lists, including locally pinned documents?') { Show-Result (Clear-OfficeHistory) } }
            '2' { if (Confirm-Action 'Clear current user Windows recent-document lists and Explorer suggestions?') { Show-Result (Clear-WindowsRecent) } }
            '3' { if (Confirm-Action 'Reset Jump Lists? Pinned files and Quick Access folders may be removed.') { Show-Result (Reset-JumpLists) } }
            '4' { Open-ActivitySettings }
            '5' {
                if (Confirm-Action 'Full cleanup removes Office and Windows recent lists AND user-pinned documents/folders. Actual documents are not targeted. Continue?') {
                    if (Test-OfficeClosed) {
                        $a = Clear-OfficeHistory
                        $b = Clear-WindowsRecent
                        $c = Reset-JumpLists
                        Show-Result ($a -and $b -and $c)
                        Open-ExplorerOptions
                        [void](Read-Host 'After clearing Explorer privacy history, press Enter to open Activity History')
                        Open-ActivitySettings
                        Write-Host 'Full cleanup requires completing the Settings steps above.' -ForegroundColor Yellow
                    }
                }
            }
            '6' { Open-ExplorerOptions }
            '0' { return }
            default { Write-Host 'Invalid option.' -ForegroundColor Yellow }
        }
        if ($choice -ne '0') { [void](Read-Host 'Press Enter to return to the menu') }
    }
}
