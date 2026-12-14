#!/bin/sh
set -eu

if [ "$#" -ne 1 ]; then
    printf 'Usage: %s <major.minor.patch>\nExample: %s 1.0.7\n' "$0" "$0" >&2
    exit 2
fi

VERSION=$1
TAG="v$VERSION"
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
cd "$ROOT_DIR"

if [ "$(git branch --show-current)" != "main" ]; then
    printf 'Release from the main branch. No files or tags were changed.\n' >&2
    exit 1
fi
if [ -n "$(git status --porcelain --untracked-files=normal)" ]; then
    printf 'Commit or discard all worktree changes before releasing. No files or tags were changed.\n' >&2
    exit 1
fi
if ! git remote get-url origin >/dev/null 2>&1; then
    printf 'Git remote "origin" is required to publish a release.\n' >&2
    exit 1
fi
if git show-ref --verify --quiet "refs/tags/$TAG"; then
    printf 'Tag %s already exists locally.\n' "$TAG" >&2
    exit 1
fi
if ! remote_tag=$(git ls-remote --tags origin "refs/tags/$TAG"); then
    printf 'Could not check tags on origin; verify network access and try again.\n' >&2
    exit 1
fi
if [ -n "$remote_tag" ]; then
    printf 'Tag %s already exists on origin.\n' "$TAG" >&2
    exit 1
fi

node - "$VERSION" <<'NODE'
const fs = require('node:fs');

const version = process.argv[2];
if (!/^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)$/.test(version)) {
  throw new Error('Version must be major.minor.patch, for example 1.0.7.');
}

const current = require('./package.json').version.split('.').map(Number);
const target = version.split('.').map(Number);
const comparison = target.findIndex((part, index) => part !== current[index]);
if (comparison < 0 || target[comparison] <= current[comparison]) {
  throw new Error(`Target ${version} must be newer than package version ${current.join('.')}.`);
}

const lock = JSON.parse(fs.readFileSync('package-lock.json', 'utf8'));
if (!lock.packages?.['']) throw new Error('package-lock.json is missing its root package entry.');
NODE

npm version "$VERSION" --no-git-tag-version
git add package.json package-lock.json
git commit \
    -m "chore(desktop): release $TAG" \
    -m "Co-authored-by: Copilot <223556219+Copilot@users.noreply.github.com>"
git tag -a "$TAG" -m "Desktop release $TAG"
git push origin main
git push origin "refs/tags/$TAG"

printf '\nPushed %s. The Desktop release workflow will build and publish Linux and Windows packages.\n' "$TAG"
