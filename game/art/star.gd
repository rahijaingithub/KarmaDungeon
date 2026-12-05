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
	for side in [1.0, -1.0]:
		var z: float = depth * 0.5 * side
		st.set_normal(Vector3(0, 0, side))
		for i in range(10):
			var a := pts[i]
			var b := pts[(i + 1) % 10]
			if side > 0:
				st.add_vertex(Vector3(0, 0, z))
				st.add_vertex(Vector3(a.x, a.y, z))
				st.add_vertex(Vector3(b.x, b.y, z))
			else:
				st.add_vertex(Vector3(0, 0, z))
				st.add_vertex(Vector3(b.x, b.y, z))
				st.add_vertex(Vector3(a.x, a.y, z))
	for i in range(10):
		var a := pts[i]
		var b := pts[(i + 1) % 10]
		var nrm := Vector3(b.y - a.y, -(b.x - a.x), 0).normalized()
		st.set_normal(nrm)
		var h := depth * 0.5
		st.add_vertex(Vector3(a.x, a.y, h))
		st.add_vertex(Vector3(a.x, a.y, -h))
		st.add_vertex(Vector3(b.x, b.y, h))
		st.add_vertex(Vector3(b.x, b.y, h))
		st.add_vertex(Vector3(a.x, a.y, -h))
		st.add_vertex(Vector3(b.x, b.y, -h))
	return st.commit()
