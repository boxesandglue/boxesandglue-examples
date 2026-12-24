# Reference card

A one page reference card for glu, in three columns on A4 landscape.
The content is plain Markdown: a heading and a two column pipe table
per topic. Behind every heading a highlighter stroke is drawn with
[hobby](https://boxesandglue.dev/hobby/), the MetaPost path solver that
comes with glu.

![first page of result.pdf](firstpage.png)

| File | What to look at |
| ---- | --------------- |
| `refcard.md` | The content. `heading-style` in the frontmatter chooses the picture behind the headings, `highlighter` or `cloud`. |
| `refcard.css` | `column-count: 3` on `body`, `column-span: all` on the title, `break-inside: avoid` so a table stays in one column, and `thead { display: none }` for the empty header rows of the pipe tables. |
| `refcard.lua` | The `post_element` callback that draws the pictures. |

## The highlighter

`refcard.lua` registers a `post_element` callback for `h1` and `h2`.
`el:lines()` gives each line of the heading with the position and
width of its text, so the strokes cover the words of a centered heading
and not the full width of the column. For every line the script draws
three strokes of a chisel tip: straight slanted ends, and long sides
that leave and reach the corners at small random angles. hobby finds
the smooth curve between them, as MetaPost does for
`z1{dir a} .. {dir b}z2`. The yellow is partly transparent, so where
two strokes overlap it gets darker, as with a real pen.

The strokes go into an SVG that is larger than the heading.
`el:set_background(svg, -pad, -pad)` puts it behind the heading and
moves it up and to the left, so the strokes can reach past the text.

The idea comes from a MetaPost graphic for a ConTeXt reference card:

```
vardef randomstroke (expr w,h) =
  drift := .5h;
  (0+d,0+d) -- (0+d,h+d) -- (w+d,h+d) -- (w+d,0+d) -- cycle
enddef;
```

`wobble()` in the Lua file is the `d` of that graphic,
`(uniformdeviate drift) - drift/2`. A fixed `math.randomseed` keeps
the PDF the same on every run.

## The cloud

With `heading-style: cloud` the headings sit in clouds instead, from
the same ConTeXt card. The script lays a superellipse around the text
and walks along it in steps of random length, longer on top, with
`arctime` to turn a length into a point on the curve. Neighbors are
joined by arcs that leave outward and come back inward, so that they
meet in a cusp. The angle between chord and arc decides how round a
puff is: 80° on top, down to 18° at the bottom, which gives the flat
underside of a cumulus cloud.

## Run

```bash
glu refcard.md -o out.pdf
```
