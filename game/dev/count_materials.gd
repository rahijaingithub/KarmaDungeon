extends SceneTree
## Builder's tool (left out of every build): lists the kinds of surface the title
## picture uses. Each kind costs the browser one drawing program to prepare (W-01).

func _initialize() -> void:
	var t := Game.tables()
	var map := LayoutMap.build(DataLoader.read_json("res://data/layout.json"), t)
	var b := TitleBackdrop.make(t, map)
	root.add_child(b)
	await process_frame
	await process_frame
	var kinds := {}
	for n in b.find_children("*", "", true, false):
		var mats: Array = []
		var inst := false
		if n is MeshInstance3D:
			var mi := n as MeshInstance3D
			if mi.material_override != null:
				mats.append(mi.material_override)
			if mi.mesh != null:
				for s in range(mi.mesh.get_surface_count()):
					var sm := mi.mesh.surface_get_material(s)
					if sm != null and mi.material_override == null:
						mats.append(sm)
		elif n is MultiMeshInstance3D:
			inst = true
			var mmi := n as MultiMeshInstance3D
			if mmi.material_override != null:
				mats.append(mmi.material_override)
			elif mmi.multimesh != null and mmi.multimesh.mesh != null:
				for s in range(mmi.multimesh.mesh.get_surface_count()):
					var sm := mmi.multimesh.mesh.surface_get_material(s)
					if sm != null:
						mats.append(sm)
		elif n is Label3D:
			mats.append("Label3D billboard=%d" % (n as Label3D).billboard)
		if mats.is_empty() and (n is MeshInstance3D or n is MultiMeshInstance3D):
			var path := String(n.get_path()).replace("/root/", "")
			mats.append("NO MATERIAL " + path.left(90))
		for m in mats:
			var key := _key(m) + (" +instanced" if inst else "")
			kinds[key] = int(kinds.get(key, 0)) + 1
	var keys := kinds.keys()
	keys.sort()
	for k in keys:
		print("%4d  %s" % [kinds[k], k])
	print("kinds: %d" % keys.size())
	quit()


func _key(m: Variant) -> String:
	if m is String:
		return m
	if not (m is BaseMaterial3D):
		return str(m)
	var bm := m as BaseMaterial3D
	var parts: Array[String] = []
	for p in bm.get_property_list():
		var nm := String(p["name"])
		var typ := int(p["type"])
		if nm.begins_with("resource_") or nm == "script" or nm.begins_with("render_priority") or nm == "next_pass":
			continue
		var v: Variant = bm.get(nm)
		if typ == TYPE_BOOL and bool(v):
			parts.append(nm)
		elif typ == TYPE_INT and int(v) != 0 and not nm.ends_with("_channel"):
			parts.append("%s=%d" % [nm, int(v)])
		elif typ == TYPE_OBJECT and v != null and nm.ends_with("texture"):
			parts.append(nm)
	return " ".join(parts)
