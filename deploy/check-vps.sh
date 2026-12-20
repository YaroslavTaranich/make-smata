#!/bin/sh
# Read-only inventory for a Linux host. No credentials or environment files.
set -eu

echo '== System =='
uname -sm
if [ -r /etc/os-release ]; then grep '^PRETTY_NAME=' /etc/os-release; fi
printf 'CPU: '
getconf _NPROCESSORS_ONLN
if command -v free >/dev/null; then free -h; fi
df -h / /opt

echo '== Existing listeners on HTTP/HTTPS =='
if command -v ss >/dev/null; then
  ss -lntu '( sport = :80 or sport = :443 )'
else
  echo 'ss unavailable; check listeners manually'
fi

echo '== Docker =='
if ! command -v docker >/dev/null; then
  echo 'Docker is not installed or not on PATH' >&2
  exit 1
fi
docker version --format 'Engine {{.Server.Version}}'
docker compose version
docker ps --format 'table {{.Names}}\t{{.Ports}}'
docker system df
root=$(docker info --format '{{.DockerRootDir}}')
if [ -d "$root" ]; then df -h "$root"; fi
