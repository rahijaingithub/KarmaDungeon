class_name Slab
extends StyleBox
## The material of every box, card and button on the flat pages: a real tablet with a
## thick lower edge, light on its upper rim, a soft shadow and a fine grain, in the same
## colours and sizes as before (DEC-119; before, all of them were flat fills). Drawn from
## StyleBoxFlat pieces, so it stays sharp at every size.

enum Kind { TABLET, WELL, GLASS, PLAIN }

const GOLD := Color("#c99a3c")

var fill := Color.WHITE
var edge := Color(0, 0, 0, 0)
var width := 0.0
var radius := 12.0
var kind := Kind.TABLET

static var _grain: Texture2D


static func make(fill_colour: Color, edge_colour: Color, edge_width: float, corner: float, pad: float = 0.0, what: int = Kind.TABLET) -> Slab:
	var s := Slab.new()
	s.fill = fill_colour
	s.edge = edge_colour
	s.width = edge_width
	s.radius = corner
	s.kind = what as Kind
	s.content_margin_left = pad + 4 if pad > 0.0 else 0.0
	s.content_margin_right = pad + 4 if pad > 0.0 else 0.0
	s.content_margin_top = pad
	s.content_margin_bottom = pad
	return s


func _draw(ci: RID, r: Rect2) -> void:
	paint(ci, r, radius, fill, edge, width, kind)


## The look that suits a box: see-through and very small ones stay plain.
static func kind_of(r: Rect2, f: Color) -> int:
	if f.a < 0.55 or minf(r.size.x, r.size.y) < 20.0:
		return Kind.PLAIN
	return Kind.TABLET


## How far the thick lower edge reaches under a box of this height.
static func lip(h: float) -> float:
	return clampf(h * 0.075, 2.0, 7.0)


static func paint(ci: RID, r: Rect2, corner: float, f: Color, e: Color, lw: float, what: int) -> void:
	var rad := minf(corner, minf(r.size.x, r.size.y) * 0.5)
	if what == Kind.PLAIN:
		_flat(f, e, lw, rad).draw(ci, r)
		return
	var a := f.a
	var lum := f.get_luminance()
	var in_rad := maxf(rad - lw * 0.5, 1.0)
	var face := r.grow(-lw * 0.5)
	if what == Kind.WELL:
		_flat(f, e, lw, rad).draw(ci, r)
		_fade(ci, face, in_rad, Color(0, 0, 0, 0.38 * a), SIDE_TOP, minf(face.size.y * 0.5, 14.0))
		_line(ci, face, in_rad, Color(1, 1, 1, 0.10 * a), SIDE_BOTTOM)
		return
	var gold_edge := e.a > 0.0 and e.v > 0.95 and e.s > 0.5
	if what == Kind.TABLET:
		var d := lip(r.size.y)
		var under := (e if e.a > 0.0 else f).darkened(0.52 if lum > 0.3 else 0.45)
		var foot := _flat(Color(under, a), under, lw, rad)
		foot.shadow_color = Color(0.01, 0.01, 0.05, 0.42 * a)
		foot.shadow_size = int(clampf(r.size.y * 0.16, 5.0, 16.0))
		foot.shadow_offset = Vector2(0, d * 0.8)
		foot.draw(ci, Rect2(r.position + Vector2(0, d), r.size))
	if gold_edge:
		# The chosen one glows softly, so it is found at once.
		var halo := _flat(Color(e, 0.0), Color(e, 0.0), 0.0, rad)
		halo.shadow_color = Color(1.0, 0.78, 0.25, 0.30 * a)
		halo.shadow_size = int(clampf(r.size.y * 0.2, 8.0, 18.0))
		halo.draw(ci, r)
	_flat(f, e, lw, rad).draw(ci, r)
	if what == Kind.TABLET and minf(face.size.x, face.size.y) > 60.0:
		_grained(ci, face, in_rad, (0.55 if lum > 0.5 else 0.42) * a)
	# Light from above: the upper part is lighter, the lower part deeper.
	var up := 0.05 if what == Kind.GLASS else (0.30 if lum > 0.5 else 0.10)
	var down := 0.0 if what == Kind.GLASS else (0.13 if lum > 0.5 else 0.24)
	var reach := minf(face.size.y * 0.5, 120.0)
	_fade(ci, face, in_rad, Color(1, 1, 1, up * a), SIDE_TOP, reach)
	if down > 0.0:
		var deep := Color(0.38, 0.17, 0.02) if lum > 0.5 else Color(0.0, 0.0, 0.06)
		_fade(ci, face, in_rad, Color(deep, down * a), SIDE_BOTTOM, reach)
	_line(ci, face, in_rad, Color(1, 1, 1, (0.16 if what == Kind.GLASS else (0.75 if lum > 0.5 else 0.22)) * a), SIDE_TOP)
	if lw > 1.0 and not gold_edge:
		# The rim itself catches the light along its top.
		_line(ci, r.grow(lw * 0.5), rad + lw * 0.5, Color(1, 1, 1, 0.28 * a), SIDE_TOP)


