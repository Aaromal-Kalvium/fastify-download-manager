param([Parameter(Mandatory)][string]$Candidate,[Parameter(Mandatory)][string]$Folder)
$ErrorActionPreference = 'Stop'
$version = [int](Get-Content "$PSScriptRoot/preview-version.txt")
$thumb = Get-Content "$PSScriptRoot/rillfetch-signer.txt"
$cert = Get-Item "Cert:\CurrentUser\My\$thumb"
New-Item -ItemType Directory -Force $Folder | Out-Null
$file = Join-Path $Folder 'RillFetch.exe'
Copy-Item -LiteralPath $Candidate -Destination $file -Force
Set-AuthenticodeSignature -FilePath $file -Certificate $cert -HashAlgorithm SHA256 | Out-Null
if ((Get-AuthenticodeSignature $file).SignerCertificate.Thumbprint -ne $thumb) { throw 'Signing failed' }
$line = "RillFetch-Windows-x64 $version " + (Get-FileHash $file).Hash
$key = [Security.Cryptography.X509Certificates.RSACertificateExtensions]::GetRSAPrivateKey($cert)
$sig = $key.SignData([Text.Encoding]::ASCII.GetBytes($line),[Security.Cryptography.HashAlgorithmName]::SHA256,[Security.Cryptography.RSASignaturePadding]::Pkcs1)
@($line,[Convert]::ToBase64String($sig)) | Set-Content (Join-Path $Folder 'release.txt') -Encoding ascii
