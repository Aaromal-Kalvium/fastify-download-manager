function Install-Preview($target, [int]$current, $publicKey, [int]$appPid) {
    $ErrorActionPreference = 'Stop'
    $dir = Split-Path -Parent $target
    $feed = Join-Path $dir 'updates'
    $manifest = Join-Path $feed 'release.txt'
    if (!(Test-Path -LiteralPath $manifest)) { return 'No local release found. Put the signed RillFetch package in the updates folder beside the app.' }
    if ((Get-Item -LiteralPath $manifest).Length -gt 2048) { throw 'Invalid release file' }
    $lines = [IO.File]::ReadAllLines($manifest)
    if ($lines.Count -ne 2 -or $lines[0] -cnotmatch '^RillFetch-Windows-x64 ([1-9][0-9]{0,7}) ([A-F0-9]{64})$') { throw 'Invalid release file' }
    $version = [int]$Matches[1]
    $hash = $Matches[2]
    $rsa = [Security.Cryptography.RSA]::Create()
    $rsa.FromXmlString($publicKey)
    if (!$rsa.VerifyData([Text.Encoding]::ASCII.GetBytes($lines[0]),[Convert]::FromBase64String($lines[1]),[Security.Cryptography.HashAlgorithmName]::SHA256,[Security.Cryptography.RSASignaturePadding]::Pkcs1)) { throw 'Release signature rejected' }
    if ($version -le $current) { return "No newer local preview. Installed preview $current." }
    $original = (Get-FileHash -LiteralPath $target).Hash
    $id = [guid]::NewGuid().ToString()
    $stage = Join-Path $dir "$id.tmp"
    $backup = Join-Path $dir "backup\Preview-$current-$id.exe"
    try {
        [IO.File]::Copy((Join-Path $feed 'RillFetch.exe'), $stage)
        if ((Get-FileHash -LiteralPath $stage).Hash -ne $hash) { throw 'Package hash rejected' }
        if ($appPid) {
            $app = Get-Process -Id $appPid -ErrorAction Stop
            $choice = [Windows.Forms.MessageBox]::Show("Install verified Preview $version? If you choose Yes, finish or pause downloads and exit RillFetch from the tray within 10 minutes.",'RillFetch updates','YesNo')
            if ($choice -ne 'Yes') { return }
            if (!$app.WaitForExit(600000)) { throw 'RillFetch is still running. Update cancelled.' }
        }
        [IO.Directory]::CreateDirectory((Split-Path -Parent $backup)) | Out-Null
        if ((Get-FileHash -LiteralPath $target).Hash -ne $original -or (Get-FileHash -LiteralPath $stage).Hash -ne $hash) { throw 'Files changed during update' }
        [IO.File]::Replace($stage,$target,$backup)
        try {
            if ((Get-FileHash -LiteralPath $target).Hash -ne $hash) { throw 'Installed file verification failed' }
        } catch {
            [IO.File]::Replace($backup,$target,$stage)
            throw
        }
        return "Preview $version installed. Reopen RillFetch. Previous executable saved in backup."
    } finally {
        if ([IO.File]::Exists($stage)) { [IO.File]::Delete($stage) }
    }
}