## A plain rounded box; its edge sits half outside, as on a canvas.
static func _flat(f: Color, e: Color, lw: float, rad: float) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = f
	sb.set_corner_radius_all(int(round(rad)))
	sb.anti_aliasing = true
	sb.corner_detail = 10
	if lw > 0.0 and e.a > 0.0:
		sb.border_color = e
		sb.set_border_width_all(int(round(lw)))
		sb.set_expand_margin_all(lw * 0.5)
		if f.a <= 0.0:
			sb.draw_center = false
	return sb


## A colour at one side that fades out toward the middle.
static func _fade(ci: RID, r: Rect2, rad: float, c: Color, side: int, reach: float) -> void:
	var pts := outline(r, rad)
	var cols := PackedColorArray()
	var clear := Color(c, 0.0)
	# A strip of the rounded shape: its points, cut at the reach.
	var y0 := r.position.y if side == SIDE_TOP else r.end.y - reach
	var y1 := y0 + reach
	var cut := Geometry2D.intersect_polygons(pts, PackedVector2Array([Vector2(r.position.x - 1, y0), Vector2(r.end.x + 1, y0), Vector2(r.end.x + 1, y1), Vector2(r.position.x - 1, y1)]))
	for poly: PackedVector2Array in cut:
		cols.clear()
		for p in poly:
			var q := clampf((p.y - y0) / maxf(reach, 0.01), 0.0, 1.0)
			cols.append(c.lerp(clear, q if side == SIDE_TOP else 1.0 - q))
		if poly.size() >= 3:
			RenderingServer.canvas_item_add_polygon(ci, poly, cols)


## A thin line of light (or shade) along the inside of the top or bottom.
static func _line(ci: RID, r: Rect2, rad: float, c: Color, side: int) -> void:
	var sb := StyleBoxFlat.new()
	sb.draw_center = false
	sb.bg_color = Color(c, 0.0)
	sb.border_color = c
	sb.border_width_top = 2 if side == SIDE_TOP else 0
	sb.border_width_bottom = 2 if side == SIDE_BOTTOM else 0
	sb.set_corner_radius_all(int(round(rad)))
	sb.corner_detail = 10
	sb.anti_aliasing = true
	sb.draw(ci, r)


## The fine grain (tools/art_gen/make_surfaces.py, "grain"), cut to the rounded shape.
static func _grained(ci: RID, r: Rect2, rad: float, strength: float) -> void:
	if _grain == null:
		_grain = Shapes.picture_texture("grain")
	if _grain == null:
		return
	var pts := outline(r.grow(-1.0), rad)
	var uvs := PackedVector2Array()
	for p in pts:
		uvs.append(p / 420.0)
	RenderingServer.canvas_item_set_default_texture_repeat(ci, RenderingServer.CANVAS_ITEM_TEXTURE_REPEAT_ENABLED)
	RenderingServer.canvas_item_add_polygon(ci, pts, PackedColorArray([Color(1, 1, 1, strength)]), uvs, _grain.get_rid())


## The points round a rounded box.
static func outline(r: Rect2, rad: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var q := minf(rad, minf(r.size.x, r.size.y) * 0.5)
	var mids := [r.position + Vector2(q, q), Vector2(r.end.x - q, r.position.y + q), r.end - Vector2(q, q), Vector2(r.position.x + q, r.end.y - q)]
	for c in range(4):
		for i in range(9):
			var ang := PI + c * PI * 0.5 + i * PI / 16.0
			pts.append((mids[c] as Vector2) + Vector2(cos(ang), sin(ang)) * q)
	return pts
