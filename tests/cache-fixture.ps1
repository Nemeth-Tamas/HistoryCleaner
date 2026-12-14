# Tests only synthetic files in an isolated temp fixture; never invoke main menu.
$ErrorActionPreference = 'Stop'
$tokens = $null; $errors = $null
$path = Join-Path (Split-Path -Parent $PSScriptRoot) 'HistoryCleaner.ps1'
$ast = [System.Management.Automation.Language.Parser]::ParseFile($path,[ref]$tokens,[ref]$errors)
if ($errors.Count) { throw ($errors | Out-String) }
foreach ($name in @('Test-PlainPath','Get-CleanupFiles','Get-CacheTargets','Invoke-CacheCleanup','Clear-UserRecycleBin','Get-UiText','Read-UiChoice','Show-MenuText','Clear-SevenZipHistory','Show-PrinterDiagnostics')) {
    $def = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq $name },$true)
    if (-not $def) { throw "Missing function $name" }
    . ([scriptblock]::Create($def.Extent.Text))
}
function Assert-True($Condition,[string]$Message) { if (-not $Condition) { throw $Message } }
$allowCleanup = $true
$isAdmin = $false
function Confirm-Action([string]$Message) { return $allowCleanup }
function Test-AppsClosed([string[]]$Names) { return $true }
function Add-Report([string]$Label,[string]$Result) { }
$fixture = Join-Path ([IO.Path]::GetTempPath()) ('cellnet-test-' + [guid]::NewGuid())
$local = Join-Path $fixture 'local'
$root = Join-Path $local 'Temp'
$outside = Join-Path $fixture 'outside'
$link = Join-Path $root 'junction'
try {
    New-Item -ItemType Directory -Path $root,$outside -Force | Out-Null
    $old = Join-Path $root 'old.tmp'
    $young = Join-Path $root 'young.tmp'
    $sentinel = Join-Path $outside 'sentinel.txt'
    Set-Content -LiteralPath $old -Value 'old'
    Set-Content -LiteralPath $young -Value 'young'
    Set-Content -LiteralPath $sentinel -Value 'keep'
    (Get-Item -LiteralPath $old).LastWriteTimeUtc = [datetime]::UtcNow.AddDays(-10)
    (Get-Item -LiteralPath $sentinel).LastWriteTimeUtc = [datetime]::UtcNow.AddDays(-10)
    New-Item -ItemType Junction -Path $link -Target $outside | Out-Null
    Assert-True (Test-PlainPath $root) 'Plain root rejected'
    Assert-True (-not (Test-PlainPath $link)) 'Junction accepted'
    Assert-True (-not (Test-PlainPath (Join-Path $link 'sentinel.txt'))) 'Junction ancestor accepted'
    Assert-True (-not (Test-PlainPath ([IO.Path]::GetPathRoot($root)))) 'Drive root accepted'
    $files = @(Get-CleanupFiles $root ([datetime]::UtcNow.AddDays(-7)))
    Assert-True ($files.Count -eq 1 -and $files[0].Name -eq 'old.tmp') 'Age or reparse exclusion failed'
    $profile = Join-Path $local 'Google\Chrome\User Data\Default'
    $cache = Join-Path $profile 'Cache'
    New-Item -ItemType Directory -Path $cache -Force | Out-Null
    $cacheFile = Join-Path $cache 'data_0'
    $history = Join-Path $profile 'History'
    $cookies = Join-Path $profile 'Cookies'
    Set-Content -LiteralPath $cacheFile -Value 'cache'
    Set-Content -LiteralPath $history -Value 'history'
    Set-Content -LiteralPath $cookies -Value 'cookies'
    $gpu = Join-Path $local 'NVIDIA\DXCache'
    New-Item -ItemType Directory -Path $gpu -Force | Out-Null
    $gpuOld = Join-Path $gpu 'old.bin'
    $gpuNew = Join-Path $gpu 'new.bin'
    Set-Content -LiteralPath $gpuOld -Value 'old'
    Set-Content -LiteralPath $gpuNew -Value 'new'
    (Get-Item -LiteralPath $gpuOld).LastWriteTimeUtc = [datetime]::UtcNow.AddDays(-10)
    $intel = Join-Path $local 'Intel\ShaderCache'
    New-Item -ItemType Directory -Path $intel -Force | Out-Null
    $intelOld = Join-Path $intel 'old.bin'
    $intelNew = Join-Path $intel 'new.bin'
    Set-Content -LiteralPath $intelOld -Value 'old'
    Set-Content -LiteralPath $intelNew -Value 'new'
    (Get-Item -LiteralPath $intelOld).LastWriteTimeUtc = [datetime]::UtcNow.AddDays(-10)
    $brave = Join-Path $local 'BraveSoftware\Brave-Browser\User Data\Profile 2'
    $braveCache = Join-Path $brave 'Cache'
    New-Item -ItemType Directory -Path $braveCache -Force | Out-Null
    $braveFile = Join-Path $braveCache 'data_0'
    $braveHistory = Join-Path $brave 'History'
    Set-Content -LiteralPath $braveFile -Value 'cache'
    Set-Content -LiteralPath $braveHistory -Value 'keep history'
    Invoke-CacheCleanup -ScanOnly
    Assert-True (Test-Path -LiteralPath $old) 'Scan deleted a temp file'
    Assert-True (Test-Path -LiteralPath $cacheFile) 'Scan deleted a cache file'
    Assert-True (Test-Path -LiteralPath $braveFile) 'Scan deleted Brave cache'
    $allowCleanup = $false
    Invoke-CacheCleanup 'Browsers'
    Assert-True (Test-Path -LiteralPath $cacheFile) 'Declined cleanup deleted cache'
    $allowCleanup = $true
    $isAdmin = $true
    Invoke-CacheCleanup 'Browsers'
    Assert-True (Test-Path -LiteralPath $cacheFile) 'Elevated session deleted user cache'
    $isAdmin = $false
    Invoke-CacheCleanup 'Browsers'
    Assert-True (-not (Test-Path -LiteralPath $cacheFile)) 'Browser cache not removed'
    Assert-True (-not (Test-Path -LiteralPath $braveFile)) 'Brave profile cache not removed'
    Assert-True (Test-Path -LiteralPath $braveHistory) 'Brave history touched'
    Assert-True (Test-Path -LiteralPath $old) 'Browser cleanup removed temp file'
    Assert-True (Test-Path -LiteralPath $history) 'Browser history touched'
    Assert-True (Test-Path -LiteralPath $cookies) 'Browser cookies touched'
    Invoke-CacheCleanup 'Standard'
    Assert-True (-not (Test-Path -LiteralPath $old)) 'Old temp file not removed'
    Assert-True (Test-Path -LiteralPath $young) 'Recent temp file removed'
    Assert-True (Test-Path -LiteralPath $sentinel) 'Junction target touched'
    Assert-True (Test-Path -LiteralPath $gpuOld) 'Standard cleanup removed optional GPU cache'
    Assert-True (Test-Path -LiteralPath $intelOld) 'Standard cleanup removed optional Intel cache'
    Invoke-CacheCleanup 'GPU'
    Assert-True (-not (Test-Path -LiteralPath $gpuOld)) 'Old GPU cache not removed'
    Assert-True (Test-Path -LiteralPath $gpuNew) 'Recent GPU cache removed'
    Assert-True (-not (Test-Path -LiteralPath $intelOld)) 'Old Intel cache not removed'
    Assert-True (Test-Path -LiteralPath $intelNew) 'Recent Intel cache removed'
    Write-Host 'PASS: scan, selective deletion, age limit, browser data preservation, junction protection, confirmation, elevation guard, optional GPU cache'
} finally {
    # Delete the junction itself without following it before fixture teardown.
    if (Test-Path -LiteralPath $link) { & cmd.exe /d /c rmdir $link; if ($LASTEXITCODE -ne 0) { throw 'Fixture junction cleanup failed' } }
    if (Test-Path -LiteralPath $fixture) { Remove-Item -LiteralPath $fixture -Recurse -Force }
}

