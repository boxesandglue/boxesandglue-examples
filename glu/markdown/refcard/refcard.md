---
title: glu reference card
lang: en
css: refcard.css
---

# glu reference card

## Command line

| | |
| --- | --- |
| Render to `doc.pdf` | `glu doc.md` |
| Choose the output file | `-o out.pdf` |
| Write the PDF to stdout | `-o -` |
| Read from stdin | `--input-format md -` |
| Re-render on every save | `-w`, `--watch` |
| Extra stylesheet | `--css=extra.css` |
| Load packages | `--use=a,b` |
| PDF standard | `--format=PDF/UA-2` |
| Lua in a sandbox | `--safe` |
| Start without aux files | `--clean` |
| Passes for references | `--max-passes=5` |
| Fixed creation date | `--source-date-epoch=0` |
| Less output | `-q` |

## Commands

| | |
| --- | --- |
| New project from a template | `glu init [TEMPLATE] [DIR]` |
| Templates and packages | `glu list` |
| Only the packages | `glu list packages` |
| About a template, package | `glu help NAME` |
| Check the installation | `glu doctor` |
| Shell completion | `glu completion zsh` |
| Version | `glu version` |

## Frontmatter

| | |
| --- | --- |
| PDF title and author | `title:`, `author:` |
| Language, hyphenation | `lang: en` |
| Stylesheet | `css: style.css` |
| Packages | `use: [a, b]` |
| Paper | `papersize: a5` |
| PDF standard | `format: PDF/A-3b` |
| TeX math | `math: true` |
| Code colors | `highlight-style: monokai` |
| Footnotes at the end | `footnotes: end` |
| Embedded files | `attachments:` |
| Own entities | `entities:` |
| Debug overlays | `trace: boxmodel` |

## Markdown

| | |
| --- | --- |
| Class, id on a heading | `# Title {.right #top}` |
| Div with a class | `::: {.note}` … `:::` |
| Span with a class | `[text]{.mark}` |
| Footnote | `[^1]` and `[^1]: Text` |
| Definition | `Term` then `: Text` |
| Table caption | `Table: Text` |
| Strikethrough | `~~text~~` |
| Code in color | `` ```go `` |
| Any HTML | `<barcode>`, `<input>` |

## Extensions

| | |
| --- | --- |
| Switch on or off | `extensions:` |
| Quotes and dashes | `smart: true` |
| Ids on headings | `auto_identifiers: true` |
| 2<sup>10</sup> | `superscript: true` |
| H<sub>2</sub>O | `subscript: true` |

## Lua in the document

| | |
| --- | --- |
| Companion file | `doc.lua` next to `doc.md` |
| Run a block | <code>&#96;&#96;&#96;{lua}</code> |
| Show a block, not run it | <code>&#96;&#96;&#96;{!lua}</code> |
| Insert a value | <code>&#123;= expr =}</code> |
| Insert Markdown | `return "text"` in a block |
| Capture text | `startrecording()` |
| Get it back | `stoprecording()` |
| Frontmatter fields | `_frontmatter.title` |
| Data of the last run | `_aux`, `_toc` |

## Callbacks

| | |
| --- | --- |
| Register | `frontend.add_callback(event, name, fn)` |
| Before the aux file | `document_start` |
| Aux file read | `content_ready` |
| Block element built | `post_element` |
| New page | `page_init` |
| Page finished | `pre_shipout` |
| PDF written | `document_end` |

## Element in post_element

| | |
| --- | --- |
| Tag and text | `el.tag_name`, `el.text_content` |
| Size of the block | `el.width`, `el.height` |
| Each line of text | `el:lines()` |
| Picture behind it | `el:set_background(svg, dx, dy)` |

## CSS for print

| | |
| --- | --- |
| Paper and margins | `@page { size: a4 landscape }` |
| Header and footer | `@top-center`, `@bottom-right` |
| Page number | `counter(page)` |
| Page of a target | `target-counter(attr(href), page)` |
| Dot leader | `content: leader('.')` |
| Columns | `column-count: 3` |
| Line grid | `line-snap: baseline` |
| Tab stops | `-bag-tab-stops` |
| Glyph stretching | `-bag-font-expansion: 3%` |
| Box model overlay | `-bag-trace: boxmodel` |

## Debugging

| | |
| --- | --- |
| Overlays in the PDF | `--trace=hboxes,dests` |
| Markdown after Lua | `--markdown` |
| HTML for the layout | `--html` |
| Pages, passes, headings | `--manifest=m.json` |
| More in the log | `--loglevel=debug` |
