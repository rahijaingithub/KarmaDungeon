extends SceneTree
## Builder's tool (left out of every build): prints the bridges, quiz rooms and fight
## rooms, to aim test steps at.

func _initialize() -> void:
	var t := Game.tables()
	var map := LayoutMap.build(DataLoader.read_json("res://data/layout.json"), t)
	for b in map.bridges:
		print("bridge ", b["id"], " a=", b["a"], " b=", b["b"], " to=", b["to"], " karma=", b.get("karma", ""))
	for d in map.dots:
		print("dot ", d["room"], " ", d["arm"], " c=", d["centre"], " r=", d["r"], " board=", d["board"], " puzzle=", d["puzzle"])
	for c in map.combat:
		print("combat ", c["karma"], " c=", c["centre"], " carpet=", c["carpet"], " spot=", c["karma_spot"])
	quit()
