"""Build and activate immutable Make Smeta release directories (Python 3.9+)."""
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess as sp
import sys
import tarfile
import tempfile
import time

VERSION = r"[0-9a-f]{40}-[0-9]+-[0-9]+"
REPOSITORY = "ghcr.io/yaroslavtaranich/make-smeta-manager-private"
LEGACY_REPOSITORY = "ghcr.io/yaroslavtaranich/make-smeta-manager"
FILES = [
    "compose.production.yaml", ".env.production.example", "deploy/deploy.sh",
    "deploy/release.py", "deploy/apply-migrations.sh", "deploy/compose.shared.yaml",
    "deploy/Caddyfile", "deploy/Caddyfile.shared",
]


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def manifest(folder, image, *, installed=False):
    require(re.fullmatch(VERSION, folder.name), "Invalid release version")
    repo, _, digest = image.partition("@sha256:")
    require((repo == REPOSITORY or (installed and repo == LEGACY_REPOSITORY))
            and re.fullmatch(r"[0-9a-f]{64}", digest), "Expected Manager repository@sha256 digest")
    files = {str(p.relative_to(folder)): sha(p.read_bytes())
             for p in sorted(folder.rglob("*")) if p.is_file() and p != folder / "release.json"}
    migrations = [p for p in files if p.startswith("database/")]
    require(migrations and all(re.fullmatch(r"database/\d{3}_[a-z0-9_]+\.sql", p)
                               for p in migrations), "Invalid migration set")
    require(set(FILES) <= files.keys(), "Incomplete release")
    return dict(project="make-smeta", version=folder.name, commit=folder.name[:40],
                manager=image, api="4stage-page-leads-v1", files=files,
                schema=sha(json.dumps([(p, files[p]) for p in migrations]).encode()))


def package(version, image, output):
    require(re.fullmatch(VERSION, version), "Invalid version")
    commit = sp.check_output(["git", "rev-parse", "HEAD"], text=True).strip()
    require(commit == version[:40], "Build commit mismatch")
    output.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        folder = Path(tmp) / version
        paths = sp.check_output(["git", "ls-tree", "-r", "--name-only", commit,
                                 "database", "deploy/backup"], text=True).splitlines()
        for path in FILES + [p for p in paths if p.endswith(".sql") or p.startswith("deploy/backup/")]:
            dest = folder / path
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_bytes(sp.check_output(["git", "show", f"{commit}:{path}"]))
            if dest.suffix == ".sh":
                dest.chmod(0o755)
        data = manifest(folder, image)
        (folder / "release.json").write_text(json.dumps(data, indent=2) + "\n")
        archive = output / f"make-smeta-{version}.tar.gz"
        with tarfile.open(archive, "x:gz") as tar:
            tar.add(folder, arcname=version)
        Path(str(archive) + ".sha256").write_text(f"{sha(archive.read_bytes())}  {archive.name}\n")


class Release:
    def __init__(self, base, version, shared, *, expected=None):
        require(re.fullmatch(VERSION, version), "Invalid release pointer")
        self.folder = base / "releases" / version
        self.version = version
        raw = (self.folder / "release.json").read_bytes()
        self.checksum = sha(raw)
        # Only state-pinned current/previous may refer to the former public package.
        if expected is not None:
            require(self.checksum == expected, "Installed manifest changed")
        data = json.loads(raw)
        self.image = data["manager"]
        require(data == manifest(self.folder, self.image, installed=expected is not None), "Release checksum mismatch")
        self.sql = {Path(p).name: digest for p, digest in data["files"].items()
                    if p.startswith("database/")}
        self.schema = data["schema"]
        self.cmd = ["docker", "compose", "-p", "make-smeta", "--env-file", str(base / ".env.production"),
                    "-f", str(self.folder / "compose.production.yaml")]
        if shared:
            self.cmd.extend(["-f", str(self.folder / "deploy/compose.shared.yaml")])
        self.compose("config", "-q")

    def compose(self, *args, **kwargs):
        return sp.run([*self.cmd, *args], env=dict(os.environ, MANAGER_IMAGE=self.image),
                      check=True, **kwargs)

    def db(self, command, **kwargs):
        return self.compose("exec", "-T", "postgres", "sh", "-ec", command, **kwargs)

    def history(self):
        result = self.db('psql -XAtq -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"',
                         input=b'SELECT filename FROM public.schema_migrations ORDER BY filename COLLATE "C";',
                         stdout=sp.PIPE)
        return result.stdout.decode().splitlines()

    def check_schema(self):
        require(self.history() == sorted(self.sql), "Incompatible database migration history")

    def structure(self):
        # Recent pg_dump versions randomize the psql restriction key on each call.
        result = self.db('pg_dump -s -O -x -U "$POSTGRES_USER" -d "$POSTGRES_DB"',
                         stdout=sp.PIPE)
        return sha(b"\n".join(line for line in result.stdout.splitlines()
                              if not line.startswith((b"\\restrict ", b"\\unrestrict "))))

    def backup(self, base):
        backups = base / "backups"
        backups.mkdir(exist_ok=True)
        path = backups / time.strftime("postgres-%Y%m%dT%H%M%SZ.dump", time.gmtime())
        with path.open("xb") as stream:
            self.db('pg_dump -Fc -U "$POSTGRES_USER" -d "$POSTGRES_DB"', stdout=stream)
        with path.open("rb") as stream:
            self.db("pg_restore --list", stdin=stream, stdout=sp.DEVNULL)
        for old in backups.glob("postgres-*.dump"):
            if old.stat().st_mtime < time.time() - 14 * 86400:
                old.unlink()

    def prepare(self):
        if sp.run(["docker", "image", "inspect", self.image], stdout=sp.DEVNULL,
                  stderr=sp.DEVNULL).returncode:
            self.compose("pull", "manager")

    def start(self, service, *extra):
        self.compose("up", "-d", "--no-deps", "--wait", "--wait-timeout", "240",
                     *extra, service)

    def activate(self, expected):
        self.check_schema()
        require(self.structure() == expected, "Incompatible live database structure")
        self.start("manager", "--pull", "never")


