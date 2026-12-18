#!/usr/bin/env bash
# No registry or Docker daemon required. Use committed files only.
set -euo pipefail
cd "$(dirname "$0")/.."
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
commit=$(git rev-parse HEAD)
version="$commit-1-1"
repo=ghcr.io/local/make-smeta-manager
image="$repo@sha256:$(printf '%064d' 1)"
if ./deploy/deploy.sh package "$version" "$repo:$commit" "$out"; then exit 1; fi
./deploy/deploy.sh package "$version" "$image" "$out"
cd "$out"
shasum -a 256 -c "make-smeta-$version.tar.gz.sha256"
mkdir releases
tar -xzf "make-smeta-$version.tar.gz" -C releases
cd "releases/$version"
test ! -e .env.production
export MANAGER_IMAGE="$repo:latest"
export FOURSTAGE_INTEGRATION_TOKEN=test MANAGER_BASIC_AUTH_HASH=test
python3 -B - "$image" <<'PY'
from pathlib import Path
import json
import shutil
import subprocess
from unittest.mock import patch
import sys
from deploy.release import Release, manifest, switch

folder = Path.cwd()
base = folder.parent.parent
shutil.copy(".env.production.example", base / ".env.production")
for shared in (False, True):
    release = Release(base, folder.name, shared)
    images = release.compose("config", "--images", capture_output=True, text=True).stdout.splitlines()
    assert sys.argv[1] in images and not any(":latest" in image for image in images)

# Simulate an unsuccessful Manager health check without contacting an engine.
other = folder.with_name(folder.name[:-1] + "2")
shutil.copytree(folder, other)
(other / "release.json").write_text(json.dumps(manifest(other, sys.argv[1][:-1] + "2")))
starts = []
def start(release, service, *args):
    if service == "manager":
        starts.append(release.version)
        if release.version == other.name:
            raise subprocess.CalledProcessError(1, "health")

with patch.object(Release, "compose"), patch.object(Release, "prepare"), \
     patch.object(Release, "backup"), patch.object(Release, "structure", return_value="same"), \
     patch.object(Release, "history", return_value=sorted(release.sql)), patch.object(Release, "start", start):
    switch(base, "deploy", folder.name)
    state = (base / "state.json").read_bytes()
    try:
        switch(base, "deploy", other.name)
    except subprocess.CalledProcessError:
        assert starts == [folder.name, other.name, folder.name]
        assert state == (base / "state.json").read_bytes()
    else:
        raise AssertionError("Failed release reported success")

Path("deploy/Caddyfile").write_text("changed")
try:
    Release(base, folder.name, False)
except SystemExit as exc:
    assert str(exc) == "Release checksum mismatch"
else:
    raise AssertionError("Modified configuration accepted")
PY
