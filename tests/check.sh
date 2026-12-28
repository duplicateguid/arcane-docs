#!/usr/bin/env bash
# Checks what a passing build does not show: the links and lists the theme
# writes, and that a broken link or image is caught. Run it with `task test`.
set -euo pipefail
cd "$(dirname "$0")/.."

out="$(mktemp -d)"
trap 'rm -rf "$out"' EXIT
failed=0

# expect <what> <text> <file>
expect() {
  if grep -Fq -- "$2" "$3"; then
    echo "ok    $1"
  else
    echo "FAIL  $1: no '$2' in ${3#"$out"/}"
    failed=1
  fi
}

HUGO_PARAMS_DOCS_REPOPATH=site hugo --quiet --panicOnWarning --source exampleSite --baseURL /base/ --destination "$out/site"
page="$out/site/docs/guide/reference/index.html"
expect "edit link includes the site's folder" "https://github.com/example/example/blob/main/site/content/docs/guide/reference.md" "$page"
expect "a section page has an edit link" "blob/main/site/content/docs/guide/_index.md" "$out/site/docs/guide/index.html"
expect "a wide page is marked" "docs-content docs-wide" "$page"
expect "a table scrolls by itself" 'class="table-scroll"' "$page"
expect "the menu links to the docs' own page" "Overview" "$page"
expect "a link written as an address is resolved" 'href="/base/docs/guide/writing/#diagrams"' "$page"
expect "a tag page lists a docs page" "/base/docs/guide/reference/" "$out/site/tags/style/index.html"
expect "a tag page lists a page outside the docs" "/base/blog/first-post/" "$out/site/tags/style/index.html"

if hugo --quiet --source testdata/broken --destination "$out/broken" >/dev/null 2>&1; then
  echo "FAIL  a site with broken links builds"
  failed=1
else
  echo "ok    a site with broken links does not build"
fi
# A failing build stops at its first broken link; as warnings all of them show.
log="$out/broken.log"
HUGOxPARAMSxRENDER_HOOKSxLINKxERRORLEVEL=warning hugo --source testdata/broken --destination "$out/broken" >"$log" 2>&1
expect "a missing page is named" 'Broken link "../missing-page/"' "$log"
expect "a missing heading is named" 'Broken link "#missing-heading"' "$log"
expect "a missing image is named" 'Missing image "/missing-image.png"' "$log"

exit "$failed"
