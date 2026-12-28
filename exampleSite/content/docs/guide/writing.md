+++
title = "Writing"
description = "Text, lists, tables, code and notices."
icon = "edit"
weight = 110
tags = ["content", "style"]
+++

## Text

A paragraph with a [link](../commands/), `inline code` and **bold text**.

- First item
- Second item

| Setting | Default |
|---------|---------|
| `darkMode` | `true` |
| `toc` | `true` |

## Code

```go
func main() {
    fmt.Println("hello")
}
```

## Diagrams

A wide one, which scrolls sideways on a phone:

```mermaid
flowchart TD
    CLI[Command line] --> A[Read the settings]
    CLI --> B[Find the pages]
    CLI --> C[Load the theme]
    CLI --> D[Check the links]
    CLI --> E[Write the site]
    A --> F[Report]
    B --> F
    E --> F
```

A small one, which fits:

```mermaid
flowchart LR
    A[Draft] --> B[Publish]
```

## Notices

{{< notice info >}}
A notice of type `info`.
{{< /notice >}}

{{< notice warning >}}
A notice of type `warning`.
{{< /notice >}}
