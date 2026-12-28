+++
title = "Reference"
description = "A wide page: a table with many columns and a mind map."
icon = "table_chart"
weight = 120
wide = true
tags = ["style"]
+++

## 1. A wide table

This heading starts with a digit. `wide = true` in the front matter lets the page
use the whole width, and on a phone the table scrolls by itself.

| Setting | Type | Default | Environment variable | Description |
|---------|:----:|---------|----------------------|-------------|
| `output.directory` | string | `./public` | `EXAMPLE_OUTPUT_DIRECTORY` | Where the site is written |
| `output.clean` | bool | `false` | `EXAMPLE_OUTPUT_CLEAN` | Empties the directory first |

## 2. A mind map

It keeps its own colours in light and dark mode, and on a phone it opens on its middle.

```mermaid
mindmap
  root((example))
    build
      pages
      styles
      search index
    check
      links
      images
    publish
      upload
      release notes
    configure
      theme
      menu
      languages
```

Back to [Writing](../writing/#diagrams).
