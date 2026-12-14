# Tests use synthetic provider results; no real system state is modified.
$ErrorActionPreference = 'Stop'
$tokens = $null; $errors = $null
$path = Join-Path (Split-Path -Parent $PSScriptRoot) 'HistoryCleaner.ps1'
$ast = [System.Management.Automation.Language.Parser]::ParseFile($path,[ref]$tokens,[ref]$errors)
if ($errors.Count) { throw ($errors | Out-String) }
foreach ($name in @('Get-UiText','Get-PendingRestartHints','Show-StorageHealth','Show-BatteryHealth','Show-WindowsHealth','Show-DeviceProblems','Show-NetworkAdapters','New-MaintenanceHtml','Get-HardwareSummary','Get-MaintenanceSnapshot','Get-SnapshotSummary','Show-ConnectivityTest')) {
    $def = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq $name },$true)
    if (-not $def) { throw "Missing $name" }
    . ([scriptblock]::Create($def.Extent.Text))
}
function Assert-True($Condition,[string]$Message) { if (-not $Condition) { throw $Message } }
$source = Get-Content -LiteralPath $path -Raw
$match = [regex]::Match($source, '(?s)\$huText = @''\r?\n(.*?)\r?\n''@ \| ConvertFrom-Json')
$huText = $match.Groups[1].Value | ConvertFrom-Json
$uiLanguage = 'en'
$script:restart = $true
function Test-Path { param([string]$LiteralPath,[object]$ErrorAction) return ($script:restart -and $LiteralPath.EndsWith('RebootPending')) }
function Get-ItemProperty {
    param([string]$LiteralPath,[string]$Name,[object]$ErrorAction)
    if ($script:restart) { [pscustomobject]@{PendingFileRenameOperations=@('PRIVATE_PATH_SENTINEL')} }
    else { [pscustomobject]@{PendingFileRenameOperations=$null} }
}
function Get-PhysicalDisk { param([object]$ErrorAction) [pscustomobject]@{Size=512GB;HealthStatus='Healthy';MediaType='SSD';SerialNumber='PRIVATE_SERIAL_SENTINEL'} }
function Get-StorageReliabilityCounter { param($PhysicalDisk,[object]$ErrorAction) [pscustomobject]@{Temperature=38;PowerOnHours=1000;Wear=5;ReadErrorsUncorrected=0} }
function Get-CimInstance {
    param([string]$ClassName,[string]$Filter,[object]$ErrorAction)
    switch ($ClassName) {
        'Win32_Processor' { [pscustomobject]@{Name='Fixture CPU';NumberOfCores=4;NumberOfLogicalProcessors=8;ProcessorId='PRIVATE_CPU'} }
        'Win32_VideoController' { [pscustomobject]@{Name='Fixture GPU';DriverVersion='1.2.3';PNPDeviceID='PRIVATE_GPU'} }
        'Win32_BaseBoard' { [pscustomobject]@{Manufacturer='Fixture';Product='Board';SerialNumber='PRIVATE_BOARD'} }
        'Win32_PhysicalMemory' { [pscustomobject]@{Capacity=8GB;ConfiguredClockSpeed=3200;SerialNumber='PRIVATE_RAM'} }
        'Win32_OperatingSystem' { [pscustomobject]@{InstallDate=(Get-Date).AddDays(-100);LastBootUpTime=(Get-Date).AddHours(-6);FreePhysicalMemory=4MB} }
        'Win32_LogicalDisk' { [pscustomobject]@{FreeSpace=20GB} }
        'Win32_Battery' { [pscustomobject]@{EstimatedChargeRemaining=75;DesignCapacity=50000;FullChargeCapacity=40000;DeviceID='PRIVATE_BATTERY_SENTINEL'} }
        'SoftwareLicensingProduct' { [pscustomobject]@{LicenseStatus=1;PartialProductKey='PRIVATE_KEY_SENTINEL'} }
        'Win32_PnPEntity' { [pscustomobject]@{Name='Fixture Device';ConfigManagerErrorCode=28;PNPDeviceID='PRIVATE_PNP_SENTINEL'} }
        default { throw "Unexpected CIM query $ClassName" }
    }
}
function Get-MpComputerStatus { param([object]$ErrorAction) [pscustomobject]@{AMRunningMode='Normal';AntivirusEnabled=$true;RealTimeProtectionEnabled=$true} }
function Get-Service { param([string]$Name,[object]$ErrorAction) [pscustomobject]@{Status='Running'} }
function Get-NetAdapter { param([object]$ErrorAction) [pscustomobject]@{Name='Fixture NIC';Status='Up';LinkSpeed='1 Gbps';MacAddress='PRIVATE_MAC_SENTINEL'} }
$hints = @(Get-PendingRestartHints)
Assert-True ($hints.Count -eq 2) 'Restart hints not detected'
Assert-True ($hints -contains 'Component servicing') 'CBS hint missing'
Assert-True ($hints -contains 'Pending file operations') 'File operation hint missing'
$script:restart = $false
Assert-True (@(Get-PendingRestartHints).Count -eq 0) 'False restart indicator'
$script:restart = $true
$output = (& { Show-StorageHealth; Show-BatteryHealth; Show-WindowsHealth; Show-DeviceProblems; Show-NetworkAdapters } 6>&1 | Out-String)
foreach ($expected in @('512','Healthy','Temperature: 38','charge 75%','40000','licensed product','Restart indicators found','Fixture Device','problem code 28','Fixture NIC','1 Gbps')) {
    Assert-True ($output.Contains($expected)) "Missing diagnostic output: $expected"
}
Assert-True (-not $output.Contains('PRIVATE_')) 'Sensitive provider fields were displayed'
$uiLanguage = 'hu'
$html = New-MaintenanceHtml @('Test <script>alert(1)</script>', 'x & y')
Assert-True ($html.Contains('<html lang="hu">')) 'Hungarian HTML language not set'
Assert-True ($html.Contains('&lt;script&gt;')) 'HTML injection not escaped'
Assert-True (-not $html.Contains('<script>')) 'Unsafe script element in report'
Assert-True ($html.Contains('x &amp; y')) 'Ampersand not escaped'
Assert-True ($html.Contains('@media print')) 'Print stylesheet missing'
Assert-True (-not ($html -match 'https?://')) 'Unexpected remote dependency'
Write-Host 'PASS: hardware and Windows diagnostics, restart hints, sensitive field omission, HTML encoding and print report'

