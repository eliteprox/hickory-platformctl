#!/bin/sh
set -eu

case "$(uname -s)/$(uname -m)" in
  Linux/x86_64) asset=platformctl-linux-amd64 ;;
  Linux/aarch64|Linux/arm64) asset=platformctl-linux-arm64 ;;
  Darwin/x86_64) asset=platformctl-darwin-amd64 ;;
  Darwin/arm64) asset=platformctl-darwin-arm64 ;;
  *) echo "Unsupported platform: $(uname -sm)" >&2; exit 1 ;;
esac

repo=https://github.com/eliteprox/hickory-platformctl
tag=${PLATFORMCTL_VERSION:-}
if [ -z "$tag" ]; then
  url=$(curl -fsSLI --retry 2 -o /dev/null -w '%{url_effective}' "$repo/releases/latest")
  tag=${url##*/}
fi
printf '%s\n' "$tag" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+$' || { echo "Invalid release tag" >&2; exit 1; }
base="$repo/releases/download/$tag"
bin="$HOME/.local/bin"
mkdir -p "$bin"
tmp=$(mktemp -d "$bin/.platformctl.XXXXXXXX")
trap 'rm -f "$tmp/SHA256SUMS" "$tmp/client"; rmdir "$tmp"' EXIT
curl -fsSL --retry 2 "$base/SHA256SUMS" -o "$tmp/SHA256SUMS"
expected=$(awk -v name="$asset" '$2 == name {print $1}' "$tmp/SHA256SUMS")
[ "${#expected}" -eq 64 ] && printf '%s\n' "$expected" | grep -Eq '^[a-f0-9]{64}$' || { echo "Invalid release checksum" >&2; exit 1; }
hash() {
  if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi
}
if [ -x "$bin/platformctl" ]; then
  current=$(hash "$bin/platformctl")
  if [ "${current%% *}" = "$expected" ]; then printf '%s\n' "$bin/platformctl"; exit 0; fi
fi
curl -fsSL --retry 2 "$base/$asset" -o "$tmp/client"
actual=$(hash "$tmp/client")
[ "${actual%% *}" = "$expected" ] || { echo "Checksum mismatch" >&2; exit 1; }
chmod 755 "$tmp/client"
mv -f "$tmp/client" "$bin/platformctl"
printf '%s\n' "$bin/platformctl"
