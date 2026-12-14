# Fails unless the onnxruntime.dll in the Windows release folder carries a
# valid Authenticode signature from Microsoft. Run after `flutter build
# windows --release`; CI and the release workflow call it. See
# docs/developer/dependencies.md.
param(
    [string]$Path = 'build/windows/x64/runner/Release/onnxruntime.dll'
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path $Path)) { throw "Not found: $Path" }

$signature = Get-AuthenticodeSignature -FilePath $Path
$subject = $signature.SignerCertificate.Subject
$version = (Get-Item $Path).VersionInfo.FileVersion

if ($signature.Status -ne 'Valid') {
    throw "$Path has no valid signature: $($signature.Status) $($signature.StatusMessage)"
}
if ($subject -notmatch '(^|, )O=Microsoft Corporation(,|$)') {
    throw "$Path is signed by someone other than Microsoft: $subject"
}

Write-Host "onnxruntime.dll $version, signed by: $subject"
