extends SceneTree
## Builder's tool, not shipped: prints every bridge's two ends, and the dot rooms.
## godot --headless --path game -s res://dev/print_bridges.gd


func _init() -> void:
	var t := Game.tables()
	var m := LayoutMap.build(DataLoader.read_json("res://data/layout.json"), t)
	for b in m.bridges:
		print(b["id"], " a=", b["a"], " b=", b["b"], " to=", b.get("to", ""))
	for d in m.dots:
		print("dot ", d["room"], " centre=", d["centre"], " r=", d["r"])
	quit()
