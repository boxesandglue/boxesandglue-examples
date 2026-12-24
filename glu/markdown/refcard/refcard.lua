-- Companion Lua file for refcard.md: a picture behind the headings, drawn
-- with hobby, the MetaPost path solver that comes with glu. The frontmatter
-- field heading-style chooses it: highlighter (the default) or cloud.
local frontend = require("glu.frontend")
local h = require("hobby")

-- A fixed seed keeps the PDF the same on every run. For strokes that
-- differ each time, use os.time().
math.randomseed(1987)

-- A random number between -amount/2 and amount/2, as MetaPost's
-- (uniformdeviate a) - a/2.
local function wobble(amount)
    return (math.random() - 0.5) * amount
end

local function angle(dx, dy)
    return math.deg(math.atan2(dy, dx))
end

------------------------------------------------------------------------
-- Highlighter

local ink = "#FFD83399"   -- yellow, partly transparent: overlaps get darker
local strokes = 3         -- strokes of the pen per line of text
local reach = 4           -- how far a stroke runs past the text, in pt

-- One stroke of a chisel tip from x0 to x1, between the heights ybot and
-- ytop. The ends are straight and slanted like the tip of the pen. The
-- long sides leave and reach the corners at small random angles, and hobby
-- finds the smooth curve between them, as MetaPost does for
-- z1{dir a} .. {dir b}z2.
local function stroke(x0, x1, ybot, ytop)
    local band = ytop - ybot
    local d = band * 0.25
    local slant = band * 0.5
    return h.path()
        :moveto(x0 + wobble(d), ybot + wobble(d))
        :lineto(x0 + slant + wobble(d), ytop + wobble(d))
        :dir(wobble(10)):indir(wobble(10))
        :curveto(x1 + slant + wobble(d), ytop + wobble(d))
        :lineto(x1 + wobble(d), ybot + wobble(d))
        :dir(180 + wobble(10)):indir(180 + wobble(10))
        :cycle()
        :fill(ink)
        :stroke("none")
        :build()
end

-- Some strokes over each line of the heading.
local function highlighter(svg, lines)
    for _, line in ipairs(lines) do
        local ytop = line.baseline + line.height * 0.75
        local ybot = line.baseline - line.depth * 0.6
        local x0 = line.x - reach
        local x1 = line.x + line.width + reach
        local band = (ytop - ybot) / strokes
        for i = 0, strokes - 1 do
            -- Each stroke a little higher than its share, so that
            -- neighbors overlap. The pen starts and stops a little
            -- earlier or later each time.
            local b = ybot + i * band * 0.95
            svg:add(stroke(x0 + wobble(reach), x1 + wobble(reach), b, b + band * 1.25))
        end
    end
end

------------------------------------------------------------------------
-- Cloud

local sky = "#EEF1FF"     -- inside of the cloud
local rim = "#7889FF"     -- its outline
local puff = 14           -- usual length of a puff along the edge, in pt

-- MetaPost's superellipse: through the middles of the sides of the box,
-- and through its corners pulled in to s, in the direction from one middle
-- to the next.
local function superellipse(x0, y0, x1, y1, s)
    local cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    local a, b = (x1 - x0) / 2, (y1 - y0) / 2
    return h.path()
        :moveto(cx + a, cy):dir(90)
        :curveto(cx + s * a, cy + s * b):dir(angle(-a, b))
        :curveto(cx, cy + b):dir(180)
        :curveto(cx - s * a, cy + s * b):dir(angle(-a, -b))
        :curveto(cx - a, cy):dir(270)
        :curveto(cx - s * a, cy - s * b):dir(angle(a, -b))
        :curveto(cx, cy - b):dir(0)
        :curveto(cx + s * a, cy - s * b):dir(angle(a, b))
        :cycle()
        :build()
end