# Recycle Bin checks are mocked; never invoke the real cmdlet.
$uiLanguage = 'en'
$script:binCalls = 0
$script:typedResponse = 'no'
function Clear-RecycleBin {
    [CmdletBinding(SupportsShouldProcess=$true)]
    param()
    $script:binCalls++
}
function Read-Host { param([string]$Prompt) return $script:typedResponse }
$isAdmin = $false
Clear-UserRecycleBin
Assert-True ($script:binCalls -eq 0) 'Recycle Bin cleared without typed authorization'
$script:typedResponse = 'empty'
Clear-UserRecycleBin
Assert-True ($script:binCalls -eq 0) 'Recycle Bin accepted lowercase authorization'
$script:typedResponse = 'EMPTY'
$isAdmin = $true
Clear-UserRecycleBin
Assert-True ($script:binCalls -eq 0) 'Recycle Bin cleared in elevated session'
$isAdmin = $false
Clear-UserRecycleBin
Assert-True ($script:binCalls -eq 1) 'Recycle Bin mock did not receive authorized call'
Write-Host 'PASS: Recycle Bin confirmation and elevation guard (mock only)'

# Verify language dictionary is valid ASCII-escaped JSON and menu labels resolve.
$source = Get-Content -LiteralPath $path -Raw
$match = [regex]::Match($source, '(?s)\$huText = @''\r?\n(.*?)\r?\n''@ \| ConvertFrom-Json')
Assert-True $match.Success 'Language dictionary not found'
$huText = $match.Groups[1].Value | ConvertFrom-Json
$uiLanguage = 'hu'
Assert-True ((Get-UiText 'Privacy and history') -eq ('Adatv' + [char]0xE9 + 'delem ' + [char]0xE9 + 's el' + [char]0x151 + 'zm' + [char]0xE9 + 'nyek')) 'Hungarian text incorrect'
Assert-True ((Get-UiText 'Type EMPTY to explicitly authorize permanent deletion') -like '*EMPTY*') 'Typed authorization translated incorrectly'
Assert-True ((Get-UiText 'unknown string') -eq 'unknown string') 'English fallback failed'
$uiLanguage = 'en'
Assert-True ((Get-UiText 'Privacy and history') -eq 'Privacy and history') 'English toggle failed'
Write-Host 'PASS: language dictionary, Unicode, English fallback and typed authorization wording'
$languageParam = $ast.ParamBlock.Parameters | Where-Object { $_.Name.VariablePath.UserPath -eq 'Language' }
Assert-True ($languageParam.DefaultValue.Value -eq 'hu') 'Default language must be Hungarian'
$def = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq 'Confirm-Action' },$true)
. ([scriptblock]::Create($def.Extent.Text))
$uiLanguage = 'hu'
$script:typedResponse = 'i'
Assert-True (Confirm-Action 'Remove local Office recent lists and pins?') 'Hungarian confirmation rejected'
$script:typedResponse = 'n'
Assert-True (-not (Confirm-Action 'Remove local Office recent lists and pins?')) 'Negative confirmation accepted'
$uiLanguage = 'en'
$script:typedResponse = 'i'
Assert-True (-not (Confirm-Action 'Remove local Office recent lists and pins?')) 'English accepted Hungarian confirmation'
$script:typedResponse = 'y'
Assert-True (Confirm-Action 'Remove local Office recent lists and pins?') 'English confirmation rejected'
Write-Host 'PASS: Hungarian default and real confirmation function with mocked input'

