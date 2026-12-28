# Screenshot a localhost URL with the installed Chrome (headless, throwaway profile).
# Usage: powershell -ExecutionPolicy Bypass -File screenshot.ps1 http://localhost:3000 [label] [-Width 1365] [-Height 3376]
param(
  [Parameter(Mandatory)][string]$Url,
  [string]$Label,
  [int]$Width = 1365,
  [int]$Height = 3376
)
$chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
if (-not (Test-Path $chrome)) { throw "Chrome not found at $chrome" }

$dir = Join-Path $PSScriptRoot 'temporary screenshots'
New-Item -ItemType Directory -Force $dir | Out-Null
$last = Get-ChildItem $dir -Filter 'screenshot-*.png' |
  ForEach-Object { if ($_.Name -match '^screenshot-(\d+)') { [int]$Matches[1] } } |
  Measure-Object -Maximum
$name = "screenshot-$([int]$last.Maximum + 1)"
if ($Label) { $name += "-$Label" }
$file = Join-Path $dir "$name.png"

$userData = Join-Path $env:TEMP "localhost-screenshot-profile"
$chromeArgs = @(
  '--headless=new', '--disable-gpu', '--hide-scrollbars', '--no-first-run',
  "--user-data-dir=`"$userData`"", "--window-size=$Width,$Height",
  '--virtual-time-budget=8000', "--screenshot=`"$file`"", "`"$Url`""
)
Start-Process $chrome -ArgumentList $chromeArgs -Wait -WindowStyle Hidden
if (-not (Test-Path $file)) { throw "Chrome did not produce $file" }
Write-Output $file
