#!/usr/bin/env bash
# next-version.sh: work out the version to release from the commits since the
# newest vX.Y.Z tag, and write `tag` to GITHUB_OUTPUT. The tag is empty when no
# commit changed a file that sites get from the theme.
#
# A `feat` or a breaking change raises the minor version, anything else the
# patch. The major version is never raised here: from v2 on a Go module needs
# the major version in its path, so every site's import would have to change.
set -euo pipefail

# What a site gets from the module. The rest of the repository is for working on
# the theme.
readonly SHIPPED=(archetypes assets content layouts static go.mod hugo.toml)

emit() {
  echo "Next release: ${1:-none}"
  if [ -n "${GITHUB_OUTPUT:-}" ]; then echo "tag=$1" >> "$GITHUB_OUTPUT"; fi
}

tags="$(git tag --merged HEAD --sort=-v:refname)"
previous="$(grep -Em1 '^v[0-9]+\.[0-9]+\.[0-9]+$' <<< "$tags" || true)"
if [ -z "$previous" ]; then
  echo "::error::no vX.Y.Z tag is reachable from HEAD; was the history fetched?"
  exit 1
fi

if [ -z "$(git log --format=%h "${previous}..HEAD" -- "${SHIPPED[@]}")" ]; then
  emit ""
  exit 0
fi

subjects="$(git log --no-merges --format=%s "${previous}..HEAD" -- "${SHIPPED[@]}")"
bodies="$(git log --no-merges --format=%b "${previous}..HEAD" -- "${SHIPPED[@]}")"
IFS=. read -r major minor patch <<< "${previous#v}"
if grep -Eq '^(feat(\([^)]*\))?|[a-z]+(\([^)]*\))?!): ' <<< "$subjects" ||
  grep -Eq '^BREAKING[ -]CHANGE: ' <<< "$bodies"; then
  emit "v${major}.$((minor + 1)).0"
else
  emit "v${major}.${minor}.$((patch + 1))"
fi
