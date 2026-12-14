# CELLNET Service Toolkit v2.0.0-rc.1
# Windows PowerShell 5.1 / PowerShell 7 on Windows 10 and 11.
# Targeted current-user history, cache and maintenance utility.
# Review before executing. No automatic elevation, telemetry, or downloads.
[CmdletBinding()]
param(
    [ValidateSet('Menu','Scan','Inventory','Overview','Health')]
    [string]$Mode = 'Menu',
    [ValidateSet('Auto','en','hu')]
    [string]$Language = 'hu'
)
& {
    $ErrorActionPreference = 'Stop'
    if ($env:OS -ne 'Windows_NT') { Write-Warning 'Windows only.'; return }
    $scriptVersion = '2.0.0-rc.1'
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
{"Privacy and history":"Adatv\u00e9delem \u00e9s el\u0151zm\u00e9nyek","Browser cleanup":"B\u00f6ng\u00e9sz\u0151k tiszt\u00edt\u00e1sa","Disk space cleanup":"Lemezter\u00fclet felszabad\u00edt\u00e1sa","Repair and maintenance":"Jav\u00edt\u00e1s \u00e9s karbantart\u00e1s","Scan recoverable cache/temp space":"Felszabad\u00edthat\u00f3 gyors\u00edt\u00f3t\u00e1r \u00e9s ideiglenes f\u00e1jlok felm\u00e9r\u00e9se","Standard cache/temp cleanup (preview first)":"\u00c1ltal\u00e1nos gyors\u00edt\u00f3t\u00e1r-tiszt\u00edt\u00e1s (el\u0151zetes felm\u00e9r\u00e9ssel)","Application cleanup and repair":"Alkalmaz\u00e1sok tiszt\u00edt\u00e1sa \u00e9s jav\u00edt\u00e1sa","Network repair":"H\u00e1l\u00f3zati jav\u00edt\u00e1s","System overview (read-only diagnostics)":"Rendszer\u00e1ttekint\u00e9s (csak olvas\u00e1s)","Session report / export":"Munkamenet-jelent\u00e9s / export\u00e1l\u00e1s","Exit":"Kil\u00e9p\u00e9s","Back":"Vissza","LibreOffice recent documents (guided)":"LibreOffice legut\u00f3bbi dokumentumok (\u00fatmutat\u00f3)","VLC recent media (guided)":"VLC legut\u00f3bbi m\u00e9diaf\u00e1jlok (\u00fatmutat\u00f3)","Acrobat/Reader recent PDFs (guided)":"Acrobat/Reader legut\u00f3bbi PDF-ek (\u00fatmutat\u00f3)","WinRAR recent archives (guided)":"WinRAR legut\u00f3bbi arch\u00edvumok (\u00fatmutat\u00f3)","Notepad previous session (guided; save first)":"Jegyzett\u00f6mb el\u0151z\u0151 munkamenete (\u00fatmutat\u00f3; el\u0151bb ment\u00e9s)","Microsoft Teams reset (guided; local app data may be lost)":"Microsoft Teams alaphelyzetbe \u00e1ll\u00edt\u00e1sa (\u00fatmutat\u00f3; helyi adatok elveszhetnek)","OneDrive sync reset (guided)":"OneDrive szinkroniz\u00e1l\u00e1s alaphelyzetbe \u00e1ll\u00edt\u00e1sa (\u00fatmutat\u00f3)","Microsoft Office Quick Repair (guided)":"Microsoft Office gyorsjav\u00edt\u00e1s (\u00fatmutat\u00f3)","Installed application detection":"Telep\u00edtett alkalmaz\u00e1sok felismer\u00e9se","7-Zip folder/copy history (automatic)":"7-Zip mappa- \u00e9s m\u00e1sol\u00e1si el\u0151zm\u00e9nyek (automatikus)","View session report":"Munkamenet-jelent\u00e9s megtekint\u00e9se","Export local text report":"Helyi sz\u00f6veges jelent\u00e9s export\u00e1l\u00e1sa","Flush DNS resolver cache":"DNS-gyors\u00edt\u00f3t\u00e1r \u00fcr\u00edt\u00e9se","Winsock reset (admin, restart required)":"Winsock alaphelyzetbe \u00e1ll\u00edt\u00e1sa (rendszergazda, \u00fajraind\u00edt\u00e1s sz\u00fcks\u00e9ges)","Network troubleshooter (guided)":"H\u00e1l\u00f3zati hibaelh\u00e1r\u00edt\u00e1s (\u00fatmutat\u00f3)","Office history (includes local pins)":"Office-el\u0151zm\u00e9nyek (helyi r\u00f6gz\u00edt\u00e9sekkel egy\u00fctt)","Windows recent documents and Explorer suggestions":"Windows legut\u00f3bbi dokumentumok \u00e9s f\u00e1jlkezel\u0151-javaslatok","Jump Lists / Quick Access reset (includes pins)":"Ugr\u00f3list\u00e1k \u00e9s gyorsel\u00e9r\u00e9s t\u00f6rl\u00e9se (r\u00f6gz\u00edt\u00e9sekkel egy\u00fctt)","Run dialog history":"Futtat\u00e1s p\u00e1rbesz\u00e9dpanel el\u0151zm\u00e9nyei","Paint recent images (classic registry list)":"Paint legut\u00f3bbi k\u00e9pek (klasszikus be\u00e1ll\u00edt\u00e1sjegyz\u00e9klista)","Remote Desktop recent addresses (not credentials)":"T\u00e1voli asztal legut\u00f3bbi c\u00edmei (nem hiteles\u00edt\u0151 adatok)","Activity History settings":"Tev\u00e9kenys\u00e9gel\u0151zm\u00e9nyek be\u00e1ll\u00edt\u00e1sai","Explorer privacy settings":"F\u00e1jlkezel\u0151 adatv\u00e9delmi be\u00e1ll\u00edt\u00e1sai","Clipboard history (Settings)":"V\u00e1g\u00f3lapel\u0151zm\u00e9nyek (G\u00e9ph\u00e1z)","Windows Search history (Settings)":"Windows keres\u00e9si el\u0151zm\u00e9nyek (G\u00e9ph\u00e1z)","Original full Office/Windows history cleanup":"Teljes Office- \u00e9s Windows-el\u0151zm\u00e9nytiszt\u00edt\u00e1s","Chrome cache":"Chrome gyors\u00edt\u00f3t\u00e1r","Edge cache":"Edge gyors\u00edt\u00f3t\u00e1r","Firefox cache":"Firefox gyors\u00edt\u00f3t\u00e1r","All supported browser caches":"Minden t\u00e1mogatott b\u00f6ng\u00e9sz\u0151 gyors\u00edt\u00f3t\u00e1ra","Browsing/download history (guided native UI)":"B\u00f6ng\u00e9sz\u00e9si \u00e9s let\u00f6lt\u00e9si el\u0151zm\u00e9nyek (\u00fatmutat\u00f3)","Scan supported cache/temp categories":"T\u00e1mogatott gyors\u00edt\u00f3t\u00e1rak \u00e9s ideiglenes f\u00e1jlok felm\u00e9r\u00e9se","User temp files older than 7 days":"7 napn\u00e1l r\u00e9gebbi felhaszn\u00e1l\u00f3i ideiglenes f\u00e1jlok","DirectX shader cache":"DirectX shader-gyors\u00edt\u00f3t\u00e1r","Windows Storage settings (system temp, Recycle Bin, Windows.old)":"Windows t\u00e1rhelybe\u00e1ll\u00edt\u00e1sok (rendszerf\u00e1jlok, Lomt\u00e1r, Windows.old)","Delivery Optimization cache (admin)":"K\u00e9zbes\u00edt\u00e9soptimaliz\u00e1l\u00e1s gyors\u00edt\u00f3t\u00e1ra (rendszergazda)","DISM component store cleanup (admin, no ResetBase)":"DISM \u00f6sszetev\u0151t\u00e1r-tiszt\u00edt\u00e1s (rendszergazda, ResetBase n\u00e9lk\u00fcl)","NVIDIA/AMD shader caches older than 7 days (preview)":"7 napn\u00e1l r\u00e9gebbi NVIDIA/AMD shader-gyors\u00edt\u00f3t\u00e1rak (el\u0151n\u00e9zet)","Windows Disk Cleanup (guided thumbnail/system temp)":"Windows Lemezkarbantart\u00f3 (b\u00e9lyegk\u00e9pek, ideiglenes f\u00e1jlok)","Empty current-user Recycle Bin (permanent, separate authorization)":"Aktu\u00e1lis felhaszn\u00e1l\u00f3 Lomt\u00e1r\u00e1nak v\u00e9gleges \u00fcr\u00edt\u00e9se (k\u00fcl\u00f6n j\u00f3v\u00e1hagy\u00e1s)","NuGet HTTP download cache only":"Csak a NuGet HTTP let\u00f6lt\u00e9si gyors\u00edt\u00f3t\u00e1ra","Reset print spooler queue (admin, all pending jobs lost)":"Nyomtat\u00e1si sor \u00fcr\u00edt\u00e9se (rendszergazda, minden f\u00fcgg\u0151 feladat elveszik)","Reset Microsoft Store cache":"Microsoft Store gyors\u00edt\u00f3t\u00e1r alaphelyzetbe \u00e1ll\u00edt\u00e1sa","DISM RestoreHealth (admin)":"DISM RestoreHealth (rendszergazda)","SFC scan and repair (admin)":"SFC ellen\u0151rz\u00e9s \u00e9s jav\u00edt\u00e1s (rendszergazda)","Windows Update troubleshooter (guided)":"Windows Update hibaelh\u00e1r\u00edt\u00e1s (\u00fatmutat\u00f3)","Restart Explorer (guided)":"F\u00e1jlkezel\u0151 \u00fajraind\u00edt\u00e1sa (\u00fatmutat\u00f3)","DISM component store analysis (admin, read-only)":"DISM \u00f6sszetev\u0151t\u00e1r-elemz\u00e9s (rendszergazda, csak olvas\u00e1s)","Select an option":"V\u00e1lasszon egy lehet\u0151s\u00e9get","Privacy":"Adatv\u00e9delem","Applications":"Alkalmaz\u00e1sok","Browser":"B\u00f6ng\u00e9sz\u0151k","Disk":"Lemezter\u00fclet","Repair":"Jav\u00edt\u00e1s","Network":"H\u00e1l\u00f3zat","Report":"Jelent\u00e9s","Proceed? [y/N]":"Folytatja? [i/N]","Invalid option.":"\u00c9rv\u00e9nytelen v\u00e1laszt\u00e1s.","Press Enter to return":"A visszal\u00e9p\u00e9shez nyomja meg az Entert","Type EMPTY to explicitly authorize permanent deletion":"A v\u00e9gleges t\u00f6rl\u00e9s j\u00f3v\u00e1hagy\u00e1s\u00e1hoz \u00edrja be: EMPTY","This permanently removes the current user Recycle Bin contents on all drives. Files cannot be restored from the bin afterward.":"Az aktu\u00e1lis felhaszn\u00e1l\u00f3 Lomt\u00e1r\u00e1nak tartalma minden meghajt\u00f3n v\u00e9gleg t\u00f6rl\u0151dik. A f\u00e1jlok ezut\u00e1n a Lomt\u00e1rb\u00f3l nem \u00e1ll\u00edthat\u00f3k vissza.","Inspect the Recycle Bin yourself before continuing.":"A folytat\u00e1s el\u0151tt ellen\u0151rizze a Lomt\u00e1r tartalm\u00e1t.","Clear only 7-Zip folder and copy destination history? Favorites and archive files are not targeted.":"Csak a 7-Zip mappa- \u00e9s m\u00e1sol\u00e1si el\u0151zm\u00e9nyeit t\u00f6rli? A kedvencek \u00e9s az arch\u00edvumf\u00e1jlok megmaradnak.","Remove local Office recent lists and pins?":"T\u00f6rli az Office helyi el\u0151zm\u00e9nyeit \u00e9s r\u00f6gz\u00edtett elemeit?","Clear Windows recent documents and suggestions?":"T\u00f6rli a Windows legut\u00f3bbi dokumentumlist\u00e1it \u00e9s javaslatait?","Reset Jump Lists and Quick Access, including pins?":"T\u00f6rli az ugr\u00f3list\u00e1kat \u00e9s a gyorsel\u00e9r\u00e9st, a r\u00f6gz\u00edtett elemekkel egy\u00fctt?","Clear Win+R recent command suggestions?":"T\u00f6rli a Win+R parancsel\u0151zm\u00e9nyeket?","Clear classic Paint recent file list?":"T\u00f6rli a klasszikus Paint legut\u00f3bbi f\u00e1jllist\u00e1j\u00e1t?","Clear classic Remote Desktop recent address list?":"T\u00f6rli a klasszikus T\u00e1voli asztal legut\u00f3bbi c\u00edmeit?","Clear Office and Windows recent lists AND pins?":"T\u00f6rli az Office \u00e9s Windows el\u0151zm\u00e9nyeit \u00c9S r\u00f6gz\u00edtett elemeit?","Remove the listed eligible cache/temp files? Save work and close applications first; old temp files can still be in use.":"T\u00f6rli a felsorolt gyors\u00edt\u00f3t\u00e1r- \u00e9s ideiglenes f\u00e1jlokat? El\u0151bb mentse munk\u00e1j\u00e1t \u00e9s z\u00e1rja be az alkalmaz\u00e1sokat; r\u00e9gi ideiglenes f\u00e1jlok is haszn\u00e1latban lehetnek.","Cancel ALL pending print jobs for all users and restart Spooler?":"T\u00f6rli MINDEN felhaszn\u00e1l\u00f3 \u00f6sszes f\u00fcgg\u0151 nyomtat\u00e1si feladat\u00e1t, \u00e9s \u00fajraind\u00edtja a nyomtat\u00e1sisor-kezel\u0151t?","Flush the Windows DNS resolver cache?":"\u00dcr\u00edti a Windows DNS-gyors\u00edt\u00f3t\u00e1r\u00e1t?","Reset Microsoft Store cache? Store may open afterward.":"Alaphelyzetbe \u00e1ll\u00edtja a Microsoft Store gyors\u00edt\u00f3t\u00e1r\u00e1t? Az \u00c1ruh\u00e1z megny\u00edlhat.","Run DISM RestoreHealth? This may download repair content through Windows Update.":"Futtatja a DISM RestoreHealth jav\u00edt\u00e1st? A Windows Update jav\u00edt\u00e1si f\u00e1jlokat t\u00f6lthet le.","Scan and repair Windows system files?":"Ellen\u0151rzi \u00e9s jav\u00edtja a Windows rendszerf\u00e1jljait?","Analyze component store size and cleanup recommendation (no changes)?":"Elemzi az \u00f6sszetev\u0151t\u00e1r m\u00e9ret\u00e9t \u00e9s a tiszt\u00edt\u00e1si javaslatot (m\u00f3dos\u00edt\u00e1s n\u00e9lk\u00fcl)?","Remove unpinned Delivery Optimization cached files?":"T\u00f6rli a k\u00e9zbes\u00edt\u00e9soptimaliz\u00e1l\u00e1s nem r\u00f6gz\u00edtett gyors\u00edt\u00f3t\u00e1rf\u00e1jljait?","Run supported DISM StartComponentCleanup? Avoid during updates; may take time.":"Futtatja a DISM StartComponentCleanup m\u0171veletet? Friss\u00edt\u00e9s k\u00f6zben ne ind\u00edtsa el; hosszabb ideig tarthat.","Reset Winsock catalog? VPN/security network providers may require repair. Do not do this over a remote session. Restart manually afterward.":"Alaphelyzetbe \u00e1ll\u00edtja a Winsock katal\u00f3gust? VPN- \u00e9s biztons\u00e1gi h\u00e1l\u00f3zati \u00f6sszetev\u0151k jav\u00edt\u00e1sra szorulhatnak. T\u00e1voli munkamenetben ne futtassa. Ut\u00e1na k\u00e9zzel ind\u00edtsa \u00fajra a g\u00e9pet.","Clear only the NuGet HTTP download cache? Later restores may need network access. Installed packages and global-packages are not targeted.":"Csak a NuGet HTTP let\u00f6lt\u00e9si gyors\u00edt\u00f3t\u00e1r\u00e1t t\u00f6rli? A k\u00e9s\u0151bbi csomag-vissza\u00e1ll\u00edt\u00e1shoz internetkapcsolat kellhet. A telep\u00edtett \u00e9s glob\u00e1lis csomagok megmaradnak.","Save a local text report containing action names, times and aggregate results? No personal file paths or usernames are included.":"Menti a helyi sz\u00f6veges jelent\u00e9st a m\u0171veletek nev\u00e9vel, idej\u00e9vel \u00e9s \u00f6sszes\u00edtett eredm\u00e9nyeivel? Nem tartalmaz szem\u00e9lyes f\u00e1jl\u00fatvonalakat vagy felhaszn\u00e1l\u00f3neveket.","7-Zip folder/copy history cleanup incomplete.":"A 7-Zip mappa- \u00e9s m\u00e1sol\u00e1si el\u0151zm\u00e9nyeinek t\u00f6rl\u00e9se nem fejez\u0151d\u00f6tt be.","Unsafe recent-list path skipped.":"A nem biztons\u00e1gos el\u0151zm\u00e9nylista-\u00fatvonal kimaradt.","Office: removing local recent-file and recent-folder lists (including local pins).":"Office: a helyi f\u00e1jl- \u00e9s mappael\u0151zm\u00e9nyek t\u00f6rl\u00e9se (a r\u00f6gz\u00edtett elemekkel egy\u00fctt).","  Cloud recent files/favorites may return when Office synchronizes.":"  A felh\u0151ben t\u00e1rolt el\u0151zm\u00e9nyek \u00e9s kedvencek szinkroniz\u00e1l\u00e1skor visszat\u00e9rhetnek.","Windows: clearing recent-document usage lists and Explorer address/search suggestions.":"Windows: a legut\u00f3bbi dokumentumok, c\u00edm- \u00e9s keres\u00e9si javaslatok t\u00f6rl\u00e9se.","  Windows Shell recent documents cleared.":"  A Windows dokumentumel\u0151zm\u00e9nyei t\u00f6r\u00f6lve.","Windows: resetting cached Jump Lists, including user-pinned files/folders and Quick Access pins.":"Windows: az ugr\u00f3list\u00e1k \u00e9s a gyorsel\u00e9r\u00e9s t\u00f6rl\u00e9se, a r\u00f6gz\u00edtett f\u00e1jlokkal \u00e9s mapp\u00e1kkal egy\u00fctt.","  Pinned applications on the taskbar are not targeted.":"  A t\u00e1lc\u00e1ra r\u00f6gz\u00edtett alkalmaz\u00e1sok megmaradnak.","Windows activity history: finish through the supported Settings page.":"Windows tev\u00e9kenys\u00e9gel\u0151zm\u00e9nyek: fejezze be a t\u00f6rl\u00e9st a G\u00e9ph\u00e1zban.","  Select Clear / Clear history (Torles in Hungarian) if available.":"  Ha el\u00e9rhet\u0151, v\u00e1lassza az el\u0151zm\u00e9nyek t\u00f6rl\u00e9s\u00e9t.","  Optionally turn off Store my activity history on this device.":"  Ig\u00e9ny szerint kapcsolja ki a tev\u00e9kenys\u00e9gel\u0151zm\u00e9nyek t\u00e1rol\u00e1s\u00e1t ezen az eszk\u00f6z\u00f6n.","  Windows 11 has no Windows 10-style Timeline; settings vary by build.":"  A Windows 11 nem tartalmazza a Windows 10 id\u0151vonal\u00e1t; a be\u00e1ll\u00edt\u00e1sok verzi\u00f3f\u00fcgg\u0151k.","Could not open Settings. Use Settings > Privacy (and security) > Activity history, if available.":"A G\u00e9ph\u00e1z nem nyithat\u00f3 meg. Keresse az Adatv\u00e9delem (\u00e9s biztons\u00e1g) > Tev\u00e9kenys\u00e9gel\u0151zm\u00e9nyek men\u00fcpontot, ha el\u00e9rhet\u0151.","In File Explorer Options > General > Privacy, click Clear.":"A F\u00e1jlkezel\u0151 be\u00e1ll\u00edt\u00e1sai > \u00c1ltal\u00e1nos > Adatv\u00e9delem r\u00e9szn\u00e9l kattintson a T\u00f6rl\u00e9s gombra.","You can also turn off recent files and frequently used folders there.":"Itt a legut\u00f3bbi f\u00e1jlok \u00e9s gyakran haszn\u00e1lt mapp\u00e1k megjelen\u00edt\u00e9s\u00e9t is kikapcsolhatja.","Open File Explorer Options manually.":"Nyissa meg k\u00e9zzel a F\u00e1jlkezel\u0151 be\u00e1ll\u00edt\u00e1sait.","Selected automatic cleanup completed.":"A kiv\u00e1lasztott automatikus tiszt\u00edt\u00e1s befejez\u0151d\u00f6tt.","Cleanup was incomplete. Review warnings, close affected apps, sign out/in and retry if needed.":"A tiszt\u00edt\u00e1s nem teljes. Ellen\u0151rizze a figyelmeztet\u00e9seket, z\u00e1rja be az alkalmaz\u00e1sokat, sz\u00fcks\u00e9g eset\u00e9n jelentkezzen ki \u00e9s vissza, majd pr\u00f3b\u00e1lja \u00fajra.","Sign out and back in if Explorer still shows cached items.":"Ha a F\u00e1jlkezel\u0151 m\u00e9g mutat kor\u00e1bbi elemeket, jelentkezzen ki \u00e9s vissza.","Elevated session: use only for authorized system repair. Run user cache cleanup non-elevated.":"Rendszergazdai munkamenet: csak j\u00f3v\u00e1hagyott rendszerjav\u00edt\u00e1shoz. A felhaszn\u00e1l\u00f3i gyors\u00edt\u00f3t\u00e1rat norm\u00e1l jogosults\u00e1ggal tiszt\u00edtsa.","An inaccessible cache directory was skipped.":"Egy nem hozz\u00e1f\u00e9rhet\u0151 gyors\u00edt\u00f3t\u00e1rmappa kimaradt.","Run user cache/temp cleanup in a non-elevated PowerShell session. Elevated sessions are reserved for system repairs.":"A felhaszn\u00e1l\u00f3i gyors\u00edt\u00f3t\u00e1rat \u00e9s ideiglenes f\u00e1jlokat norm\u00e1l PowerShell-munkamenetben tiszt\u00edtsa. A rendszergazdai m\u00f3d rendszerjav\u00edt\u00e1sra szolg\u00e1l.","No eligible files found (or paths/apps skipped).":"Nem tal\u00e1lhat\u00f3 megfelel\u0151 f\u00e1jl (vagy egyes \u00fatvonalak, alkalmaz\u00e1sok kimaradtak).","Estimated logical file sizes; locked files may not be removable.":"Becs\u00fclt logikai f\u00e1jlm\u00e9retek; a z\u00e1rolt f\u00e1jlok t\u00f6rl\u00e9se sikertelen lehet.","RDP recent list cleanup incomplete.":"A T\u00e1voli asztal el\u0151zm\u00e9nyeinek t\u00f6rl\u00e9se nem teljes.","Open Chrome, Edge or Firefox in the intended profile and press Ctrl+Shift+Delete.":"Nyissa meg a Chrome, Edge vagy Firefox megfelel\u0151 profilj\u00e1t, majd nyomja meg a Ctrl+Shift+Delete billenty\u0171ket.","Choose the desired time range and ONLY browsing/download history (and cache if desired).":"V\u00e1lassza ki az id\u0151tartamot, \u00e9s CSAK a b\u00f6ng\u00e9sz\u00e9si \u00e9s let\u00f6lt\u00e9si el\u0151zm\u00e9nyeket (ig\u00e9ny szerint a gyors\u00edt\u00f3t\u00e1rat).","Leave cookies/site data, passwords, autofill, permissions and other items unchecked.":"A s\u00fctik, webhelyadatok, jelszavak, automatikus kit\u00f6lt\u00e9s, enged\u00e9lyek \u00e9s egy\u00e9b elemek maradjanak kijel\u00f6letlen\u00fcl.","Review sync settings first: deleting synced history can affect other devices.":"El\u0151bb ellen\u0151rizze a szinkroniz\u00e1l\u00e1st: a szinkroniz\u00e1lt el\u0151zm\u00e9nyek t\u00f6rl\u00e9se m\u00e1s eszk\u00f6z\u00f6kre is hat\u00e1ssal lehet.","Repeat for each profile. This tool does not modify browser history databases.":"Ism\u00e9telje meg minden \u00e9rintett profiln\u00e1l. Az eszk\u00f6z nem m\u00f3dos\u00edtja a b\u00f6ng\u00e9sz\u0151 el\u0151zm\u00e9ny-adatb\u00e1zisait.","Use 64-bit PowerShell for system maintenance.":"Rendszerkarbantart\u00e1shoz 64 bites PowerShell sz\u00fcks\u00e9ges.","Requires administrator privileges. Reopen PowerShell elevated under the same authorized user.":"Rendszergazdai jogosults\u00e1g sz\u00fcks\u00e9ges. Ind\u00edtsa \u00fajra a PowerShellt rendszergazdak\u00e9nt, ugyanazon jogosult felhaszn\u00e1l\u00f3 alatt.","Command completed; check application behavior.":"A parancs befejez\u0151d\u00f6tt; ellen\u0151rizze az alkalmaz\u00e1s m\u0171k\u00f6d\u00e9s\u00e9t.","Could not open the requested page. Follow the manual steps.":"A k\u00e9rt oldal nem nyithat\u00f3 meg. K\u00f6vesse a k\u00e9zi l\u00e9p\u00e9seket.","Installed application hints (registry registrations only; portable/Store apps may not appear).":"Telep\u00edtett alkalmaz\u00e1sok (be\u00e1ll\u00edt\u00e1sjegyz\u00e9k \u00e9s el\u00e9rhet\u0151 csomagadatok alapj\u00e1n; hordozhat\u00f3 alkalmaz\u00e1sok kimaradhatnak).","No installation, repair or inventory upload was performed.":"Nem t\u00f6rt\u00e9nt telep\u00edt\u00e9s, jav\u00edt\u00e1s vagy lelt\u00e1rfelt\u00f6lt\u00e9s.","Use a non-elevated session for current-user Recycle Bin cleanup.":"A felhaszn\u00e1l\u00f3i Lomt\u00e1r \u00fcr\u00edt\u00e9s\u00e9t norm\u00e1l jogosults\u00e1g\u00fa munkamenetben v\u00e9gezze.","Recycle Bin cmdlet unavailable. Use Windows Storage settings.":"A Lomt\u00e1r parancsa nem \u00e9rhet\u0151 el. Haszn\u00e1lja a Windows t\u00e1rhelybe\u00e1ll\u00edt\u00e1sait.","Recycle Bin clear command completed.":"A Lomt\u00e1r \u00fcr\u00edt\u00e9si parancsa befejez\u0151d\u00f6tt.","Recycle Bin clear did not complete; check the bin manually.":"A Lomt\u00e1r \u00fcr\u00edt\u00e9se nem teljes; ellen\u0151rizze k\u00e9zzel.","Use non-elevated PowerShell for developer cache cleanup.":"A fejleszt\u0151i gyors\u00edt\u00f3t\u00e1r tiszt\u00edt\u00e1s\u00e1hoz norm\u00e1l PowerShell sz\u00fcks\u00e9ges.",".NET CLI not found. No cleanup performed.":"A .NET parancssori eszk\u00f6z nem tal\u00e1lhat\u00f3. Nem t\u00f6rt\u00e9nt tiszt\u00edt\u00e1s.","NuGet HTTP cache command failed; an installed SDK is required.":"A NuGet HTTP gyors\u00edt\u00f3t\u00e1r parancsa sikertelen; telep\u00edtett SDK sz\u00fcks\u00e9ges.","Read-only diagnostic snapshot (no serial numbers or product keys).":"Csak olvashat\u00f3 diagnosztikai \u00e1ttekint\u00e9s (sorozatsz\u00e1mok \u00e9s term\u00e9kkulcsok n\u00e9lk\u00fcl).","Memory information unavailable.":"A mem\u00f3riaadatok nem \u00e9rhet\u0151k el.","Disk information unavailable.":"A lemezadatok nem \u00e9rhet\u0151k el.","Export reports from a non-elevated session.":"A jelent\u00e9st norm\u00e1l jogosults\u00e1g\u00fa munkamenetb\u0151l export\u00e1lja.","No recorded actions yet.":"M\u00e9g nincs r\u00f6gz\u00edtett m\u0171velet.","Restart Windows when ready.":"Ha k\u00e9szen \u00e1ll, ind\u00edtsa \u00fajra a Windowst.","Use Clear clipboard data and Win+V to review pinned items.":"Haszn\u00e1lja a v\u00e1g\u00f3lapadatok t\u00f6rl\u00e9s\u00e9t; a Win+V seg\u00edts\u00e9g\u00e9vel ellen\u0151rizze a r\u00f6gz\u00edtett elemeket.","Find Search history on this device and select Clear device search history.":"Keresse az eszk\u00f6z keres\u00e9si el\u0151zm\u00e9nyeit, \u00e9s v\u00e1lassza azok t\u00f6rl\u00e9s\u00e9t.","Complete Explorer settings, then press Enter":"Fejezze be a F\u00e1jlkezel\u0151 be\u00e1ll\u00edt\u00e1sait, majd nyomja meg az Entert","Review categories carefully; do not select Downloads unless explicitly authorized.":"Gondosan ellen\u0151rizze a kateg\u00f3ri\u00e1kat; a Let\u00f6lt\u00e9sek mapp\u00e1t csak k\u00fcl\u00f6n j\u00f3v\u00e1hagy\u00e1ssal v\u00e1lassza ki.","Open LibreOffice Start Center with no document open.":"Nyissa meg a LibreOffice kezd\u0151k\u00f6zpontj\u00e1t megnyitott dokumentum n\u00e9lk\u00fcl.","Open the Recent Documents dropdown and select Clear Recent Documents.":"A legut\u00f3bbi dokumentumok men\u00fcj\u00e9ben v\u00e1lassza az el\u0151zm\u00e9nyek t\u00f6rl\u00e9s\u00e9t.","Do not remove documents from disk.":"Ne t\u00f6r\u00f6lj\u00f6n dokumentumokat a lemezr\u0151l.","Open VLC > Media > Open Recent Media > Clear.":"VLC > M\u00e9dia > Legut\u00f3bbi m\u00e9dia megnyit\u00e1sa > T\u00f6rl\u00e9s.","Windows Jump Lists are handled separately in Privacy and history.":"A Windows ugr\u00f3list\u00e1i k\u00fcl\u00f6n t\u00f6r\u00f6lhet\u0151k az Adatv\u00e9delem \u00e9s el\u0151zm\u00e9nyek men\u00fcben.","Open Home > Recent. Select the desired entries and choose Remove from Recent if offered.":"Kezd\u0151lap > Legut\u00f3bbiak. Jel\u00f6lje ki az elemeket, majd v\u00e1lassza az elt\u00e1vol\u00edt\u00e1st a legut\u00f3bbiak k\u00f6z\u00fcl, ha el\u00e9rhet\u0151.","Do not choose Delete. Cloud and starred entries may be separate.":"Ne v\u00e1lassza a f\u00e1jl t\u00f6rl\u00e9s\u00e9t. A felh\u0151s \u00e9s csillagozott elemek k\u00fcl\u00f6n kezelhet\u0151k.","Open WinRAR > Options > Clear history (supported versions).":"WinRAR > Be\u00e1ll\u00edt\u00e1sok > El\u0151zm\u00e9nyek t\u00f6rl\u00e9se (t\u00e1mogatott verzi\u00f3kon).","Choose only the recent archive/path lists you want cleared.":"Csak a t\u00f6r\u00f6lni k\u00edv\u00e1nt arch\u00edvum- \u00e9s \u00fatvonalel\u0151zm\u00e9nyeket v\u00e1lassza.","Save every open tab that contains needed content before closing it.":"Bez\u00e1r\u00e1s el\u0151tt mentse az \u00f6sszes sz\u00fcks\u00e9ges tartalm\u00fa lapot.","On supported Windows 11 Notepad versions, open Settings and choose the option to start a new session.":"A Windows 11 Jegyzett\u00f6mb t\u00e1mogatott verzi\u00f3in a be\u00e1ll\u00edt\u00e1sokban v\u00e1lassza az \u00faj munkamenet ind\u00edt\u00e1s\u00e1t.","Do not delete the TabState or session storage; it can contain unsaved text.":"Ne t\u00f6r\u00f6lje a TabState mapp\u00e1t vagy a munkamenet t\u00e1rol\u00f3j\u00e1t; mentetlen sz\u00f6veget tartalmazhat.","Save work, fully quit Teams and check that any important local data is backed up.":"Mentse munk\u00e1j\u00e1t, l\u00e9pjen ki teljesen a Teamsb\u0151l, \u00e9s ellen\u0151rizze a fontos helyi adatok ment\u00e9s\u00e9t.","For new Teams: Installed apps > Microsoft Teams > Advanced options > Reset.":"\u00daj Teams: Telep\u00edtett alkalmaz\u00e1sok > Microsoft Teams > Speci\u00e1lis be\u00e1ll\u00edt\u00e1sok > Alaphelyzetbe \u00e1ll\u00edt\u00e1s.","Reset removes local app data/preferences and may require signing in again.":"Az alaphelyzetbe \u00e1ll\u00edt\u00e1s t\u00f6rli a helyi alkalmaz\u00e1sadatokat \u00e9s be\u00e1ll\u00edt\u00e1sokat; \u00faj bejelentkez\u00e9s sz\u00fcks\u00e9ges lehet.","Use only for client problems, not missing server-side chats/messages.":"Csak klienshib\u00e1kn\u00e1l haszn\u00e1lja, ne a szerveren hi\u00e1nyz\u00f3 \u00fczenetek jav\u00edt\u00e1s\u00e1ra.","Check sync status first; safeguard unsynced changes and pause other file operations.":"El\u0151bb ellen\u0151rizze a szinkroniz\u00e1l\u00e1st; mentse a m\u00e9g nem szinkroniz\u00e1lt m\u00f3dos\u00edt\u00e1sokat, \u00e9s \u00e1ll\u00edtsa le az egy\u00e9b f\u00e1jlm\u0171veleteket.","Use the official OneDrive /reset procedure in the current user session.":"K\u00f6vesse a hivatalos OneDrive /reset elj\u00e1r\u00e1st az aktu\u00e1lis felhaszn\u00e1l\u00f3 munkamenet\u00e9ben.","A reset causes a full sync and you may need to select folders again.":"Az alaphelyzetbe \u00e1ll\u00edt\u00e1s teljes szinkroniz\u00e1l\u00e1st ind\u00edt; a mapp\u00e1kat \u00fajra ki kellhet v\u00e1lasztani.","Open the following official instructions in a browser:":"Nyissa meg a k\u00f6vetkez\u0151 hivatalos \u00fatmutat\u00f3t a b\u00f6ng\u00e9sz\u0151ben:","Save and close all Office applications.":"Mentse munk\u00e1j\u00e1t, \u00e9s z\u00e1rja be az \u00f6sszes Office-alkalmaz\u00e1st.","Installed apps > Microsoft 365 / Microsoft Office > Modify > Quick Repair.":"Telep\u00edtett alkalmaz\u00e1sok > Microsoft 365 / Microsoft Office > M\u00f3dos\u00edt\u00e1s > Gyorsjav\u00edt\u00e1s.","For MSI installations use Programs and Features > Change > Repair.":"MSI-telep\u00edt\u00e9s eset\u00e9n: Programok \u00e9s szolg\u00e1ltat\u00e1sok > M\u00f3dos\u00edt\u00e1s > Jav\u00edt\u00e1s.","This repairs the installed suite; do not select uninstall.":"Ez a telep\u00edtett csomagot jav\u00edtja; ne v\u00e1lassza az elt\u00e1vol\u00edt\u00e1st.","Open Settings > Network & Internet and run the network troubleshooter where available.":"Nyissa meg a G\u00e9ph\u00e1z > H\u00e1l\u00f3zat \u00e9s internet men\u00fct, \u00e9s futtassa a h\u00e1l\u00f3zati hibaelh\u00e1r\u00edt\u00f3t, ha el\u00e9rhet\u0151.","Avoid Network reset unless specifically needed; it can remove adapter and VPN configuration.":"A h\u00e1l\u00f3zat alaphelyzetbe \u00e1ll\u00edt\u00e1s\u00e1t csak indokolt esetben haszn\u00e1lja; t\u00f6r\u00f6lheti az adapter- \u00e9s VPN-be\u00e1ll\u00edt\u00e1sokat.","Choose the system drive, then select Thumbnails or Temporary files as intended.":"V\u00e1lassza a rendszermeghajt\u00f3t, majd ig\u00e9ny szerint a b\u00e9lyegk\u00e9peket vagy ideiglenes f\u00e1jlokat.","Review every checkbox. Do not select Downloads, Recycle Bin or previous Windows installations without authorization.":"Ellen\u0151rizze az \u00f6sszes jel\u00f6l\u0151n\u00e9gyzetet. K\u00fcl\u00f6n j\u00f3v\u00e1hagy\u00e1s n\u00e9lk\u00fcl ne v\u00e1lassza a Let\u00f6lt\u00e9seket, a Lomt\u00e1rat vagy a kor\u00e1bbi Windows-telep\u00edt\u00e9seket.","Make sure no update is actively installing and restart if Windows requests it.":"Ellen\u0151rizze, hogy nem fut friss\u00edt\u00e9stelep\u00edt\u00e9s; ha a Windows k\u00e9ri, ind\u00edtsa \u00fajra a g\u00e9pet.","Open Settings > Troubleshoot > Other troubleshooters > Windows Update (or Get Help on newer builds).":"G\u00e9ph\u00e1z > Hibaelh\u00e1r\u00edt\u00e1s > Egy\u00e9b hibaelh\u00e1r\u00edt\u00f3k > Windows Update (\u00fajabb verzi\u00f3kon Seg\u00edts\u00e9g k\u00e9r\u00e9se).","This tool does not delete the SoftwareDistribution folder or update history.":"Az eszk\u00f6z nem t\u00f6rli a SoftwareDistribution mapp\u00e1t vagy a friss\u00edt\u00e9si el\u0151zm\u00e9nyeket.","Finish any file copies and save work.":"Fejezze be a f\u00e1jlm\u00e1sol\u00e1sokat, \u00e9s mentse munk\u00e1j\u00e1t.","Open Task Manager (Ctrl+Shift+Esc), select Windows Explorer, then Restart.":"Nyissa meg a Feladatkezel\u0151t (Ctrl+Shift+Esc), v\u00e1lassza a Windows Int\u00e9z\u0151t, majd az \u00dajraind\u00edt\u00e1s lehet\u0151s\u00e9get.","This interrupts Explorer windows and the taskbar temporarily.":"A F\u00e1jlkezel\u0151 ablakai \u00e9s a t\u00e1lca \u00e1tmenetileg megszakadnak.","LibreOffice recent documents":"LibreOffice dokumentumel\u0151zm\u00e9nyek","VLC recent media":"VLC m\u00e9diael\u0151zm\u00e9nyek","Acrobat/Reader recent PDFs":"Acrobat/Reader PDF-el\u0151zm\u00e9nyek","WinRAR recent archives":"WinRAR arch\u00edvumel\u0151zm\u00e9nyek","Notepad session":"Jegyzett\u00f6mb munkamenet","Microsoft Teams reset":"Microsoft Teams alaphelyzetbe \u00e1ll\u00edt\u00e1sa","OneDrive sync reset":"OneDrive szinkroniz\u00e1l\u00e1s alaphelyzetbe \u00e1ll\u00edt\u00e1sa","Office Quick Repair":"Office gyorsjav\u00edt\u00e1s","Network troubleshooter":"H\u00e1l\u00f3zati hibaelh\u00e1r\u00edt\u00e1s","Windows Disk Cleanup":"Windows Lemezkarbantart\u00f3","Windows Update troubleshooting":"Windows Update hibaelh\u00e1r\u00edt\u00e1s","Restart Explorer":"F\u00e1jlkezel\u0151 \u00fajraind\u00edt\u00e1sa","Detected":"\u00c9szlelve","Not detected":"Nem \u00e9szlelhet\u0151","{0} files removed; {1:N1} MiB logical size; {2} skipped/failed":"{0} f\u00e1jl t\u00f6r\u00f6lve; {1:N1} MiB logikai m\u00e9ret; {2} kihagyva/sikertelen","OS: {0} | Build {1}":"Rendszer: {0} | Build {1}","Office: {0}":"Office: {0}","User: {0} | Admin: {1}":"Felhaszn\u00e1l\u00f3: {0} | Rendszergazda: {1}","UI: {0}":"Nyelv: {0}","Disk: {0:N1} GiB free":"Lemez: {0:N1} GiB szabad","Brave cache":"Brave gyors\u00edt\u00f3t\u00e1r","Completed":"Befejez\u0151d\u00f6tt","Incomplete":"Nem teljes","Failed":"Sikertelen","Command completed":"Parancs befejez\u0151d\u00f6tt","Failed or incomplete":"Sikertelen vagy nem teljes","Instructions displayed; manual action not verified":"\u00datmutat\u00f3 megjelen\u00edtve; a k\u00e9zi m\u0171velet nincs ellen\u0151rizve","Command completed (current user)":"Parancs befejez\u0151d\u00f6tt (aktu\u00e1lis felhaszn\u00e1l\u00f3)","Incomplete or unavailable":"Nem teljes vagy nem el\u00e9rhet\u0151","Automatic steps completed":"Az automatikus l\u00e9p\u00e9sek befejez\u0151dtek","Office history":"Office-el\u0151zm\u00e9nyek","Windows recent":"Windows dokumentumel\u0151zm\u00e9nyek","Jump Lists":"Ugr\u00f3list\u00e1k","Run history":"Futtat\u00e1si el\u0151zm\u00e9nyek","Paint history":"Paint-el\u0151zm\u00e9nyek","RDP history":"T\u00e1voli asztal el\u0151zm\u00e9nyei","7-Zip folder/copy history":"7-Zip mappa- \u00e9s m\u00e1sol\u00e1si el\u0151zm\u00e9nyek","Full history":"Teljes el\u0151zm\u00e9nytiszt\u00edt\u00e1s","DNS flush":"DNS-gyors\u00edt\u00f3t\u00e1r \u00fcr\u00edt\u00e9se","Print queue reset":"Nyomtat\u00e1si sor \u00fcr\u00edt\u00e9se","Store cache":"\u00c1ruh\u00e1z gyors\u00edt\u00f3t\u00e1ra","DISM repair":"DISM jav\u00edt\u00e1s","Component store analysis":"\u00d6sszetev\u0151t\u00e1r-elemz\u00e9s","Component store":"\u00d6sszetev\u0151t\u00e1r","Delivery Optimization cache":"K\u00e9zbes\u00edt\u00e9soptimaliz\u00e1l\u00e1s gyors\u00edt\u00f3t\u00e1ra","Winsock reset":"Winsock alaphelyzetbe \u00e1ll\u00edt\u00e1sa","Recycle Bin":"Lomt\u00e1r","NuGet HTTP cache":"NuGet HTTP gyors\u00edt\u00f3t\u00e1r","User temp (older than 7 days)":"Felhaszn\u00e1l\u00f3i ideiglenes f\u00e1jlok (7 napn\u00e1l r\u00e9gebbiek)","NVIDIA shader cache":"NVIDIA shader-gyors\u00edt\u00f3t\u00e1r","AMD shader cache":"AMD shader-gyors\u00edt\u00f3t\u00e1r","Standard":"\u00c1ltal\u00e1nos","Browsers":"B\u00f6ng\u00e9sz\u0151k","Cache cleanup ({0})":"Gyors\u00edt\u00f3t\u00e1r-tiszt\u00edt\u00e1s ({0})","  {0,-35} {1,8:N1} MiB ({2} files)":"  {0,-35} {1,8:N1} MiB ({2} f\u00e1jl)","Generated: {0}":"K\u00e9sz\u00fclt: {0}","Windows build: {0}":"Windows build: {0}","Results are local action summaries, not proof of secure erasure or repair success.":"Az eredm\u00e9nyek helyi m\u0171veleti \u00f6sszes\u00edt\u00e9sek; nem igazolj\u00e1k a biztons\u00e1gos adatt\u00f6rl\u00e9st vagy a jav\u00edt\u00e1s siker\u00e9t.","Saved: {0}":"Mentve: {0}","RAM: {0:N1} GiB total, {1:N1} GiB free":"RAM: {0:N1} GiB \u00f6sszesen, {1:N1} GiB szabad","Drive {0} : {1:N1} GiB free / {2:N1} GiB":"Meghajt\u00f3 {0}: {1:N1} GiB szabad / {2:N1} GiB","Service {0}: {1}":"Szolg\u00e1ltat\u00e1s {0}: {1}","PowerShell: {0} | 64-bit process: {1}":"PowerShell: {0} | 64 bites folyamat: {1}","Windows: {0} | build {1}":"Windows: {0} | build {1}","Running":"Fut","Stopped":"Le\u00e1ll\u00edtva","Save your work and close: ":"Mentse munk\u00e1j\u00e1t, \u00e9s z\u00e1rja be: ","Save work and exit completely: ":"Mentse munk\u00e1j\u00e1t, \u00e9s l\u00e9pjen ki teljesen: ","Removed {0} spool files. Spooler restarted.":"{0} nyomtat\u00e1si f\u00e1jl t\u00f6r\u00f6lve. A nyomtat\u00e1sisor-kezel\u0151 \u00fajraindult.","Open Chrome, Edge, Firefox or Brave in the intended profile and press Ctrl+Shift+Delete.":"Nyissa meg a Chrome, Edge, Firefox vagy Brave megfelel\u0151 profilj\u00e1t, majd nyomja meg a Ctrl+Shift+Delete billenty\u0171ket.","Intel shader cache":"Intel shader-gyors\u00edt\u00f3t\u00e1r","NVIDIA/AMD/Intel shader caches older than 7 days (preview)":"7 napn\u00e1l r\u00e9gebbi NVIDIA/AMD/Intel shader-gyors\u00edt\u00f3t\u00e1rak (el\u0151n\u00e9zet)","Total: {0:N1} MiB ({1} files)":"\u00d6sszesen: {0:N1} MiB ({1} f\u00e1jl)","Developer package caches":"Fejleszt\u0151i csomaggyors\u00edt\u00f3t\u00e1rak","Developer caches":"Fejleszt\u0151i gyors\u00edt\u00f3t\u00e1rak","pip cache information (guided)":"pip gyors\u00edt\u00f3t\u00e1r inform\u00e1ci\u00f3 (\u00fatmutat\u00f3)","pip cache cleanup (guided)":"pip gyors\u00edt\u00f3t\u00e1r tiszt\u00edt\u00e1sa (\u00fatmutat\u00f3)","npm cache verification and garbage collection (guided)":"npm gyors\u00edt\u00f3t\u00e1r ellen\u0151rz\u00e9se \u00e9s karbantart\u00e1sa (\u00fatmutat\u00f3)","pip cache information":"pip gyors\u00edt\u00f3t\u00e1r inform\u00e1ci\u00f3","pip cache cleanup":"pip gyors\u00edt\u00f3t\u00e1r tiszt\u00edt\u00e1sa","npm cache verification":"npm gyors\u00edt\u00f3t\u00e1r ellen\u0151rz\u00e9se","Open a non-elevated terminal using the intended Python environment.":"Nyisson norm\u00e1l jogosults\u00e1g\u00fa termin\u00e1lt a megfelel\u0151 Python-k\u00f6rnyezetben.","Run: python -m pip cache info":"Futtassa: python -m pip cache info","This displays cache information without removing packages.":"Megjelen\u00edti a gyors\u00edt\u00f3t\u00e1r adatait csomagok t\u00f6rl\u00e9se n\u00e9lk\u00fcl.","Close other Python package installation/build processes. Use the intended Python environment in a non-elevated terminal.":"Z\u00e1rja be a t\u00f6bbi Python-csomagtelep\u00edt\u00e9si \u00e9s ford\u00edt\u00e1si folyamatot. A megfelel\u0151 Python-k\u00f6rnyezetben norm\u00e1l termin\u00e1lt haszn\u00e1ljon.","Review the cache location and confirm it is your own cache, not a shared or custom cache.":"Ellen\u0151rizze, hogy a gyors\u00edt\u00f3t\u00e1r a saj\u00e1tja, nem megosztott vagy egy\u00e9ni t\u00e1rol\u00f3.","If you intend to remove the cached downloads and wheels, run: python -m pip cache purge":"Ha t\u00f6r\u00f6lni k\u00edv\u00e1nja a let\u00f6lt\u00f6tt \u00e9s wheel gyors\u00edt\u00f3t\u00e1rat, futtassa: python -m pip cache purge","Installed packages are not removed. Future installs may need to download or build packages again.":"A telep\u00edtett csomagok megmaradnak. K\u00e9s\u0151bb \u00fajra le kellhet t\u00f6lteni vagy ford\u00edtani \u0151ket.","Close other npm install/build processes. Open a non-elevated terminal in the intended environment.":"Z\u00e1rja be a t\u00f6bbi npm telep\u00edt\u00e9si \u00e9s ford\u00edt\u00e1si folyamatot. Nyisson norm\u00e1l termin\u00e1lt a megfelel\u0151 k\u00f6rnyezetben.","Run: npm config get cache":"Futtassa: npm config get cache","Review the cache location; do not proceed on a shared or unexpected cache.":"Ellen\u0151rizze a gyors\u00edt\u00f3t\u00e1r hely\u00e9t; megosztott vagy v\u00e1ratlan \u00fatvonaln\u00e1l ne folytassa.","Run: npm cache verify":"Futtassa: npm cache verify","This verifies cached data and garbage collects unneeded data. It is not a read-only operation. No project node_modules folders are targeted.":"Ellen\u0151rzi a gyors\u00edt\u00f3t\u00e1r adatait \u00e9s elt\u00e1vol\u00edtja a felesleges elemeket. Nem csak olvas\u00e1si m\u0171velet. A projektek node_modules mapp\u00e1it nem \u00e9rinti.","Printer diagnostics (read-only)":"Nyomtat\u00f3diagnosztika (csak olvas\u00e1s)","Printer diagnostics and repair":"Nyomtat\u00f3diagnosztika \u00e9s jav\u00edt\u00e1s","Print Spooler status unavailable.":"A nyomtat\u00e1sisor-kezel\u0151 \u00e1llapota nem \u00e9rhet\u0151 el.","PrintManagement commands unavailable. Open Windows printer settings.":"A PrintManagement parancsok nem el\u00e9rhet\u0151k. Nyissa meg a Windows nyomtat\u00f3be\u00e1ll\u00edt\u00e1sait.","Registered printers: {0}":"Regisztr\u00e1lt nyomtat\u00f3k: {0}","  Pending jobs: {0}":"  F\u00fcgg\u0151 feladatok: {0}","  Queue count unavailable.":"  A v\u00e1rakoz\u00f3 feladatok sz\u00e1ma nem \u00e9rhet\u0151 el.","Printer enumeration unavailable.":"A nyomtat\u00f3k felsorol\u00e1sa nem \u00e9rhet\u0151 el.","Open Windows printer settings":"Windows nyomtat\u00f3be\u00e1ll\u00edt\u00e1sok megnyit\u00e1sa","Printers":"Nyomtat\u00f3k","Advanced system diagnostics":"R\u00e9szletes rendszerdiagnosztika","Diagnostics":"Diagnosztika","Storage health (read-only)":"Meghajt\u00f3k \u00e1llapota (csak olvas\u00e1s)","Storage health provider unavailable.":"A meghajt\u00f3k \u00e1llapotadatai nem \u00e9rhet\u0151k el.","Disk {0}: {1:N1} GiB | Health: {2} | Media: {3}":"Meghajt\u00f3 {0}: {1:N1} GiB | \u00c1llapot: {2} | T\u00edpus: {3}","Temperature":"H\u0151m\u00e9rs\u00e9klet (\u00b0C)","PowerOnHours":"\u00dczem\u00f3ra","Wear":"Elhaszn\u00e1l\u00f3d\u00e1s (%)","ReadErrorsUncorrected":"Jav\u00edtatlan olvas\u00e1si hib\u00e1k","WriteErrorsUncorrected":"Jav\u00edtatlan \u00edr\u00e1si hib\u00e1k","  Reliability counters unavailable.":"  A megb\u00edzhat\u00f3s\u00e1gi sz\u00e1ml\u00e1l\u00f3k nem \u00e9rhet\u0151k el.","Provider health is not a complete SMART test. USB/RAID devices may hide health data.":"A szolg\u00e1ltat\u00f3 \u00e1llapotjelz\u00e9se nem teljes SMART-vizsg\u00e1lat. USB/RAID eszk\u00f6z\u00f6k elrejthetik az adatokat.","Battery status (read-only)":"Akkumul\u00e1tor \u00e1llapota (csak olvas\u00e1s)","No battery reported.":"Nem tal\u00e1lhat\u00f3 akkumul\u00e1tor.","Battery {0}: charge {1}%":"Akkumul\u00e1tor {0}: t\u00f6lt\u00f6tts\u00e9g {1}%","  Full charge: {0} mWh / design: {1} mWh ({2:N1}%)":"  Teljes t\u00f6lt\u00e9s: {0} mWh / tervezett: {1} mWh ({2:N1}%)","  Capacity data not provided by WMI.":"  A WMI nem szolg\u00e1ltat kapacit\u00e1sadatokat.","Battery data unavailable.":"Az akkumul\u00e1toradatok nem \u00e9rhet\u0151k el.","For a detailed battery report, use the separate Windows battery report guide.":"A r\u00e9szletes akkumul\u00e1torjelent\u00e9shez haszn\u00e1lja a k\u00fcl\u00f6n Windows-\u00fatmutat\u00f3t.","Windows health indicators (read-only)":"Windows \u00e1llapotjelz\u0151k (csak olvas\u00e1s)","Windows licensing provider reports a licensed product.":"A Windows licencszolg\u00e1ltat\u00f3 licencelt term\u00e9ket jelez.","No licensed Windows product reported; verify Activation settings.":"Nem tal\u00e1lhat\u00f3 licencelt Windows-term\u00e9k; ellen\u0151rizze az Aktiv\u00e1l\u00e1s be\u00e1ll\u00edt\u00e1sait.","Windows activation status unavailable.":"A Windows aktiv\u00e1l\u00e1si \u00e1llapota nem \u00e9rhet\u0151 el.","A restart indicator could not be read.":"Egy \u00fajraind\u00edt\u00e1si jelz\u0151 nem olvashat\u00f3.","Component servicing":"\u00d6sszetev\u0151k karbantart\u00e1sa","Windows Update":"Windows Update","Pending file operations":"F\u00fcgg\u0151 f\u00e1jlm\u0171veletek","Restart indicators found:":"\u00dajraind\u00edt\u00e1sra utal\u00f3 jelek:","No known restart indicators found; this is not a guarantee.":"Nem tal\u00e1lhat\u00f3 ismert \u00fajraind\u00edt\u00e1si jelz\u0151; ez nem garancia.","AMRunningMode":"Defender m\u0171k\u00f6d\u00e9si m\u00f3d","AntivirusEnabled":"V\u00edruskeres\u0151 enged\u00e9lyezve","RealTimeProtectionEnabled":"Val\u00f3s idej\u0171 v\u00e9delem enged\u00e9lyezve","AntivirusSignatureLastUpdated":"V\u00edrusdefin\u00edci\u00f3k utols\u00f3 friss\u00edt\u00e9se","Defender status alone does not establish overall antivirus protection.":"A Defender \u00e1llapota \u00f6nmag\u00e1ban nem igazolja a teljes v\u00edrusv\u00e9delmet.","Defender status unavailable.":"A Defender \u00e1llapota nem \u00e9rhet\u0151 el.","Service status does not establish whether Windows is up to date.":"A szolg\u00e1ltat\u00e1s \u00e1llapota nem igazolja, hogy a Windows naprak\u00e9sz.","Device Manager problem indicators (read-only)":"Eszk\u00f6zkezel\u0151 hibajelz\u00e9sek (csak olvas\u00e1s)","No nonzero device problem codes reported.":"Nincs jelentett nem nulla eszk\u00f6zhibak\u00f3d.","  {0} | problem code {1}":"  {0} | hibak\u00f3d {1}","Disconnected or intentionally disabled devices can also have problem codes.":"A lev\u00e1lasztott vagy sz\u00e1nd\u00e9kosan letiltott eszk\u00f6z\u00f6k is jelezhetnek hibak\u00f3dot.","Device problem information unavailable.":"Az eszk\u00f6zhiba-adatok nem \u00e9rhet\u0151k el.","Network adapters (read-only; no IP or MAC addresses)":"H\u00e1l\u00f3zati adapterek (csak olvas\u00e1s; IP- \u00e9s MAC-c\u00edm n\u00e9lk\u00fcl)","Network adapter provider unavailable.":"A h\u00e1l\u00f3zati adapteradatok nem \u00e9rhet\u0151k el.","Detailed Windows battery report (guided)":"R\u00e9szletes Windows akkumul\u00e1torjelent\u00e9s (\u00fatmutat\u00f3)","Detailed Windows battery report":"R\u00e9szletes Windows akkumul\u00e1torjelent\u00e9s","Open a trusted terminal. Run: powercfg /batteryreport":"Nyisson megb\u00edzhat\u00f3 termin\u00e1lt. Futtassa: powercfg /batteryreport","Windows writes an HTML report and displays its location.":"A Windows HTML-jelent\u00e9st k\u00e9sz\u00edt \u00e9s megjelen\u00edti annak hely\u00e9t.","The native report can contain computer name, battery serials and usage history. Review before sharing.":"A Windows-jelent\u00e9s g\u00e9pnevet, akkumul\u00e1tor-sorozatsz\u00e1mot \u00e9s haszn\u00e1lati el\u0151zm\u00e9nyeket tartalmazhat. Megoszt\u00e1s el\u0151tt ellen\u0151rizze.","Startup applications (guided)":"Automatikusan indul\u00f3 alkalmaz\u00e1sok (\u00fatmutat\u00f3)","Startup applications":"Automatikusan indul\u00f3 alkalmaz\u00e1sok","Review startup apps in Windows Settings or Task Manager.":"Ellen\u0151rizze az automatikusan indul\u00f3 alkalmaz\u00e1sokat a G\u00e9ph\u00e1zban vagy a Feladatkezel\u0151ben.","Do not disable security, backup or accessibility applications without checking their purpose.":"Ne tiltsa le a biztons\u00e1gi, ment\u00e9si vagy akad\u00e1lymentes\u00edt\u00e9si alkalmaz\u00e1sokat szerep\u00fck ellen\u0151rz\u00e9se n\u00e9lk\u00fcl.","Windows Update settings":"Windows Update be\u00e1ll\u00edt\u00e1sok","Maintenance report":"Karbantart\u00e1si jegyz\u0151k\u00f6nyv","Export printable HTML maintenance report":"Nyomtathat\u00f3 HTML karbantart\u00e1si jegyz\u0151k\u00f6nyv export\u00e1l\u00e1sa","Save a local report containing action names, times and aggregate results? No personal file paths or usernames are included.":"Menti a helyi jelent\u00e9st a m\u0171veletek nev\u00e9vel, id\u0151pontj\u00e1val \u00e9s \u00f6sszes\u00edtett eredm\u00e9nyeivel? Nem tartalmaz szem\u00e9lyes f\u00e1jl\u00fatvonalakat vagy felhaszn\u00e1l\u00f3neveket.","Hardware inventory (read-only)":"Hardverlelt\u00e1r (csak olvas\u00e1s)","CPU":"Processzor","GPU":"Grafikus vez\u00e9rl\u0151","Motherboard":"Alaplap","Name":"N\u00e9v","NumberOfCores":"Magok","NumberOfLogicalProcessors":"Logikai processzorok","DriverVersion":"Illeszt\u0151program-verzi\u00f3","Manufacturer":"Gy\u00e1rt\u00f3","Product":"Term\u00e9k","Unavailable":"Nem el\u00e9rhet\u0151","RAM: {0:N1} GiB installed across {1} reported modules":"RAM: {0:N1} GiB, {1} jelentett modul","  Module: {0:N1} GiB | Configured speed: {1}":"  Modul: {0:N1} GiB | Be\u00e1ll\u00edtott sebess\u00e9g: {1}","Windows installation date: {0}":"Windows telep\u00edt\u00e9si d\u00e1tuma: {0}","Uptime: {0} days, {1} hours":"\u00dczemid\u0151: {0} nap, {1} \u00f3ra","Windows installation or uptime data unavailable.":"A telep\u00edt\u00e9si d\u00e1tum vagy \u00fczemid\u0151 nem \u00e9rhet\u0151 el.","Recent Windows hotfix inventory (read-only)":"Legut\u00f3bbi Windows-jav\u00edt\u00f3csomagok (csak olvas\u00e1s)","No hotfix entries returned.":"Nincs jelentett jav\u00edt\u00f3csomag.","Hotfix inventory unavailable.":"A jav\u00edt\u00f3csomagok list\u00e1ja nem \u00e9rhet\u0151 el.","This is not complete update history or proof of patch compliance.":"Ez nem teljes friss\u00edt\u00e9si el\u0151zm\u00e9ny \u00e9s nem igazolja a naprak\u00e9szs\u00e9get.","Installed signed-driver inventory (read-only)":"Telep\u00edtett al\u00e1\u00edrt illeszt\u0151programok (csak olvas\u00e1s)","Driver entries: {0}":"Illeszt\u0151program-bejegyz\u00e9sek: {0}","Driver inventory unavailable.":"Az illeszt\u0151programok list\u00e1ja nem \u00e9rhet\u0151 el.","DNS and HTTPS connectivity test (external request)":"DNS- \u00e9s HTTPS-kapcsolat tesztel\u00e9se (k\u00fcls\u0151 k\u00e9r\u00e9s)","Run DNS and HTTPS connectivity checks to www.microsoft.com? This sends ordinary network requests to an external service.":"Futtatja a DNS- \u00e9s HTTPS-kapcsolat ellen\u0151rz\u00e9s\u00e9t a www.microsoft.com c\u00edmen? Ez szok\u00e1sos h\u00e1l\u00f3zati k\u00e9r\u00e9seket k\u00fcld egy k\u00fcls\u0151 szolg\u00e1ltat\u00e1snak.","DNS A record lookup: {0}":"DNS A rekord felold\u00e1sa: {0}","Successful":"Sikeres","No result":"Nincs eredm\u00e9ny","DNS lookup failed or timed out.":"A DNS-felold\u00e1s sikertelen vagy t\u00fall\u00e9pte az id\u0151korl\u00e1tot.","HTTPS response: {0}":"HTTPS-v\u00e1lasz: {0}","HTTPS request failed or timed out.":"A HTTPS-k\u00e9r\u00e9s sikertelen vagy t\u00fall\u00e9pte az id\u0151korl\u00e1tot.","One endpoint does not establish general internet availability. Proxy and policy restrictions may affect results.":"Egyetlen v\u00e9gpont el\u00e9r\u00e9se nem igazolja az \u00e1ltal\u00e1nos internetkapcsolatot. Proxy- \u00e9s h\u00e1zirend-korl\u00e1toz\u00e1sok befoly\u00e1solhatj\u00e1k az eredm\u00e9nyt.","Free system disk GiB":"Szabad rendszermeghajt\u00f3 (GiB)","Free RAM GiB":"Szabad RAM (GiB)","{0}: {1:N2} -> {2:N2} (change {3:+0.00;-0.00;0.00})":"{0}: {1:N2} -> {2:N2} (v\u00e1ltoz\u00e1s {3:+0.00;-0.00;0.00})","Resource changes can have other causes and do not prove maintenance effectiveness.":"Az er\u0151forr\u00e1sok v\u00e1ltoz\u00e1s\u00e1nak m\u00e1s oka is lehet; \u00f6nmag\u00e1ban nem igazolja a karbantart\u00e1s hat\u00e9konys\u00e1g\u00e1t.","Include aggregate before/after free disk and RAM measurements in this report?":"A jelent\u00e9s tartalmazza a karbantart\u00e1s el\u0151tti \u00e9s ut\u00e1ni \u00f6sszes\u00edtett szabad lemezter\u00fclet- \u00e9s RAM-m\u00e9r\u00e9seket?","Before and after measurements":"Karbantart\u00e1s el\u0151tti \u00e9s ut\u00e1ni m\u00e9r\u00e9sek","Capture before-maintenance measurements":"Karbantart\u00e1s el\u0151tti m\u00e9r\u00e9sek r\u00f6gz\u00edt\u00e9se","Compare current measurements to baseline":"Aktu\u00e1lis m\u00e9r\u00e9sek \u00f6sszehasonl\u00edt\u00e1sa a kiindul\u00e1si \u00e9rt\u00e9kekkel","Baseline captured in memory. Previous baseline replaced.":"Kiindul\u00e1si m\u00e9r\u00e9sek r\u00f6gz\u00edtve a mem\u00f3ri\u00e1ban. A kor\u00e1bbi \u00e9rt\u00e9kek fel\u00fcl\u00edrva.","Capture a baseline first.":"El\u0151bb r\u00f6gz\u00edtse a kiindul\u00e1si m\u00e9r\u00e9seket.","File system check":"F\u00e1jlrendszer ellen\u0151rz\u00e9se","File system check (guided)":"F\u00e1jlrendszer ellen\u0151rz\u00e9se (\u00fatmutat\u00f3)","Back up important data first, especially if storage health is uncertain.":"El\u0151bb k\u00e9sz\u00edtsen biztons\u00e1gi ment\u00e9st a fontos adatokr\u00f3l, k\u00fcl\u00f6n\u00f6sen bizonytalan meghajt\u00f3\u00e1llapot eset\u00e9n.","For an NTFS system volume, open an elevated terminal and run: chkdsk C: /scan":"NTFS rendszerk\u00f6tet eset\u00e9n nyisson rendszergazdai termin\u00e1lt, majd futtassa: chkdsk C: /scan","Check that C: is the intended volume. This command can perform online NTFS repairs.":"Ellen\u0151rizze, hogy a C: a megfelel\u0151 k\u00f6tet. A parancs online NTFS-jav\u00edt\u00e1sokat is v\u00e9gezhet.","Do not run /f or /r automatically; repairs may require a restart and stress failing media.":"Ne futtassa automatikusan a /f vagy /r kapcsol\u00f3t; a jav\u00edt\u00e1s \u00fajraind\u00edt\u00e1st ig\u00e9nyelhet \u00e9s terhelheti a hib\u00e1s adathordoz\u00f3t.","If errors or hardware warnings appear, prioritize backup and separate diagnosis.":"Hib\u00e1k vagy hardverfigyelmeztet\u00e9sek eset\u00e9n a ment\u00e9s \u00e9s k\u00fcl\u00f6n diagnosztika az els\u0151dleges.","System restore point":"Rendszer-vissza\u00e1ll\u00edt\u00e1si pont","System restore point (guided)":"Rendszer-vissza\u00e1ll\u00edt\u00e1si pont (\u00fatmutat\u00f3)","Open System Protection and check that protection is enabled for the system drive.":"Nyissa meg a Rendszerv\u00e9delem ablakot, \u00e9s ellen\u0151rizze, hogy akt\u00edv-e a rendszermeghajt\u00f3 v\u00e9delme.","Choose Create and enter a descriptive name before planned system changes.":"Tervezett rendszerm\u00f3dos\u00edt\u00e1sok el\u0151tt v\u00e1lassza a L\u00e9trehoz\u00e1s lehet\u0151s\u00e9get, \u00e9s adjon meg besz\u00e9des nevet.","A restore point is not a backup of personal files and may be unavailable.":"A vissza\u00e1ll\u00edt\u00e1si pont nem a szem\u00e9lyes f\u00e1jlok biztons\u00e1gi ment\u00e9se, \u00e9s nem mindig \u00e9rhet\u0151 el.","The toolkit does not enable System Protection, change its storage quota or delete restore points.":"Az eszk\u00f6z nem kapcsolja be a Rendszerv\u00e9delmet, nem m\u00f3dos\u00edtja a t\u00e1rhelykv\u00f3t\u00e1t \u00e9s nem t\u00f6r\u00f6l vissza\u00e1ll\u00edt\u00e1si pontokat."}
'@ | ConvertFrom-Json
    $uiLanguage = if ($Language -ne 'Auto') { $Language } elseif ((Get-UICulture).TwoLetterISOLanguageName -eq 'hu') { 'hu' } else { 'en' }

    function Get-UiText([string]$Text) {
        if ($uiLanguage -eq 'hu') {
            $entry = $huText.PSObject.Properties[$Text]
            if ($entry) { return [string]$entry.Value }
        }
        return $Text
    }

    function Show-MenuText([string]$Text) {
        foreach ($line in ($Text -split '\r?\n')) {
            if ($line -match '^(\s*\[[^\]]+\]\s+)(.*)$') {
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
        } catch { Write-Warning (Get-UiText '7-Zip folder/copy history cleanup incomplete.'); return $false }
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
            if (-not (Test-PlainPath $Directory)) { Write-Warning (Get-UiText 'Unsafe recent-list path skipped.'); return $false }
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
            Write-Warning ((Get-UiText 'Save your work and close: ') + (($running.ProcessName | Sort-Object -Unique) -join ', '))
            return $false
        }
        return $true
    }

    function Clear-OfficeHistory {
        if (-not (Test-OfficeClosed)) { return $false }
        Write-Host (Get-UiText 'Office: removing local recent-file and recent-folder lists (including local pins).')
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
        Write-Host (Get-UiText '  Cloud recent files/favorites may return when Office synchronizes.') -ForegroundColor Yellow
        return $ok
    }

    function Clear-WindowsRecent {
        Write-Host (Get-UiText 'Windows: clearing recent-document usage lists and Explorer address/search suggestions.')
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
            Write-Host (Get-UiText '  Windows Shell recent documents cleared.') -ForegroundColor Green
        } catch { $ok = $false; Write-Warning "Shell clear failed: $($_.Exception.Message)" }
        if (-not (Remove-ListFiles $windowsRecent @('.lnk','.url'))) { $ok = $false }
        foreach ($leaf in @('TypedPaths','WordWheelQuery')) {
            if (-not (Remove-HistoryKey (Join-Path $explorerKey $leaf))) { $ok = $false }
        }
        return $ok
    }

    function Reset-JumpLists {
        Write-Host (Get-UiText 'Windows: resetting cached Jump Lists, including user-pinned files/folders and Quick Access pins.')
        $ok = $true
        if (-not (Remove-ListFiles (Join-Path $windowsRecent 'AutomaticDestinations') @('.automaticDestinations-ms'))) { $ok = $false }
        if (-not (Remove-ListFiles (Join-Path $windowsRecent 'CustomDestinations') @('.customDestinations-ms'))) { $ok = $false }
        Write-Host (Get-UiText '  Pinned applications on the taskbar are not targeted.')
        return $ok
    }

    function Open-ActivitySettings {
        Write-Host (Get-UiText 'Windows activity history: finish through the supported Settings page.') -ForegroundColor Cyan
        Write-Host (Get-UiText '  Select Clear / Clear history (Torles in Hungarian) if available.')
        Write-Host (Get-UiText '  Optionally turn off Store my activity history on this device.')
        Write-Host (Get-UiText '  Windows 11 has no Windows 10-style Timeline; settings vary by build.')
        try { Start-Process 'ms-settings:privacy-activityhistory' -ErrorAction Stop }
        catch { Write-Warning (Get-UiText 'Could not open Settings. Use Settings > Privacy (and security) > Activity history, if available.') }
    }

    function Open-ExplorerOptions {
        Write-Host (Get-UiText 'In File Explorer Options > General > Privacy, click Clear.')
        Write-Host (Get-UiText 'You can also turn off recent files and frequently used folders there.')
        try { Start-Process 'control.exe' -ArgumentList 'folders' -ErrorAction Stop }
        catch { Write-Warning (Get-UiText 'Open File Explorer Options manually.') }
    }

    function Show-Result([bool]$Ok) {
        if ($Ok) { Write-Host (Get-UiText 'Selected automatic cleanup completed.') -ForegroundColor Green }
        else { Write-Warning (Get-UiText 'Cleanup was incomplete. Review warnings, close affected apps, sign out/in and retry if needed.') }
        Write-Host (Get-UiText 'Sign out and back in if Explorer still shows cached items.')
    }


    $isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    $local = [Environment]::GetFolderPath([Environment+SpecialFolder]::LocalApplicationData)
    if ($isAdmin) { Write-Warning (Get-UiText 'Elevated session: use only for authorized system repair. Run user cache cleanup non-elevated.') }
    $report = New-Object 'System.Collections.Generic.List[string]'
    $beforeSnapshot = [ordered]@{}

    function Add-Report([string]$Label, [string]$Result) {
        $report.Add(('{0:HH:mm:ss} | {1} | {2}' -f (Get-Date), (Get-UiText $Label), (Get-UiText $Result)))
    }

    function Test-AppsClosed([string[]]$Names) {
        $session = (Get-Process -Id $PID).SessionId
        $running = @(Get-Process -Name $Names -ErrorAction SilentlyContinue | Where-Object { $_.SessionId -eq $session })
        if ($running.Count) {
            Write-Warning ((Get-UiText 'Save work and exit completely: ') + (($running.ProcessName | Sort-Object -Unique) -join ', '))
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
            catch { Write-Warning (Get-UiText 'An inaccessible cache directory was skipped.'); continue }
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
            @{ Label='AMD shader cache'; Leaf='AMD\VkCache' },
            @{ Label='Intel shader cache'; Leaf='Intel\ShaderCache' }
        )) {
            [pscustomobject]@{ Label=$gpu.Label; Root=(Join-Path $local $gpu.Leaf); Before=[datetime]::UtcNow.AddDays(-7); Apps=@(); Pattern='*' }
        }
        foreach ($browser in @(
            @{ Label='Chrome'; Base='Google\Chrome\User Data'; Apps=@('chrome') },
            @{ Label='Edge'; Base='Microsoft\Edge\User Data'; Apps=@('msedge') },
            @{ Label='Brave'; Base='BraveSoftware\Brave-Browser\User Data'; Apps=@('brave') }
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
            Write-Warning (Get-UiText 'Run user cache/temp cleanup in a non-elevated PowerShell session. Elevated sessions are reserved for system repairs.')
            return
        }
        $targets = @(Get-CacheTargets | Where-Object { if ($Category -eq 'Browsers') { $_.Label -in @('Chrome cache','Edge cache','Firefox cache','Brave cache') } elseif ($Category -eq 'Standard') { $_.Label -in @('User temp (older than 7 days)','DirectX shader cache','Chrome cache','Edge cache','Firefox cache','Brave cache') } elseif ($Category -eq 'GPU') { $_.Label -in @('NVIDIA shader cache','AMD shader cache','Intel shader cache') } else { $_.Label -like $Category } })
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
        if (-not $plan.Count) { Write-Host (Get-UiText 'No eligible files found (or paths/apps skipped).'); return }
        Write-Host (Get-UiText 'Estimated logical file sizes; locked files may not be removable.') -ForegroundColor Cyan
        foreach ($group in @($plan | Group-Object Label)) {
            $bytes = ($group.Group | Measure-Object Bytes -Sum).Sum
            Write-Host ((Get-UiText '  {0,-35} {1,8:N1} MiB ({2} files)') -f (Get-UiText $group.Name), ($bytes / 1MB), $group.Count)
        }
        $totalBytes = ($plan | Measure-Object Bytes -Sum).Sum
        Write-Host ((Get-UiText 'Total: {0:N1} MiB ({1} files)') -f ($totalBytes / 1MB),$plan.Count) -ForegroundColor Cyan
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
        $summary = (Get-UiText '{0} files removed; {1:N1} MiB logical size; {2} skipped/failed') -f $deleted, ($bytesRemoved / 1MB), $skipped
        Write-Host $summary -ForegroundColor Cyan
        Add-Report ((Get-UiText 'Cache cleanup ({0})') -f (Get-UiText $Category)) $summary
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
        } catch { Write-Warning (Get-UiText 'RDP recent list cleanup incomplete.'); return $false }
    }

    function Open-BrowserHistoryGuide {
        Write-Host (Get-UiText 'Open Chrome, Edge, Firefox or Brave in the intended profile and press Ctrl+Shift+Delete.')
        Write-Host (Get-UiText 'Choose the desired time range and ONLY browsing/download history (and cache if desired).')
        Write-Host (Get-UiText 'Leave cookies/site data, passwords, autofill, permissions and other items unchecked.')
        Write-Host (Get-UiText 'Review sync settings first: deleting synced history can affect other devices.')
        Write-Host (Get-UiText 'Repeat for each profile. This tool does not modify browser history databases.')
    }

    function Invoke-Repair([string]$Label, [string]$Prompt, [scriptblock]$Action, [switch]$Admin) {
        if ($Admin -and [Environment]::Is64BitOperatingSystem -and -not [Environment]::Is64BitProcess) { Write-Warning (Get-UiText 'Use 64-bit PowerShell for system maintenance.'); return }
        if ($Admin -and -not $isAdmin) { Write-Warning (Get-UiText 'Requires administrator privileges. Reopen PowerShell elevated under the same authorized user.'); return }
        if (-not (Confirm-Action $Prompt)) { return }
        try { & $Action; Write-Host (Get-UiText 'Command completed; check application behavior.') -ForegroundColor Green; Add-Report $Label 'Command completed' }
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
        Write-Host ((Get-UiText 'Removed {0} spool files. Spooler restarted.') -f $count)
    }

    function Invoke-NativeCommand([string]$Exe, [string[]]$Arguments) {
        & $Exe @Arguments
        if ($LASTEXITCODE -ne 0) { throw "$Exe returned exit code $LASTEXITCODE" }
    }

    function Show-Guide([string]$Label, [string[]]$Steps, [string]$Settings = '') {
        Write-Host ""
        Write-Host (Get-UiText $Label) -ForegroundColor Cyan
        foreach ($step in $Steps) { Write-Host ('  ' + (Get-UiText $step)) }
        if ($Settings) {
            try { Start-Process $Settings -ErrorAction Stop }
            catch { Write-Warning (Get-UiText 'Could not open the requested page. Follow the manual steps.') }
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
        if (Get-Command Get-AppxPackage -ErrorAction SilentlyContinue) {
            try {
                foreach ($pkg in @(Get-AppxPackage -ErrorAction Stop)) {
                    if ($pkg.Name -eq 'MSTeams') { $names += 'Microsoft Teams' }
                    if ($pkg.Name -eq 'Microsoft.WindowsNotepad') { $names += 'Windows Notepad (Store)' }
                }
            } catch { } # Registry-based detection remains available.
        }
        foreach ($app in @(
            @{ Name='Google Chrome'; Pattern='Google Chrome' },
            @{ Name='Microsoft Edge'; Pattern='Microsoft Edge' },
            @{ Name='Mozilla Firefox'; Pattern='Mozilla Firefox' },
            @{ Name='Brave'; Pattern='^Brave( Browser)?$' },
            @{ Name='LibreOffice'; Pattern='LibreOffice' },
            @{ Name='VLC'; Pattern='VLC media player' },
            @{ Name='Adobe Acrobat/Reader'; Pattern='Adobe Acrobat|Adobe Reader' },
            @{ Name='WinRAR'; Pattern='WinRAR' },
            @{ Name='7-Zip'; Pattern='7-Zip' },
            @{ Name='Microsoft OneDrive'; Pattern='Microsoft OneDrive' },
            @{ Name='Microsoft Teams'; Pattern='Microsoft Teams' },
            @{ Name='Windows Notepad (Store)'; Pattern='Windows Notepad \(Store\)' }
        )) {
            $found = @($names | Where-Object { $_ -match $app.Pattern }).Count -gt 0
            [pscustomobject]@{ Name=$app.Name; Detected=$found }
        }
    }

    function Show-AppInventory([switch]$NoPause) {
        Write-Host (Get-UiText 'Installed application hints (registry registrations only; portable/Store apps may not appear).')
        foreach ($app in @(Get-AppInventory)) {
            $status = if ($app.Detected) { Get-UiText 'Detected' } else { Get-UiText 'Not detected' }
            Write-Host ('  {0,-28} {1}' -f $app.Name,$status)
        }
        if (Get-Command dotnet.exe -CommandType Application -ErrorAction SilentlyContinue) { Write-Host '  .NET CLI available on PATH (SDK availability not verified)' }
        Write-Host (Get-UiText 'No installation, repair or inventory upload was performed.')
        if (-not $NoPause) { [void](Read-UiChoice 'Press Enter to return') }
    }

    function Clear-UserRecycleBin {
        if ($isAdmin) { Write-Warning (Get-UiText 'Use a non-elevated session for current-user Recycle Bin cleanup.'); return }
        if (-not (Get-Command Clear-RecycleBin -ErrorAction SilentlyContinue)) { Write-Warning (Get-UiText 'Recycle Bin cmdlet unavailable. Use Windows Storage settings.'); return }
        Write-Warning (Get-UiText 'This permanently removes the current user Recycle Bin contents on all drives. Files cannot be restored from the bin afterward.')
        Write-Host (Get-UiText 'Inspect the Recycle Bin yourself before continuing.')
        if ((Read-UiChoice 'Type EMPTY to explicitly authorize permanent deletion') -cne 'EMPTY') { return }
        try {
            Clear-RecycleBin -Confirm:$false -ErrorAction Stop
            Add-Report 'Recycle Bin' 'Command completed (current user)'
            Write-Host (Get-UiText 'Recycle Bin clear command completed.') -ForegroundColor Green
        } catch { Write-Warning (Get-UiText 'Recycle Bin clear did not complete; check the bin manually.'); Add-Report 'Recycle Bin' 'Incomplete or unavailable' }
    }

    function Clear-NuGetHttpCache {
        if ($isAdmin) { Write-Warning (Get-UiText 'Use non-elevated PowerShell for developer cache cleanup.'); return }
        $cmd = Get-Command dotnet.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $cmd) { Write-Warning (Get-UiText '.NET CLI not found. No cleanup performed.'); return }
        if (-not (Test-AppsClosed @('devenv','MSBuild','dotnet','nuget'))) { return }
        if (-not (Confirm-Action 'Clear only the NuGet HTTP download cache? Later restores may need network access. Installed packages and global-packages are not targeted.')) { return }
        try {
            Invoke-NativeCommand $cmd.Source @('nuget','locals','http-cache','--clear')
            Add-Report 'NuGet HTTP cache' 'Command completed'
        } catch { Write-Warning (Get-UiText 'NuGet HTTP cache command failed; an installed SDK is required.'); Add-Report 'NuGet HTTP cache' 'Failed' }
    }

    function Get-PendingRestartHints {
        # Indicators only; absence is not proof no restart is needed.
        foreach ($item in @(
            @{ Label='Component servicing'; Path='HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending' },
            @{ Label='Windows Update'; Path='HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired' }
        )) {
            try {
                if (Test-Path -LiteralPath $item.Path -ErrorAction Stop) { $item.Label }
            } catch { Write-Warning (Get-UiText 'A restart indicator could not be read.') }
        }
        try {
            $value = Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager' -Name PendingFileRenameOperations -ErrorAction SilentlyContinue
            if ($value.PendingFileRenameOperations) { 'Pending file operations' }
        } catch { Write-Warning (Get-UiText 'A restart indicator could not be read.') }
    }

    function Show-StorageHealth {
        Write-Host (Get-UiText 'Storage health (read-only)') -ForegroundColor Cyan
        if (-not (Get-Command Get-PhysicalDisk -ErrorAction SilentlyContinue)) {
            Write-Warning (Get-UiText 'Storage health provider unavailable.'); return
        }
        try {
            $disks = @(Get-PhysicalDisk -ErrorAction Stop)
            if (-not $disks.Count) { Write-Warning (Get-UiText 'Storage health provider unavailable.'); return }
            $i = 0
            foreach ($disk in $disks) {
                $i++
                Write-Host ((Get-UiText 'Disk {0}: {1:N1} GiB | Health: {2} | Media: {3}') -f $i,($disk.Size / 1GB),$disk.HealthStatus,$disk.MediaType)
                if (Get-Command Get-StorageReliabilityCounter -ErrorAction SilentlyContinue) {
                    try {
                        $counter = Get-StorageReliabilityCounter -PhysicalDisk $disk -ErrorAction Stop
                        foreach ($field in @('Temperature','PowerOnHours','Wear','ReadErrorsUncorrected','WriteErrorsUncorrected')) {
                            $p = $counter.PSObject.Properties[$field]
                            if ($p -and $null -ne $p.Value) { Write-Host ('  {0}: {1}' -f (Get-UiText $field),$p.Value) }
                        }
                    } catch { Write-Host (Get-UiText '  Reliability counters unavailable.') }
                }
            }
        } catch { Write-Warning (Get-UiText 'Storage health provider unavailable.') }
        Write-Host (Get-UiText 'Provider health is not a complete SMART test. USB/RAID devices may hide health data.')
    }

    function Show-BatteryHealth {
        Write-Host (Get-UiText 'Battery status (read-only)') -ForegroundColor Cyan
        try {
            $batteries = @(Get-CimInstance -ClassName Win32_Battery -ErrorAction Stop)
            if (-not $batteries.Count) { Write-Host (Get-UiText 'No battery reported.'); return }
            $i = 0
            foreach ($battery in $batteries) {
                $i++
                if ($null -ne $battery.EstimatedChargeRemaining) {
                    Write-Host ((Get-UiText 'Battery {0}: charge {1}%') -f $i,$battery.EstimatedChargeRemaining)
                }
                $design = $battery.DesignCapacity
                $full = $battery.FullChargeCapacity
                if ($design -gt 0 -and $full -gt 0) {
                    Write-Host ((Get-UiText '  Full charge: {0} mWh / design: {1} mWh ({2:N1}%)') -f $full,$design,(100.0*$full/$design))
                } else { Write-Host (Get-UiText '  Capacity data not provided by WMI.') }
            }
        } catch { Write-Warning (Get-UiText 'Battery data unavailable.') }
        Write-Host (Get-UiText 'For a detailed battery report, use the separate Windows battery report guide.')
    }

    function Show-WindowsHealth {
        Write-Host (Get-UiText 'Windows health indicators (read-only)') -ForegroundColor Cyan
        try {
            $products = @(Get-CimInstance -ClassName SoftwareLicensingProduct -Filter "ApplicationID = '55c92734-d682-4d71-983e-d6ec3f16059f' AND PartialProductKey IS NOT NULL" -ErrorAction Stop)
            if ($products.Count) {
                $licensed = @($products | Where-Object { $_.LicenseStatus -eq 1 }).Count
                if ($licensed) { Write-Host (Get-UiText 'Windows licensing provider reports a licensed product.') }
                else { Write-Host (Get-UiText 'No licensed Windows product reported; verify Activation settings.') }
            } else { Write-Host (Get-UiText 'Windows activation status unavailable.') }
        } catch { Write-Warning (Get-UiText 'Windows activation status unavailable.') }
        $hints = @(Get-PendingRestartHints)
        if ($hints.Count) {
            Write-Host (Get-UiText 'Restart indicators found:') -ForegroundColor Yellow
            foreach ($hint in $hints) { Write-Host ('  ' + (Get-UiText $hint)) }
        } else { Write-Host (Get-UiText 'No known restart indicators found; this is not a guarantee.') }
        if (Get-Command Get-MpComputerStatus -ErrorAction SilentlyContinue) {
            try {
                $mp = Get-MpComputerStatus -ErrorAction Stop
                foreach ($field in @('AMRunningMode','AntivirusEnabled','RealTimeProtectionEnabled','AntivirusSignatureLastUpdated')) {
                    $p = $mp.PSObject.Properties[$field]
                    if ($p -and $null -ne $p.Value) { Write-Host ('  {0}: {1}' -f (Get-UiText $field),$p.Value) }
                }
                Write-Host (Get-UiText 'Defender status alone does not establish overall antivirus protection.')
            } catch { Write-Warning (Get-UiText 'Defender status unavailable.') }
        } else { Write-Host (Get-UiText 'Defender status unavailable.') }
        foreach ($name in @('wuauserv','BITS')) {
            $svc = Get-Service -Name $name -ErrorAction SilentlyContinue
            if ($svc) { Write-Host ((Get-UiText 'Service {0}: {1}') -f $name,(Get-UiText ([string]$svc.Status))) }
        }
        Write-Host (Get-UiText 'Service status does not establish whether Windows is up to date.')
    }

    function Show-DeviceProblems {
        Write-Host (Get-UiText 'Device Manager problem indicators (read-only)') -ForegroundColor Cyan
        try {
            $devices = @(Get-CimInstance -ClassName Win32_PnPEntity -Filter 'ConfigManagerErrorCode <> 0' -ErrorAction Stop)
            if (-not $devices.Count) { Write-Host (Get-UiText 'No nonzero device problem codes reported.'); return }
            foreach ($device in $devices) {
                Write-Host ((Get-UiText '  {0} | problem code {1}') -f $device.Name,$device.ConfigManagerErrorCode)
            }
            Write-Host (Get-UiText 'Disconnected or intentionally disabled devices can also have problem codes.')
        } catch { Write-Warning (Get-UiText 'Device problem information unavailable.') }
    }

    function Show-NetworkAdapters {
        Write-Host (Get-UiText 'Network adapters (read-only; no IP or MAC addresses)') -ForegroundColor Cyan
        if (-not (Get-Command Get-NetAdapter -ErrorAction SilentlyContinue)) { Write-Warning (Get-UiText 'Network adapter provider unavailable.'); return }
        try {
            foreach ($adapter in @(Get-NetAdapter -ErrorAction Stop)) {
                Write-Host ('  {0} | {1} | {2}' -f $adapter.Name,$adapter.Status,$adapter.LinkSpeed)
            }
        } catch { Write-Warning (Get-UiText 'Network adapter provider unavailable.') }
    }

    function Get-HardwareSummary {
        # Only selected model and capacity fields. No serial numbers or hardware IDs.
        $queries = @(
            @{ Class='Win32_Processor'; Label='CPU'; Fields=@('Name','NumberOfCores','NumberOfLogicalProcessors') },
            @{ Class='Win32_VideoController'; Label='GPU'; Fields=@('Name','DriverVersion') },
            @{ Class='Win32_BaseBoard'; Label='Motherboard'; Fields=@('Manufacturer','Product') }
        )
        foreach ($query in $queries) {
            try {
                $devices = @(Get-CimInstance -ClassName $query.Class -ErrorAction Stop)
                if (-not $devices.Count) { '{0}: {1}' -f (Get-UiText $query.Label),(Get-UiText 'Unavailable'); continue }
                foreach ($device in $devices) {
                    $values = @($query.Fields | ForEach-Object {
                        $property = $device.PSObject.Properties[$_]
                        if ($property -and $null -ne $property.Value -and [string]$property.Value -ne '') {
                            '{0}: {1}' -f (Get-UiText $_),([string]$property.Value)
                        }
                    })
                    '{0} | {1}' -f (Get-UiText $query.Label),($values -join ' | ')
                }
            } catch { '{0}: {1}' -f (Get-UiText $query.Label),(Get-UiText 'Unavailable') }
        }
        try {
            $modules = @(Get-CimInstance -ClassName Win32_PhysicalMemory -ErrorAction Stop)
            if ($modules.Count) {
                $total = ($modules | Measure-Object Capacity -Sum).Sum
                (Get-UiText 'RAM: {0:N1} GiB installed across {1} reported modules') -f ($total/1GB),$modules.Count
                foreach ($module in $modules) {
                    (Get-UiText '  Module: {0:N1} GiB | Configured speed: {1}') -f ($module.Capacity/1GB),$(if ($module.ConfiguredClockSpeed -gt 0) { $module.ConfiguredClockSpeed } else { Get-UiText 'Unavailable' })
                }
            } else { 'RAM: ' + (Get-UiText 'Unavailable') }
        } catch { 'RAM: ' + (Get-UiText 'Unavailable') }
        try {
            $osInfo = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop
            $uptime = (Get-Date) - $osInfo.LastBootUpTime
            (Get-UiText 'Windows installation date: {0}') -f $osInfo.InstallDate.ToString('yyyy-MM-dd')
            (Get-UiText 'Uptime: {0} days, {1} hours') -f [math]::Floor($uptime.TotalDays),$uptime.Hours
        } catch { Get-UiText 'Windows installation or uptime data unavailable.' }
    }

    function Show-HardwareInventory {
        Write-Host (Get-UiText 'Hardware inventory (read-only)') -ForegroundColor Cyan
        Get-HardwareSummary | ForEach-Object { Write-Host $_ }
    }

    function Show-RecentUpdates {
        Write-Host (Get-UiText 'Recent Windows hotfix inventory (read-only)') -ForegroundColor Cyan
        try {
            $items = @(Get-HotFix -ErrorAction Stop | Sort-Object InstalledOn -Descending | Select-Object -First 15)
            if (-not $items.Count) { Write-Host (Get-UiText 'No hotfix entries returned.') }
            foreach ($item in $items) {
                $date = if ($item.InstalledOn) { ([datetime]$item.InstalledOn).ToString('yyyy-MM-dd') } else { Get-UiText 'Unavailable' }
                Write-Host ('  {0} | {1} | {2}' -f $item.HotFixID,$item.Description,$date)
            }
        } catch { Write-Warning (Get-UiText 'Hotfix inventory unavailable.') }
        Write-Host (Get-UiText 'This is not complete update history or proof of patch compliance.')
    }

    function Show-DriverInventory {
        Write-Host (Get-UiText 'Installed signed-driver inventory (read-only)') -ForegroundColor Cyan
        try {
            $drivers = @(Get-CimInstance -ClassName Win32_PnPSignedDriver -ErrorAction Stop | Where-Object { $_.DeviceName } | Sort-Object DeviceName,DriverVersion)
            foreach ($driver in $drivers) {
                Write-Host ('  {0} | {1} | {2}' -f $driver.DeviceName,$driver.DriverProviderName,$driver.DriverVersion)
            }
            Write-Host ((Get-UiText 'Driver entries: {0}') -f $drivers.Count)
        } catch { Write-Warning (Get-UiText 'Driver inventory unavailable.') }
    }

    function Show-ConnectivityTest {
        # Explicit opt-in; fixed benign target, no user identifiers in request.
        if (-not (Confirm-Action 'Run DNS and HTTPS connectivity checks to www.microsoft.com? This sends ordinary network requests to an external service.')) { return }
        try {
            $records = @(Resolve-DnsName -Name 'www.microsoft.com' -Type A -DnsOnly -QuickTimeout -ErrorAction Stop | Where-Object { $_.Type -eq 'A' })
            Write-Host ((Get-UiText 'DNS A record lookup: {0}') -f $(if ($records.Count) { Get-UiText 'Successful' } else { Get-UiText 'No result' }))
        } catch { Write-Warning (Get-UiText 'DNS lookup failed or timed out.') }
        try {
            $response = Invoke-WebRequest -Uri 'https://www.microsoft.com/' -UseBasicParsing -TimeoutSec 15 -MaximumRedirection 0 -ErrorAction Stop
            Write-Host ((Get-UiText 'HTTPS response: {0}') -f [int]$response.StatusCode)
        } catch {
            if ($_.Exception.Response -and $_.Exception.Response.StatusCode) {
                Write-Host ((Get-UiText 'HTTPS response: {0}') -f [int]$_.Exception.Response.StatusCode)
            } else { Write-Warning (Get-UiText 'HTTPS request failed or timed out.') }
        }
        Write-Host (Get-UiText 'One endpoint does not establish general internet availability. Proxy and policy restrictions may affect results.')
    }

    function Show-FileSystemGuide {
        Show-Guide 'File system check' @(
            'Back up important data first, especially if storage health is uncertain.',
            'For an NTFS system volume, open an elevated terminal and run: chkdsk C: /scan',
            'Check that C: is the intended volume. This command can perform online NTFS repairs.',
            'Do not run /f or /r automatically; repairs may require a restart and stress failing media.',
            'If errors or hardware warnings appear, prioritize backup and separate diagnosis.'
        )
    }

    function Show-RestorePointGuide {
        Show-Guide 'System restore point' @(
            'Open System Protection and check that protection is enabled for the system drive.',
            'Choose Create and enter a descriptive name before planned system changes.',
            'A restore point is not a backup of personal files and may be unavailable.',
            'The toolkit does not enable System Protection, change its storage quota or delete restore points.'
        ) 'SystemPropertiesProtection.exe'
    }

    function Show-HealthMenu {
        while ($true) {
            Show-MenuText "
 [1] Storage health (read-only)
 [2] Battery status (read-only)
 [3] Windows health indicators (read-only)
 [4] Device Manager problem indicators (read-only)
 [5] Network adapters (read-only; no IP or MAC addresses)
 [6] Detailed Windows battery report (guided)
 [7] Startup applications (guided)
 [8] Windows Update settings
 [9] Hardware inventory (read-only)
 [H] Recent Windows hotfix inventory (read-only)
 [V] Installed signed-driver inventory (read-only)
 [F] File system check (guided)
 [0] Back"
            switch (Read-UiChoice 'Diagnostics') {
                '1' { Show-StorageHealth }
                '2' { Show-BatteryHealth }
                '3' { Show-WindowsHealth }
                '4' { Show-DeviceProblems }
                '5' { Show-NetworkAdapters }
                '6' { Show-Guide 'Detailed Windows battery report' @('Open a trusted terminal. Run: powercfg /batteryreport','Windows writes an HTML report and displays its location.','The native report can contain computer name, battery serials and usage history. Review before sharing.') }
                '7' { Show-Guide 'Startup applications' @('Review startup apps in Windows Settings or Task Manager.','Do not disable security, backup or accessibility applications without checking their purpose.') 'ms-settings:startupapps' }
                '8' { Start-Process 'ms-settings:windowsupdate' }
                '9' { Show-HardwareInventory }
                'h' { Show-RecentUpdates }
                'v' { Show-DriverInventory }
                'f' { Show-FileSystemGuide }
                '0' { return }
                default { Write-Host (Get-UiText 'Invalid option.') }
            }
        }
    }

    function Show-SystemOverview([switch]$NoPause) {
        Write-Host (Get-UiText 'Read-only diagnostic snapshot (no serial numbers or product keys).') -ForegroundColor Cyan
        Write-Host ((Get-UiText 'Windows: {0} | build {1}') -f $winName,$build)
        Write-Host ((Get-UiText 'PowerShell: {0} | 64-bit process: {1}') -f $PSVersionTable.PSVersion,[Environment]::Is64BitProcess)
        Write-Host ((Get-UiText 'Office: {0}') -f $officeLabel)
        try {
            $ram = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop
            Write-Host ((Get-UiText 'RAM: {0:N1} GiB total, {1:N1} GiB free') -f ($ram.TotalVisibleMemorySize / 1MB),($ram.FreePhysicalMemory / 1MB))
        } catch { Write-Warning (Get-UiText 'Memory information unavailable.') }
        try {
            Get-CimInstance -ClassName Win32_LogicalDisk -Filter 'DriveType = 3' -ErrorAction Stop | ForEach-Object {
                Write-Host ((Get-UiText 'Drive {0} : {1:N1} GiB free / {2:N1} GiB') -f $_.DeviceID,($_.FreeSpace / 1GB),($_.Size / 1GB))
            }
        } catch { Write-Warning (Get-UiText 'Disk information unavailable.') }
        foreach ($name in @('Spooler','wuauserv','BITS')) {
            $svc = Get-Service -Name $name -ErrorAction SilentlyContinue
            if ($svc) { Write-Host ((Get-UiText 'Service {0}: {1}') -f $name,(Get-UiText ([string]$svc.Status))) }
        }
        if (-not $NoPause) { [void](Read-UiChoice 'Press Enter to return') }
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

    function New-MaintenanceHtml([string[]]$Lines) {
        # All dynamic content is escaped. No scripts, external resources or personal identifiers.
        $heading = [Net.WebUtility]::HtmlEncode((Get-UiText 'Maintenance report'))
        $items = @($Lines | Where-Object { $_ -ne '' } | ForEach-Object {
            '<li>' + [Net.WebUtility]::HtmlEncode($_) + '</li>'
        }) -join [Environment]::NewLine
        $lang = if ($uiLanguage -eq 'hu') { 'hu' } else { 'en' }
        return @"
<!doctype html>
<html lang="$lang">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>CELLNET - $heading</title>
<style>
*{box-sizing:border-box}
body{font-family:Segoe UI,Arial,sans-serif;color:#142938;background:#edf2f5;margin:0;padding:24px;line-height:1.55}
main{max-width:800px;margin:0 auto;background:white;padding:36px;border-top:8px solid #087c85}
.brand{font-size:30px;font-weight:700;letter-spacing:3px;color:#087c85}
h1{font-size:25px;margin:8px 0 24px}
ul{list-style:none;padding:0;margin:0}
li{padding:10px 0;border-bottom:1px solid #dce5e9;white-space:pre-wrap;overflow-wrap:anywhere;break-inside:avoid}
footer{margin-top:24px;color:#516674;font-size:12px}
@media print{body{padding:0;background:white}main{max-width:none;padding:12px;border-top-width:4px}li{break-inside:avoid}}
</style>
</head>
<body>
<main><header><div class="brand">CELLNET</div><h1>$heading</h1></header>
<ul>
$items
</ul>
<footer>CELLNET Service Toolkit</footer>
</main>
</body>
</html>
"@
    }

    function Get-MaintenanceSnapshot {
        # Only aggregate system values; not a full diagnostic dump.
        $result = [ordered]@{}
        try {
            $disk = Get-CimInstance -ClassName Win32_LogicalDisk -Filter ("DeviceID = '{0}'" -f $env:SystemDrive) -ErrorAction Stop | Select-Object -First 1
            if ($disk -and $null -ne $disk.FreeSpace) { $result['Free system disk GiB'] = [math]::Round($disk.FreeSpace / 1GB,2) }
        } catch { }
        try {
            $osInfo = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop
            if ($null -ne $osInfo.FreePhysicalMemory) { $result['Free RAM GiB'] = [math]::Round($osInfo.FreePhysicalMemory / 1MB,2) }
        } catch { }
        return $result
    }

    function Get-SnapshotSummary($Before,$After) {
        foreach ($key in @('Free system disk GiB','Free RAM GiB')) {
            if ($Before.Contains($key) -and $After.Contains($key)) {
                (Get-UiText '{0}: {1:N2} -> {2:N2} (change {3:+0.00;-0.00;0.00})') -f (Get-UiText $key),$Before[$key],$After[$key],($After[$key]-$Before[$key])
            } else {
                '{0}: {1}' -f (Get-UiText $key),(Get-UiText 'Unavailable')
            }
        }
        Get-UiText 'Resource changes can have other causes and do not prove maintenance effectiveness.'
    }

    function Export-SessionReport([switch]$Html) {
        if ($isAdmin) { Write-Warning (Get-UiText 'Export reports from a non-elevated session.'); return }
        if (-not $report.Count) { Write-Host (Get-UiText 'No recorded actions yet.'); return }
        if (-not (Confirm-Action 'Save a local report containing action names, times and aggregate results? No personal file paths or usernames are included.')) { return }
        if (-not $local -or -not (Test-PlainPath $local)) { throw 'Local application data path unavailable or unsafe.' }
        $parent = Join-Path $local 'CELLNET-HistoryCleaner-Reports'
        if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -ErrorAction Stop | Out-Null }
        if (-not (Test-PlainPath $parent) -or -not (Test-Path -LiteralPath $parent -PathType Container)) { throw 'Report folder is not a plain directory.' }
        $extension = if ($Html) { 'html' } else { 'txt' }
        $name = 'report-{0}-{1}.{2}' -f (Get-Date -Format 'yyyyMMdd-HHmmss'),([guid]::NewGuid().ToString('N').Substring(0,8)),$extension
        $dest = Join-Path $parent $name
        $lines = @("CELLNET Service Toolkit v$scriptVersion", ((Get-UiText 'Generated: {0}') -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')), ((Get-UiText 'Windows build: {0}') -f $build), (Get-UiText 'Results are local action summaries, not proof of secure erasure or repair success.'), '') + $report.ToArray()
        if ($Html -and $beforeSnapshot -and (Confirm-Action 'Include aggregate before/after free disk and RAM measurements in this report?')) {
            $lines += @('', (Get-UiText 'Before and after measurements'))
            $lines += @(Get-SnapshotSummary $beforeSnapshot (Get-MaintenanceSnapshot))
        }
        $stream = [IO.File]::Open($dest,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
        try {
            $content = if ($Html) { New-MaintenanceHtml $lines } else { ($lines -join [Environment]::NewLine) + [Environment]::NewLine }
            $data = [Text.Encoding]::UTF8.GetBytes($content)
            $stream.Write($data,0,$data.Length)
        } finally { $stream.Dispose() }
        Write-Host ((Get-UiText 'Saved: {0}') -f $dest) -ForegroundColor Green
    }

    function Show-ReportMenu {
        while ($true) {
            Show-MenuText "
 [1] View session report
 [2] Export local text report
 [3] Export printable HTML maintenance report
 [4] Capture before-maintenance measurements
 [5] Compare current measurements to baseline
 [0] Back"
            switch (Read-UiChoice 'Report') {
                '1' { if ($report.Count) { $report | ForEach-Object { Write-Host $_ } } else { Write-Host (Get-UiText 'No recorded actions yet.') } }
                '2' { Export-SessionReport }
                '3' { Export-SessionReport -Html }
                '4' {
                    $beforeSnapshot.Clear()
                    $captured = Get-MaintenanceSnapshot
                    foreach ($key in $captured.Keys) { $beforeSnapshot[$key] = $captured[$key] }
                    Write-Host (Get-UiText 'Baseline captured in memory. Previous baseline replaced.')
                }
                '5' {
                    if ($beforeSnapshot.Count) { Get-SnapshotSummary $beforeSnapshot (Get-MaintenanceSnapshot) | ForEach-Object { Write-Host $_ } }
                    else { Write-Host (Get-UiText 'Capture a baseline first.') }
                }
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
 [4] DNS and HTTPS connectivity test (external request)
 [0] Back"
            switch (Read-UiChoice 'Network') {
                '1' { Invoke-Repair 'DNS flush' 'Flush the Windows DNS resolver cache?' { Clear-DnsClientCache -ErrorAction Stop } }
                '2' { Invoke-Repair 'Winsock reset' 'Reset Winsock catalog? VPN/security network providers may require repair. Do not do this over a remote session. Restart manually afterward.' { Invoke-NativeCommand 'netsh.exe' @('winsock','reset'); Write-Host (Get-UiText 'Restart Windows when ready.') } -Admin }
                '4' { Show-ConnectivityTest }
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
                '9' { Write-Host (Get-UiText 'Use Clear clipboard data and Win+V to review pinned items.'); Start-Process 'ms-settings:clipboard' }
                's' { Write-Host (Get-UiText 'Find Search history on this device and select Clear device search history.'); Start-Process 'ms-settings:search-permissions' }
                'f' {
                    if (Confirm-Action 'Clear Office and Windows recent lists AND pins?') {
                        if (Test-OfficeClosed) {
                            $a = Clear-OfficeHistory; $b = Clear-WindowsRecent; $c = Reset-JumpLists
                            Show-Result ($a -and $b -and $c)
                            Add-Report 'Full history' $(if ($a -and $b -and $c) {'Automatic steps completed'} else {'Incomplete'})
                            Open-ExplorerOptions
                            [void](Read-UiChoice 'Complete Explorer settings, then press Enter')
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
 [6] Brave cache
 [0] Back"
            switch (Read-UiChoice 'Browser') {
                '1' { Invoke-CacheCleanup 'Chrome cache' }
                '2' { Invoke-CacheCleanup 'Edge cache' }
                '3' { Invoke-CacheCleanup 'Firefox cache' }
                '4' { Invoke-CacheCleanup 'Browsers' }
                '5' { Open-BrowserHistoryGuide }
                '6' { Invoke-CacheCleanup 'Brave cache' }
                '0' { return }
                default { Write-Host (Get-UiText 'Invalid option.') }
            }
        }
    }

    function Show-DeveloperCacheMenu {
        while ($true) {
            Show-MenuText "
 [1] NuGet HTTP download cache only
 [2] pip cache information (guided)
 [3] pip cache cleanup (guided)
 [4] npm cache verification and garbage collection (guided)
 [0] Back"
            switch (Read-UiChoice 'Developer caches') {
                '1' { Clear-NuGetHttpCache }
                '2' { Show-Guide 'pip cache information' @('Open a non-elevated terminal using the intended Python environment.','Run: python -m pip cache info','This displays cache information without removing packages.') }
                '3' { Show-Guide 'pip cache cleanup' @('Close other Python package installation/build processes. Use the intended Python environment in a non-elevated terminal.','Run: python -m pip cache info','Review the cache location and confirm it is your own cache, not a shared or custom cache.','If you intend to remove the cached downloads and wheels, run: python -m pip cache purge','Installed packages are not removed. Future installs may need to download or build packages again.') }
                '4' { Show-Guide 'npm cache verification' @('Close other npm install/build processes. Open a non-elevated terminal in the intended environment.','Run: npm config get cache','Review the cache location; do not proceed on a shared or unexpected cache.','Run: npm cache verify','This verifies cached data and garbage collects unneeded data. It is not a read-only operation. No project node_modules folders are targeted.') }
                '0' { return }
                default { Write-Host (Get-UiText 'Invalid option.') }
            }
        }
    }

    function Show-PrinterDiagnostics {
        # Deliberately omit job titles, owners, network addresses and device serials.
        Write-Host (Get-UiText 'Printer diagnostics (read-only)') -ForegroundColor Cyan
        try {
            $svc = Get-Service -Name Spooler -ErrorAction Stop
            Write-Host ((Get-UiText 'Service {0}: {1}') -f 'Spooler',(Get-UiText ([string]$svc.Status)))
        } catch { Write-Warning (Get-UiText 'Print Spooler status unavailable.') }
        if (-not (Get-Command Get-Printer -ErrorAction SilentlyContinue)) {
            Write-Warning (Get-UiText 'PrintManagement commands unavailable. Open Windows printer settings.')
        } else {
            try {
                $printers = @(Get-Printer -ErrorAction Stop)
                Write-Host ((Get-UiText 'Registered printers: {0}') -f $printers.Count)
                foreach ($printer in $printers) {
                    Write-Host ('  {0} | {1}' -f $printer.Name,$printer.PrinterStatus)
                    try {
                        $count = @(Get-PrintJob -PrinterName $printer.Name -ErrorAction Stop).Count
                        Write-Host ((Get-UiText '  Pending jobs: {0}') -f $count)
                    } catch { Write-Host (Get-UiText '  Queue count unavailable.') }
                }
            } catch { Write-Warning (Get-UiText 'Printer enumeration unavailable.') }
        }
        [void](Read-UiChoice 'Press Enter to return')
    }

    function Show-PrinterMenu {
        while ($true) {
            Show-MenuText "
 [1] Printer diagnostics (read-only)
 [2] Reset print spooler queue (admin, all pending jobs lost)
 [3] Open Windows printer settings
 [0] Back"
            switch (Read-UiChoice 'Printers') {
                '1' { Show-PrinterDiagnostics }
                '2' { Invoke-Repair 'Print queue reset' 'Cancel ALL pending print jobs for all users and restart Spooler?' { Reset-PrintQueue } -Admin }
                '3' { Start-Process 'ms-settings:printers' }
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
 [7] NVIDIA/AMD/Intel shader caches older than 7 days (preview)
 [8] Windows Disk Cleanup (guided thumbnail/system temp)
 [9] Empty current-user Recycle Bin (permanent, separate authorization)
 [N] Developer package caches
 [0] Back"
            switch (Read-UiChoice 'Disk') {
                '1' { Invoke-CacheCleanup -ScanOnly }
                '2' { Invoke-CacheCleanup 'User temp*' }
                '3' { Invoke-CacheCleanup 'DirectX shader cache' }
                '4' { Write-Host (Get-UiText 'Review categories carefully; do not select Downloads unless explicitly authorized.'); Start-Process 'ms-settings:storagesense' }
                '5' { Invoke-Repair 'Delivery Optimization cache' 'Remove unpinned Delivery Optimization cached files?' { if (-not (Get-Command Delete-DeliveryOptimizationCache -ErrorAction SilentlyContinue)) { throw 'Cmdlet unavailable.' }; Delete-DeliveryOptimizationCache -Force -ErrorAction Stop } -Admin }
                '6' { Invoke-Repair 'Component store' 'Run supported DISM StartComponentCleanup? Avoid during updates; may take time.' { Invoke-NativeCommand 'dism.exe' @('/Online','/Cleanup-Image','/StartComponentCleanup') } -Admin }
                '7' { Invoke-CacheCleanup 'GPU' }
                '9' { Clear-UserRecycleBin }
                'n' { Show-DeveloperCacheMenu }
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
 [9] System restore point (guided)
 [0] Back"
            switch (Read-UiChoice 'Repair') {
                '1' { Invoke-Repair 'DNS flush' 'Flush the Windows DNS resolver cache?' { Clear-DnsClientCache -ErrorAction Stop } }
                '2' { Invoke-Repair 'Print queue reset' 'Cancel ALL pending print jobs for all users and restart Spooler?' { Reset-PrintQueue } -Admin }
                '3' { Invoke-Repair 'Store cache' 'Reset Microsoft Store cache? Store may open afterward.' { $p = Start-Process 'wsreset.exe' -Wait -PassThru; if ($p.ExitCode -ne 0) { throw "wsreset exited $($p.ExitCode)" } } }
                '4' { Invoke-Repair 'DISM repair' 'Run DISM RestoreHealth? This may download repair content through Windows Update.' { Invoke-NativeCommand 'dism.exe' @('/Online','/Cleanup-Image','/RestoreHealth') } -Admin }
                '5' { Invoke-Repair 'SFC' 'Scan and repair Windows system files?' { Invoke-NativeCommand 'sfc.exe' @('/scannow') } -Admin }
                '6' { Show-Guide 'Windows Update troubleshooting' @('Make sure no update is actively installing and restart if Windows requests it.','Open Settings > Troubleshoot > Other troubleshooters > Windows Update (or Get Help on newer builds).','This tool does not delete the SoftwareDistribution folder or update history.') 'ms-settings:troubleshoot' }
                '7' { Show-Guide 'Restart Explorer' @('Finish any file copies and save work.','Open Task Manager (Ctrl+Shift+Esc), select Windows Explorer, then Restart.','This interrupts Explorer windows and the taskbar temporarily.') }
                '9' { Show-RestorePointGuide }
                '8' { Invoke-Repair 'Component store analysis' 'Analyze component store size and cleanup recommendation (no changes)?' { Invoke-NativeCommand 'dism.exe' @('/Online','/Cleanup-Image','/AnalyzeComponentStore') } -Admin }
                '0' { return }
                default { Write-Host (Get-UiText 'Invalid option.') }
            }
        }
    }

    # Local script invocations may choose read-only, noninteractive modes.
    # No command-line option performs deletion or repair.
    switch ($Mode) {
        'Scan' { Invoke-CacheCleanup -ScanOnly; return }
        'Inventory' { Show-AppInventory -NoPause; return }
        'Overview' { Show-SystemOverview -NoPause; return }
        'Health' { Show-HardwareInventory; Show-StorageHealth; Show-BatteryHealth; Show-WindowsHealth; Show-DeviceProblems; Show-NetworkAdapters; return }
    }

    while ($true) {
        Write-Host ''
        Write-Host '======================================================' -ForegroundColor Cyan
        Write-Host "              CELLNET SERVICE TOOLKIT v$scriptVersion" -ForegroundColor Cyan
        Write-Host '======================================================' -ForegroundColor Cyan
        Write-Host (' ' + ((Get-UiText 'OS: {0} | Build {1}') -f $winName,$build))
        Write-Host (' ' + ((Get-UiText 'Office: {0}') -f $officeLabel))
        Write-Host (' ' + ((Get-UiText 'User: {0} | Admin: {1}') -f "$env:USERDOMAIN\$env:USERNAME",$isAdmin))
        Write-Host (' ' + ((Get-UiText 'UI: {0}') -f $uiLanguage))
        try {
            $drive = Get-PSDrive -Name ($env:SystemDrive.TrimEnd(':')) -ErrorAction Stop
            Write-Host (' ' + ((Get-UiText 'Disk: {0:N1} GiB free') -f ($drive.Free / 1GB)))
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
 [P] Printer diagnostics and repair
 [D] Advanced system diagnostics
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
                'p' { Show-PrinterMenu }
                'd' { Show-HealthMenu }
                'r' { Show-ReportMenu }
                'l' { $languageChoice = Read-Host 'English [E] / Magyar [H]'; if ($languageChoice -eq 'h') { $uiLanguage = 'hu' } elseif ($languageChoice -eq 'e') { $uiLanguage = 'en' } }
                '0' { return }
                default { Write-Host (Get-UiText 'Invalid option.') }
            }
        } catch { Write-Warning $_.Exception.Message }
    }
}
