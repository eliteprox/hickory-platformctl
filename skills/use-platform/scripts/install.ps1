$ErrorActionPreference = 'Stop'
$arch = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString()
switch ($arch) {
    'X64'   { $asset = 'platformctl-windows-amd64.exe'; $sha = 'cfc0395cdf4e4df2fa0cb080b58fcea03025d1d9513f810f3d86cb36aa29cd7f' }
    'Arm64' { $asset = 'platformctl-windows-arm64.exe'; $sha = 'd4a6c584c840631dd75857927983ce6aab38467bde9e73737be58dce50750fe4' }
    default { throw "Unsupported architecture: $arch" }
}
$bin = Join-Path $env:LOCALAPPDATA 'Hickory/bin'
New-Item -ItemType Directory -Force $bin | Out-Null
$tmp = Join-Path $bin ([guid]::NewGuid().ToString() + '.tmp')
try {
    Invoke-WebRequest -UseBasicParsing "https://github.com/eliteprox/hickory-platformctl/releases/download/v0.1.0/$asset" -OutFile $tmp
    if ((Get-FileHash $tmp -Algorithm SHA256).Hash -ne $sha) { throw 'Checksum mismatch' }
    Move-Item -Force -LiteralPath $tmp -Destination (Join-Path $bin 'platformctl.exe')
} finally {
    if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp }
}
Write-Output (Join-Path $bin 'platformctl.exe')
