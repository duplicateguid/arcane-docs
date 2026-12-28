# arcane-docs

A documentation theme for Hugo: [Lotus Docs](https://github.com/colinwilson/lotusdocs)
with the "Gilt on night" look of the Arcanum dashboard. It is a Hugo module that
sits on top of Lotus Docs and holds only what differs from it, so a site imports
this one module and gets both.

https://github.com/user-attachments/assets/184cc556-5057-4b2b-81a1-97bddcc79b90

## What it adds to Lotus Docs

- Colours, bundled fonts (Inter and IM Fell English) and the paper texture, in
  `assets/css/arcane.css`. A site makes no font CDN request.
- Section headers in the sidebar that link to their page, and section pages
  that show their own text above cards for their child pages.
- Tags: chips on each page, a page per tag at `/tags/<tag>/`, and tags in search.
- A timeline for decision records: set `layout = "adr-list"` on the section.
- The `notice` shortcode, and the `cli` shortcode for real command output in colour.
- Images under `static/`, which Lotus Docs drops.
- A build that fails on a broken link, anchor or image; see
  [Broken links](#broken-links).
- Tables that scroll sideways when they are wider than the page.
- Archetypes for a page and for a decision record.

## Using it in a site

In the site's `hugo.toml`:

```toml
title = 'Example Documentation'

# Take the theme's settings for anything this file leaves out.
_merge = "deep"

[module]
# Hugo fetches modules without Go's public proxy unless told to use it.
proxy = "https://proxy.golang.org,direct"
[[module.imports]]
path = "udit.ca/arcane-docs"

[params.docs]
title = "Example Docs"
```

Keep the `proxy` line. Without it Hugo asks `udit.ca` for the module directly,
and that server can answer Go's requests with `406 Not Acceptable`.

Beside it, a `go.mod` that names no dependency:

```
module docs

go 1.27.5
```

Hugo reads the import from `hugo.toml`, fetches the newest release of the theme
and, through the theme's own `go.mod`, the Lotus Docs version it was tested
with. Building needs Go and Hugo at the versions in [mise.toml](mise.toml) or
later; an older Go downloads the newer one by itself. It also needs [Dart Sass](https://gohugo.io/functions/css/sass/#dart-sass)
1.80 or later on `PATH`; an older one builds the same pages but prints a warning.

Add these to the site's `.gitignore`; Hugo rebuilds both on each build:

```
go.sum
.hugo_build.lock
```

On its first build Hugo adds one `require` line for the theme to the site's
`go.mod`. There are two ways to treat it:

- **Leave it uncommitted.** Every fresh build, CI included, takes the newest
  theme release. The file shows as modified in a local checkout.
- **Commit it.** The site stays on that theme version until the line changes,
  and the checkout stays clean. See [Upgrading](#upgrading).

`_merge = "deep"` matters: Hugo merges a module's `[params]` into a site by
default, but not its `[markup]` or `[taxonomies]`. Without the line, code blocks
get Hugo's default colours in place of the theme's, and an empty `/categories/`
feed is published.

[exampleSite](exampleSite) is a complete small site.

## Settings a site provides

| Setting | Purpose |
|---|---|
| `title` | The site's name, used in page titles. |
| `params.docs.title` | The name in the sidebar and, without a logo, in the top bar. |
| `params.docs.logo` | Optional. An image under the site's `assets/`, such as `images/logos/logo.png`. |
| `params.docs.repoURL`, `repoBranch`, `editPage` | The "edit this page" link. |
| `params.docs.repoPath` | The site's folder in the repository, for that link. Only needed when the folder is neither the repository's root nor named `docs`. |
| `params.docs.lastMod` | `true` shows "Last updated" on each page, from its `lastmod` or `date`. For the date of the last commit, also set Hugo's `enableGitInfo`. |
| `params.social.github` | The GitHub link in the top bar, as `owner/repo`. |
| `params.footer.copyright` | The footer line. |
| `menu.primary` | Top bar links. |

Every other Lotus Docs setting has a default in this module's [hugo.toml](hugo.toml).
A site overrides one by setting it.

Two settings go in a page's own front matter:

| Setting | Purpose |
|---|---|
| `wide = true` | The page uses the whole width, for a large table or an embedded app. Add `toc = false` to use the space of the table of contents too. |
| `check_anchors = false` | Links to an anchor on this page are not checked. For a page whose anchors are made by a script. |

## Broken links

A build fails on a Markdown link to a page, heading or file that does not exist,
and on a missing image. It stops at the first one. To see all of them, build once
with warnings:

```bash
HUGOxPARAMSxRENDER_HOOKSxLINKxERRORLEVEL=warning hugo
```

A link can be a content path (`writing.md`), the address the page is served at
(`../writing/`), or a file under `static/`. Links to other sites, `ref` and
`relref` shortcodes and links written as HTML are not checked by the theme.

To build in spite of broken links, set this in `hugo.toml` to `"warning"` or
`"ignore"`:

```toml
[params.render_hooks.link]
errorLevel = "warning"
```

## Changing the look in one site

- For extra CSS rules, add `assets/css/custom.css` to the site. It loads after the theme's stylesheet.
- To replace a layout, add a file at the same path under the site's `layouts/`. The site's file wins.

## Command output

The `cli` shortcode shows an HTML fragment from the site's `assets/cli/`:

```
{{</* cli "status" */>}}
```

[tools/ansi2html.py](tools/ansi2html.py) makes such a fragment from terminal
output that has colour codes:

```bash
mytool status | python3 tools/ansi2html.py > assets/cli/status.html
```

A tool that drops colour when it is not on a terminal needs to be run under
`script -qec` or with its own force-colour option.

## Upgrading

A site that committed the `require` line moves to a newer theme with:

```bash
hugo mod get -u udit.ca/arcane-docs
```

A site that did not commit it is already on the newest release.

## Versions this repo pins

| What | Where | Meaning |
|---|---|---|
| Lotus Docs and Bootstrap | [go.mod](go.mod) | The versions every site gets with a theme release. |
| Go, Hugo and Dart Sass | [mise.toml](mise.toml) | The versions the theme is built and tested with. The `go` line in each `go.mod` repeats the Go version. |
| Hugo, oldest allowed | `module.hugoVersion.min` in [hugo.toml](hugo.toml) | A site on an older Hugo fails with a clear message. Raised by hand when the theme starts to need a newer Hugo. |

Updates arrive as pull requests, weekly:

- [Dependabot](.github/dependabot.yml) raises Lotus Docs and Bootstrap in
  `go.mod`. CI builds [exampleSite](exampleSite) and
  [testdata/minimal](testdata/minimal) with the new versions.
- The [Tools update](.github/workflows/tools-update.yaml) workflow raises Go and
  Hugo when either has a newer release. It builds both sites with that Hugo first
  and states the result in the pull request.

Dart Sass is raised by hand, to the version the shared docs workflow installs.

A failed build means a file listed in [NOTICE](NOTICE) needs to follow a change
in Lotus Docs or Hugo.

## Releases

Merging into `main` releases the theme. After both test sites build, the CI
workflow tags the next version and creates its GitHub release:

- a `feat:` commit or a breaking change (`!` or `BREAKING CHANGE:`) raises the
  minor version, and any other commit the patch version;
- a change to files that sites do not get, such as this README, the workflows or
  the test sites, releases nothing.

The major version is never raised this way, because from `v2` on every site would
have to change its import path. A site gets the new version the next time it is
built.

## Working on the theme

```bash
task build
```

builds the example site and the minimal site against this checkout and fails on
a warning. `task test` checks the pages the theme writes, and that broken links
fail a build. Both use the tools in [mise.toml](mise.toml), so run `mise install`
once first.

```bash
task serve
```

serves it with live reload.

To try the theme in another site before releasing, add this to that site's
`go.mod` and do not commit it:

```
replace udit.ca/arcane-docs => /path/to/arcane-docs
```

## Licence

Apache License 2.0; see [LICENSE](LICENSE). Lotus Docs is MIT licensed and the
fonts are under the SIL Open Font License; see [NOTICE](NOTICE).