def switch(base, action, version):
    env = (base / ".env.production").read_text().splitlines()
    shared = "SHARED_VPS=1" in env
    state = base / "state.json"
    saved = json.loads(state.read_text()) if state.exists() else {}
    current = (Release(base, saved["current"], shared, expected=saved["manifest"])
               if state.exists() else None)
    if action == "rollback":
        require(current and saved["previous"] and version == current.version,
                "Run rollback from current with previous")
        version = saved["previous"]
    target = Release(base, version, shared,
                     expected=saved["previous_manifest"] if action == "rollback" else None)
    if current:
        require(current.checksum == saved["manifest"], "Current manifest changed")
        if version == saved["previous"]:
            require(target.checksum == saved["previous_manifest"], "Previous manifest changed")
        require(saved["shared"] == shared, "Changing proxy mode requires separate maintenance")
        current.check_schema()
        if action == "rollback":
            require(current.schema == target.schema, "Incompatible rollback migrations")
        else:
            require(sorted(current.sql) == sorted(target.sql)[:len(current.sql)]
                    and current.sql.items() <= target.sql.items(), "Incompatible SQL history")
        require(current.structure() == saved["structure"], "Incompatible live database structure")
        current.compose("exec", "-T", "caddy", "caddy", "version", stdout=sp.DEVNULL)

    target.prepare()
    if current and current.version == version:
        current.activate(saved["structure"])
        return
    if action == "deploy":
        target.start("postgres", "--no-recreate")
        target.backup(base)
        target.compose("run", "--rm", "--no-deps", "migrate")
        target.check_schema()
        target.start("directus", "--force-recreate" if not current or current.schema != target.schema
                     else "--no-recreate")
        structure = target.structure()
    else:
        structure = saved["previous_structure"]
    try:
        target.activate(structure)
    except sp.CalledProcessError:
        if current and current.schema == target.schema:
            print("Activation failed. Checking last successful release", file=sys.stderr)
            current.prepare()
            current.activate(saved["structure"])
        raise

    if not current:
        target.start("caddy", "--no-recreate")
        target.compose("exec", "-T", "caddy", "caddy", "validate", "--config",
                       "/etc/caddy/Caddyfile", "--adapter", "caddyfile")
    tmp = base / ".state.tmp"
    tmp.write_text(json.dumps(dict(current=version, previous=current.version if current else None,
                                   manifest=target.checksum, previous_manifest=saved.get("manifest"),
                                   structure=structure, previous_structure=saved.get("structure"),
                                   shared=shared)) + "\n")
    tmp.replace(state)
    print(f"Active release {version}")


def main():
    os.umask(0o077)
    if len(sys.argv) == 5 and sys.argv[1] == "package":
        package(sys.argv[2], sys.argv[3], Path(sys.argv[4]))
        return
    require(len(sys.argv) == 2 and sys.argv[1] in ("deploy", "rollback"),
            "Usage: deploy.sh deploy|rollback or deploy.sh package VERSION IMAGE OUTPUT")
    folder = Path(__file__).resolve().parents[1]
    require(folder.parent.name == "releases", "Run from releases/VERSION/deploy")
    base = folder.parent.parent
    lock = base / ".deploy-lock"
    lock.mkdir()
    try:
        switch(base, sys.argv[1], folder.name)
    finally:
        lock.rmdir()


if __name__ == "__main__":
    main()
