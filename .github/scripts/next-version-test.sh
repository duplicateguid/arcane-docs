#!/usr/bin/env bash
# Tests next-version.sh on throwaway repositories.
set -euo pipefail

script="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/next-version.sh"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com
export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com
failed=0

# change <file> <message>: commit a change to a file.
change() {
  mkdir -p "$(dirname "$1")"
  echo "$2" >> "$1"
  git add -A
  git commit -qm "$2"
}

# new_repo [tag]: an empty repository with one commit, tagged when asked to.
new_repo() {
  cd "$(mktemp -d -p "$work")"
  git init -q -b main
  change go.mod "chore: start"
  if [ -n "${1:-}" ]; then git tag "$1"; fi
}

# expect <name> <tag>: the script exits 0 and outputs this tag.
expect() {
  local output got
  output="$(mktemp -p "$work")"
  GITHUB_OUTPUT="$output" bash "$script" > /dev/null || true
  got="$(cat "$output")"
  if [ "$got" = "tag=$2" ]; then
    echo "ok: $1"
  else
    echo "FAILED: $1: want 'tag=$2', got '${got}'"
    failed=1
  fi
}

new_repo v0.1.0; expect "nothing new" ""
new_repo v0.1.0; change README.md "feat: describe it"; expect "nothing that sites get" ""
new_repo v0.1.0; change assets/a.css "fix: a colour"; expect "a fix" v0.1.1
new_repo v0.1.0; change go.mod "chore(deps): bump lotusdocs"; expect "a dependency" v0.1.1
new_repo v0.1.0; change assets/a.css "fix: feat: not one"; expect "feat inside a subject" v0.1.1
new_repo v0.1.4; change layouts/a.html "feat(cards): add one"; expect "a feature" v0.2.0
new_repo v0.1.4; change layouts/a.html "fix!: drop one"; expect "a breaking change" v0.2.0
new_repo v1.2.3; change layouts/a.html $'fix: drop one\n\nBREAKING CHANGE: gone'; expect "a breaking footer keeps the major" v1.3.0
new_repo v0.1.0; change layouts/a.html "feat: add one"; change README.md "docs: say so"; expect "a feature before a docs commit" v0.2.0
new_repo v0.1.0; change assets/a.css "fix: one"; change README.md "feat: describe it"; expect "a feat that sites do not get" v0.1.1
new_repo v0.9.0; git tag v0.10.0; git tag vnext; change assets/a.css "fix: one"; expect "tags in version order" v0.10.1

new_repo
if bash "$script" > /dev/null; then echo "FAILED: no tag must be an error"; failed=1; else echo "ok: no tag"; fi

exit "$failed"