$uiLanguage = 'en'
$hardware = @(Get-HardwareSummary) -join "`n"
Assert-True ($hardware.Contains('Fixture CPU')) 'CPU model missing'
Assert-True ($hardware.Contains('Fixture GPU')) 'GPU model missing'
Assert-True ($hardware.Contains('3200')) 'RAM speed missing'
Assert-True (-not $hardware.Contains('PRIVATE_')) 'Hardware serials or IDs leaked'
$baseline = Get-MaintenanceSnapshot
Assert-True ($baseline['Free system disk GiB'] -eq 20) 'Disk baseline incorrect'
Assert-True ($baseline['Free RAM GiB'] -eq 4) 'RAM baseline incorrect'
$after = [ordered]@{'Free system disk GiB'=25}
$diff = @(Get-SnapshotSummary $baseline $after)
Assert-True ($diff[0] -match '5[.,]00') 'Disk delta missing'
Assert-True ($diff[1] -match 'Unavailable') 'Missing measurement not handled'

# Connectivity checks only execute after consent; no actual network calls.
$script:networkCalls = 0
$script:consent = $false
function Confirm-Action { param([string]$Message) return $script:consent }
function Resolve-DnsName {
    param([string]$Name,[string]$Type,[switch]$DnsOnly,[switch]$QuickTimeout,[object]$ErrorAction)
    if ($Name -ne 'www.microsoft.com') { throw 'Unexpected DNS target' }
    $script:networkCalls++
    [pscustomobject]@{Type='A'}
}
function Invoke-WebRequest {
    param([string]$Uri,[switch]$UseBasicParsing,[int]$TimeoutSec,[int]$MaximumRedirection,[object]$ErrorAction)
    if ($Uri -ne 'https://www.microsoft.com/') { throw 'Unexpected HTTPS target' }
    $script:networkCalls++
    [pscustomobject]@{StatusCode=200}
}
Show-ConnectivityTest
Assert-True ($script:networkCalls -eq 0) 'Network request without consent'
$script:consent = $true
$network = (Show-ConnectivityTest 6>&1 | Out-String)
Assert-True ($script:networkCalls -eq 2) 'Expected two mocked requests'
Assert-True ($network.Contains('HTTPS response: 200')) 'HTTPS result missing'
Write-Host 'PASS: hardware inventory privacy, aggregate baseline comparison and connectivity consent'
