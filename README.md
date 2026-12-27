# arcane-docs

A documentation theme for Hugo: [Lotus Docs](https://github.com/colinwilson/lotusdocs)
with the "Gilt on night" look of the Arcanum dashboard. It is a Hugo module that
sits on top of Lotus Docs and holds only what differs from it, so a site imports
this one module and gets both.

## What it adds to Lotus Docs

- Colours, bundled fonts (Inter and IM Fell English) and the paper texture, in
  `assets/css/arcane.css`. A site makes no font CDN request.
- Section headers in the sidebar that link to their page, and section pages
  that show their own text above cards for their child pages.
- Tags: chips on each page, a page per tag at `/tags/<tag>/`, and tags in search.
- A timeline for decision records: set `layout = "adr-list"` on the section.
- The `notice` shortcode, and the `cli` shortcode for real command output in colour.
- Images under `static/`, which Lotus Docs drops.
- Archetypes for a page and for a decision record.

## Using it in a site

In the site's `hugo.toml`:

```toml
title = 'Example Documentation'

# Take the theme's settings for anything this file leaves out.
_merge = "deep"

[module]
[[module.imports]]
path = "github.com/duplicateguid/arcane-docs"

[params.docs]
title = "Example Docs"
```

Then, in the site's directory:

```bash
hugo mod init github.com/<owner>/<repo>-docs
```

```bash
hugo mod get github.com/duplicateguid/arcane-docs
```

Commit `go.mod` and `go.sum`. Building needs Hugo extended 0.170 or later, and Go.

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
| `params.social.github` | The GitHub link in the top bar, as `owner/repo`. |
| `params.footer.copyright` | The footer line. |
| `menu.primary` | Top bar links. |

Every other Lotus Docs setting has a default in this module's [hugo.toml](hugo.toml).
A site overrides one by setting it.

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

A site moves to a newer theme with:

```bash
hugo mod get -u github.com/duplicateguid/arcane-docs
```

The Lotus Docs version is pinned in this repo's [go.mod](go.mod), so sites get
the pair that was tested together. When raising it, compare each file listed in
[NOTICE](NOTICE) with the new Lotus Docs version of that file.

## Working on the theme

```bash
task build
```

builds the example site against this checkout and fails on a warning.

```bash
task serve
```

serves it with live reload.

To try the theme in another site before releasing, add this to that site's
`go.mod` and do not commit it:

```
replace github.com/duplicateguid/arcane-docs => /path/to/arcane-docs
```

## Licence

Apache License 2.0; see [LICENSE](LICENSE). Lotus Docs is MIT licensed and the
fonts are under the SIL Open Font License; see [NOTICE](NOTICE).
