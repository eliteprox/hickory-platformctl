"""Build all native clients from a Hickory source checkout and optionally publish them."""
import argparse
import hashlib
import os
from pathlib import Path
import re
import subprocess
import tempfile


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("version")
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--publish", action="store_true")
    parser.add_argument("--notes-file", type=Path)
    args = parser.parse_args()
    if not re.fullmatch(r"v\d+\.\d+\.\d+", args.version):
        parser.error("supply a stable tag such as v0.1.1")
    if args.publish and not args.notes_file:
        parser.error("--publish requires --notes-file")
    source = args.source.resolve()
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    go = os.environ.get("PLATFORMCTL_GO", "go")
    flags = "-s -w -X main.version=" + args.version
    with tempfile.TemporaryDirectory() as tmp:
        native = Path(tmp) / ("platformctl.exe" if os.name == "nt" else "platformctl")
        subprocess.run([go, "test", "./cmd/platformctl"], cwd=source, check=True)
        subprocess.run([go, "build", "-trimpath", "-buildvcs=false", "-ldflags", flags,
                        "-o", str(native), "./cmd/platformctl"], cwd=source, check=True)
        version = subprocess.check_output([str(native), "--version"], text=True).strip()
        if version != args.version:
            raise ValueError("client version does not match release tag")
    assets = []
    sums = []
    for system in ("linux", "darwin", "windows"):
        for arch in ("amd64", "arm64"):
            filename = f"platformctl-{system}-{arch}" + (".exe" if system == "windows" else "")
            path = output / filename
            env = dict(os.environ, GOOS=system, GOARCH=arch, CGO_ENABLED="0")
            subprocess.run([go, "build", "-buildvcs=false", "-trimpath", "-ldflags", flags,
                            "-o", str(path), "./cmd/platformctl"], cwd=source, env=env, check=True)
            assets.append(str(path))
            sums.append(hashlib.sha256(path.read_bytes()).hexdigest() + "  " + filename)
    manifest = output / "SHA256SUMS"
    manifest.write_bytes(("\n".join(sums) + "\n").encode("ascii"))
    if args.publish:
        repo = "eliteprox/hickory-platformctl"
        # A failed upload leaves a draft; latest always has the complete set.
        subprocess.run(["gh", "release", "create", args.version, *assets, str(manifest),
                        "--repo", repo, "--draft", "--target", "main", "--title", "platformctl " + args.version,
                        "--notes-file", str(args.notes_file)], check=True)
        subprocess.run(["gh", "release", "edit", args.version, "--repo", repo,
                        "--draft=false", "--latest"], check=True)


if __name__ == "__main__":
    main()
