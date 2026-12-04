$ErrorActionPreference = 'Stop'
$arch = [Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString()
switch ($arch) {
    'X64'   { $asset = 'platformctl-windows-amd64.exe' }
    'Arm64' { $asset = 'platformctl-windows-arm64.exe' }
    default { throw "Unsupported architecture: $arch" }
}
$tag = $env:PLATFORMCTL_VERSION
if (-not $tag) {
    $tag = (Invoke-RestMethod 'https://api.github.com/repos/eliteprox/hickory-platformctl/releases/latest').tag_name
}
if ($tag -notmatch '^v[0-9]+\.[0-9]+\.[0-9]+$') { throw 'Invalid release tag' }
$base = "https://github.com/eliteprox/hickory-platformctl/releases/download/$tag"
$manifest = (Invoke-WebRequest -UseBasicParsing "$base/SHA256SUMS").Content
if ($manifest -is [byte[]]) { $manifest = [Text.Encoding]::UTF8.GetString($manifest) }
$pattern = '(?m)^([a-f0-9]{64})\s+' + [regex]::Escape($asset) + '\r?$'
$entries = [regex]::Matches($manifest, $pattern)
if ($entries.Count -ne 1) { throw 'Missing or ambiguous release checksum' }
$expected = $entries[0].Groups[1].Value
$bin = Join-Path $env:LOCALAPPDATA 'Hickory/bin'
New-Item -ItemType Directory -Force $bin | Out-Null
$target = Join-Path $bin 'platformctl.exe'
if ((Test-Path -LiteralPath $target) -and (Get-FileHash -LiteralPath $target).Hash -eq $expected) {
    Write-Output $target
    return
}
$tmp = Join-Path $bin ([guid]::NewGuid().ToString() + '.tmp')
try {
    Invoke-WebRequest -UseBasicParsing "$base/$asset" -OutFile $tmp
    if ((Get-FileHash -LiteralPath $tmp).Hash -ne $expected) { throw 'Checksum mismatch' }
    if (Test-Path -LiteralPath $target) {
        [IO.File]::Replace($tmp, $target, ($tmp + '.prev'))
        Remove-Item -LiteralPath ($tmp + '.prev')
    } else { [IO.File]::Move($tmp, $target) }
} finally {
    if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp }
}
Write-Output $target
