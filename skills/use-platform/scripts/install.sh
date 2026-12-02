#!/bin/sh
set -eu
(
  set -eu
  case "$(uname -s)/$(uname -m)" in
    Linux/x86_64) asset=platformctl-linux-amd64; sha=13cac4eaa32ed17206541758f8bfd6cbc55c6b8c0cfe46fdbee08c107189b73e ;;
    Linux/aarch64|Linux/arm64) asset=platformctl-linux-arm64; sha=e9562a97d7b93178f3b027987a17f059c2aeaff825c8c76ecb3783eae5a3b458 ;;
    Darwin/x86_64) asset=platformctl-darwin-amd64; sha=b638cfe10d04903a6f08a8ac2457dd7bfe3bcdcc88e84dbc6b06f049dc1f46a5 ;;
    Darwin/arm64) asset=platformctl-darwin-arm64; sha=2fd5f04f221c03e5d9e3c44b38984ccbc171357bd96a888aaf2af5f44e0b774f ;;
    *) echo "Unsupported platform: $(uname -sm)" >&2; exit 1 ;;
  esac
  bin="$HOME/.local/bin"
  mkdir -p "$bin"
  tmp=$(mktemp "$bin/.platformctl.XXXXXXXX")
  trap 'rm -f "$tmp"' EXIT
  curl -fsSL "https://github.com/eliteprox/hickory-platformctl/releases/download/v0.1.0/$asset" -o "$tmp"
  if command -v sha256sum >/dev/null; then actual=$(sha256sum "$tmp"); else actual=$(shasum -a 256 "$tmp"); fi
  [ "${actual%% *}" = "$sha" ] || { echo "Checksum mismatch" >&2; exit 1; }
  chmod 755 "$tmp"
  mv -f "$tmp" "$bin/platformctl"
)
printf "%s\n" "$HOME/.local/bin/platformctl"