-- Puffs from point to point around a superellipse, each one an arc that
-- leaves outward and comes back inward, so that two puffs meet in a cusp.
-- A cloud has big round puffs on top and a calmer, flatter bottom, and no
-- two puffs are the same size.
local function cloud(svg, lines)
    local x0, x1, y0, y1 = math.huge, -math.huge, math.huge, -math.huge
    for _, line in ipairs(lines) do
        x0 = math.min(x0, line.x)
        x1 = math.max(x1, line.x + line.width)
        y0 = math.min(y0, line.baseline - line.depth)
        y1 = math.max(y1, line.baseline + line.height)
    end
    local p = superellipse(x0 - 8, y0 - 5, x1 + 8, y1 + 5, 0.85)

    -- How far up the edge faces at time t: 1 on top, -1 at the bottom.
    -- The outward normal of the counterclockwise path points to the right
    -- of its direction.
    local function upness(t)
        local d = p:directionat(t)
        return math.sin(math.rad(angle(d.x, d.y) - 90))
    end

    -- Walk along the edge in steps of random length, longer on top.
    local arclength = p.arclength
    local cuts, s = {}, 0
    while s < arclength do
        local up = math.max(upness(p:arctime(s)), 0)
        cuts[#cuts + 1] = s
        s = s + puff * (1 + 0.5 * up) * (0.75 + 0.55 * math.random())
    end
    -- Stretch the steps a little, so that the last puff ends where the
    -- first one starts. arctime turns a length along the curve into the
    -- time of the path, as MetaPost's arctime ... of p.
    local pts, bulge = {}, {}
    for i, c in ipairs(cuts) do
        local t = p:arctime(c * arclength / s)
        local z = p:pointat(t)
        local up = upness(t)
        pts[i] = h.point(z.x, z.y)
        -- The angle between the chord and the arc at its ends: 80° makes
        -- a round puff, 18° a flat one.
        bulge[i] = up > 0 and 80 or 80 + 62 * up
    end

    -- Back to the first point with its own incoming direction, not with
    -- cycle: a cycle would join the first and the last puff smoothly.
    local n = #pts
    local c = h.path():moveto(pts[1])
    for i = 1, n do
        local j = i % n + 1
        local chord = angle(pts[j].x - pts[i].x, pts[j].y - pts[i].y)
        local b = (bulge[i] + bulge[j]) / 2 + wobble(12)
        c = c:dir(chord - b):indir(chord + b):curveto(pts[j])
    end
    svg:add(c:fill(sky):stroke(rim):strokewidth(0.7):linejoin("round"):build())
end

------------------------------------------------------------------------

local styles = { highlighter = highlighter, cloud = cloud }
local style = styles[_frontmatter["heading-style"] or "highlighter"] or highlighter

-- The picture covers the element and pad points around it, because the
-- strokes reach out of the element.
local pad = 22

local function decorate(el, doc)
    local w = el.width.pt
    local ht = (el.height + el.depth).pt

    -- The drawing is in MetaPost coordinates: y grows upward, the
    -- element's top left corner is the origin, so a baseline is below
    -- zero. hobby turns y around for SVG, so the viewbox starts at -pad
    -- in both directions.
    local lines = {}
    for i, l in ipairs(el:lines()) do
        lines[i] = {
            x = l.x.pt, width = l.width.pt, baseline = -l.y.pt,
            height = l.height.pt, depth = l.depth.pt,
        }
    end
    local svg = h.svg():viewbox(-pad, -pad, w + 2 * pad, ht + 2 * pad)
    style(svg, lines)
    local svgdoc = frontend.parse_svg_string(svg:tostring())
    local node = doc:create_svg_node(svgdoc, w + 2 * pad, ht + 2 * pad)
    el:set_background(node, -pad, -pad)
end

frontend.add_callback("post_element", "heading_style", function(el, doc)
    if el.tag_name == "h1" or el.tag_name == "h2" then
        decorate(el, doc)
    end
end)
