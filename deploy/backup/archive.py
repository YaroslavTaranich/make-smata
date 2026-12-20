"""Pack and verify a private snapshot. Never extract links or paths supplied outside the snapshot."""
import hashlib
import json
import shutil
import sys
import tarfile
from pathlib import Path

required = {"smeta.dump", "guard.dump", "payload.dump", "images.txt"}
folders = {"media", "uploads"}


def inventory(root):
    entries = {}
    for path in sorted(root.rglob("*")):
        if path.is_symlink():
            raise ValueError("Unexpected symlink")
        if path.is_dir() or path == root / "manifest.json":
            continue
        if not path.is_file():
            raise ValueError("Unexpected entry")
        digest = hashlib.sha256()
        with path.open("rb") as stream:
            for block in iter(lambda: stream.read(1024 * 1024), b""):
                digest.update(block)
        entries[path.relative_to(root).as_posix()] = digest.hexdigest()
    if not required.issubset(entries) or not all((root / d).is_dir() for d in folders):
        raise ValueError("Incomplete backup")
    return entries


def pack(root, target):
    manifest = root / "manifest.json"
    manifest.write_text(json.dumps(inventory(root), sort_keys=True))
    with tarfile.open(target, "x:gz") as archive:
        for path in sorted(root.iterdir()):
            archive.add(path, arcname=path.name)


def unpack(root, source):
    root.mkdir()
    with tarfile.open(source, "r:gz") as archive:
        for entry in archive:
            name = Path(entry.name)
            if not name.parts or ".." in name.parts or name.is_absolute():
                raise ValueError("Invalid path")
            if name.parts[0] not in folders and entry.name not in required | {"manifest.json"}:
                raise ValueError("Unknown backup component")
            path = root / name
            if entry.isdir():
                path.mkdir(parents=True, exist_ok=True)
            elif entry.isfile():
                path.parent.mkdir(parents=True, exist_ok=True)
                with archive.extractfile(entry) as src, path.open("xb") as dst:
                    shutil.copyfileobj(src, dst)
            else:
                raise ValueError("Unsupported archive entry")
    if inventory(root) != json.loads((root / "manifest.json").read_text()):
        raise ValueError("Backup checksum mismatch")


if __name__ == "__main__":
    {"pack": pack, "unpack": unpack}[sys.argv[1]](Path(sys.argv[2]), Path(sys.argv[3]))
