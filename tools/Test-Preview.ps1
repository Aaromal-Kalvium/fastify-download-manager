param([string]$Package)
$ErrorActionPreference='Stop'
. "$PSScriptRoot/install-preview.ps1"
$public = Get-Content "$PSScriptRoot/rillfetch-public.xml" -Raw
$v = [int](Get-Content "$PSScriptRoot/preview-version.txt")
$dir = Join-Path $env:TEMP ([guid]::NewGuid().ToString())
$feed = Join-Path $dir 'updates'
New-Item -ItemType Directory $feed | Out-Null
$target = Join-Path $dir 'RillFetch-Latest.exe'
$manifest = Join-Path $feed 'release.txt'
$file = Join-Path $feed 'RillFetch.exe'
Set-Content $target 'old'
$original = (Get-FileHash $target).Hash
$lines = Get-Content "$Package/release.txt"
@($lines[0].Replace(" $v "," 999999 "),$lines[1]) | Set-Content $manifest -Encoding ascii
try { Install-Preview $target ($v-1) $public 0; throw 'accepted forged version' }
catch { if ($_.Exception.Message -ne 'Release signature rejected') { throw } }
Copy-Item "$Package/release.txt" $manifest -Force
Set-Content $file 'bad'
try { Install-Preview $target ($v-1) $public 0; throw 'accepted corrupted exe' }
catch { if ($_.Exception.Message -ne 'Package hash rejected') { throw } }
if ((Get-FileHash $target).Hash -ne $original) { throw 'changed target' }
Copy-Item "$Package/RillFetch.exe" $file -Force
Install-Preview $target ($v-1) $public 0
if ((Get-FileHash $target).Hash -ne (Get-FileHash $file).Hash) { throw 'replacement failed' }
if ((Get-FileHash "$dir/backup/*.exe").Hash -ne $original) { throw 'backup failed' }
if ((Install-Preview $target ($v+1) $public 0) -notlike 'No newer*') { throw 'downgrade accepted' }
Remove-Item -LiteralPath $file,$target
'Signature, corruption, replacement, backup and downgrade checks passed.'
