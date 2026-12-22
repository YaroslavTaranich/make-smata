#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
[[ $(git rev-parse HEAD) == "$GITHUB_SHA" ]]
version="$GITHUB_SHA-$GITHUB_RUN_ID-$GITHUB_RUN_ATTEMPT"
[[ $version =~ ^[0-9a-f]{40}-[0-9]+-[0-9]+$ ]]
repo=ghcr.io/yaroslavtaranich/make-smeta-manager-private
context=$(mktemp -d)
trap 'rm -rf "$context"' EXIT
git archive "$GITHUB_SHA:manager-app" Dockerfile .dockerignore package.json yarn.lock \
  tsconfig.json next.config.ts postcss.config.mjs public/.gitkeep src | tar xf - -C "$context"
args=(--platform linux/amd64 --tag "$repo:$version"
  --label "org.opencontainers.image.version=$version"
  --label "org.opencontainers.image.revision=$GITHUB_SHA"
  --label "org.opencontainers.image.source=https://github.com/YaroslavTaranich/make-smata")
case "${1:-}" in
  check) docker buildx build "${args[@]}" --load "$context" ;;
  publish)
    metadata=$(mktemp)
    trap 'rm -rf "$context"; rm -f "$metadata"' EXIT
    docker buildx build "${args[@]}" --metadata-file "$metadata" --push "$context"
    digest=$(jq -er '."containerimage.digest"' "$metadata")
    ./deploy/deploy.sh package "$version" "$repo@$digest" dist
    (cd dist && sha256sum -c "make-smeta-$version.tar.gz.sha256")
    ;;
  *) exit 2 ;;
esac
