class_name Star
extends RefCounted
## A flat five-pointed star mesh (the kid-mode gold star, TECHNICAL_DESIGN.md 3.2).


static func mesh(outer: float, inner: float, depth: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts: Array[Vector2] = []
	for i in range(10):
		var a := PI * 0.5 + TAU * i / 10.0
		var r := outer if i % 2 == 0 else inner
		pts.append(Vector2(cos(a), sin(a)) * r)
	# Each face is raised to its middle, so the ten slopes catch the light one by one as
	# the star turns, like a cut gold star.
	var h := depth * 0.5
	for i in range(10):
		var a := pts[i]
		var b := pts[(i + 1) % 10]
		for side: float in [1.0, -1.0]:
			var top := Vector3(0, 0, side * (h + depth * 1.1))
			var va := Vector3(a.x, a.y, h * side)
			var vb := Vector3(b.x, b.y, h * side)
			var n := (va - top).cross(vb - top).normalized() * side
			st.set_normal(n)
			for v: Vector3 in ([top, vb, va] if side > 0 else [top, va, vb]):
				st.add_vertex(v)
		var nrm := Vector3(b.y - a.y, -(b.x - a.x), 0).normalized()
		st.set_normal(nrm)
		for v: Vector3 in [Vector3(a.x, a.y, h), Vector3(b.x, b.y, h), Vector3(a.x, a.y, -h), Vector3(b.x, b.y, h), Vector3(b.x, b.y, -h), Vector3(a.x, a.y, -h)]:
			st.add_vertex(v)
	return st.commit()