# 7-Zip registry operations mocked; no real registry reads or writes.
$script:removedValues = New-Object 'System.Collections.Generic.List[string]'
function Test-Path { param([string]$LiteralPath) return $true }
function Get-Item {
    param([string]$LiteralPath)
    $mockKey = [pscustomobject]@{}
    $mockKey | Add-Member -MemberType ScriptMethod -Name GetValueNames -Value { @('FolderHistory','CopyHistory','PanelPath0','Favorites','OtherSettings') }
    return $mockKey
}
function Remove-ItemProperty {
    param([string]$LiteralPath,[string]$Name,[object]$ErrorAction)
    if ($LiteralPath -ne 'HKCU:\Software\7-Zip\FM') { throw 'Unexpected registry path' }
    $script:removedValues.Add($Name)
}
Assert-True (Clear-SevenZipHistory) '7-Zip history mock failed'
Assert-True ($script:removedValues.Count -eq 2) 'Unexpected count of removed values'
Assert-True ($script:removedValues -contains 'FolderHistory' -and $script:removedValues -contains 'CopyHistory') 'Incorrect history values'
Write-Host 'PASS: 7-Zip cleanup limits registry operations to folder and copy history (mock only)'

# Read-only printer diagnostics mock. No real print queues or services accessed.
function Get-Service { param([string]$Name,[object]$ErrorAction) [pscustomobject]@{Status='Running'} }
function Get-Printer { param([object]$ErrorAction) [pscustomobject]@{Name='Fixture Printer';PrinterStatus='Normal'} }
function Get-PrintJob {
    param([string]$PrinterName,[object]$ErrorAction)
    Assert-True ($PrinterName -eq 'Fixture Printer') 'Unexpected printer name'
    [pscustomobject]@{DocumentName='PRIVATE_TEST_JOB';UserName='PRIVATE_TEST_OWNER'}
}
$uiLanguage = 'en'
$lines = (Show-PrinterDiagnostics 6>&1 | Out-String)
Assert-True ($lines -match 'Fixture Printer') 'Printer not displayed'
Assert-True ($lines -match 'Pending jobs: 1') 'Queue count incorrect'
Assert-True ($lines -notmatch 'PRIVATE_TEST_') 'Print job personal data displayed'
Write-Host 'PASS: read-only printer diagnostics and job privacy'
