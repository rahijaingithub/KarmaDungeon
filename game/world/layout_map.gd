class_name LayoutMap
extends RefCounted
## Where everything stands, worked out from layout.json the way the approved sample
## did (prototypes/dungeon_walkthrough/index.html lines 94-128). Also the walk grid:
## which squares the cube may stand on, and which region each square belongs to.
## No scenes here, so the map and the walk rules can be tested.

var L: Dictionary
var cell: float
var half: float
var n: int
var walk: PackedByteArray        # 1 = floor the cube may stand on
var region: PackedInt32Array     # 0 = nothing, else a region id
var regions: Array[Dictionary] = [{}]   # id -> {kind, name, arm, karma?, room?}
var rects: Array[Dictionary] = []       # {x0, x1, z0, z1, id, kind, arm}
var doors: Array = []                   # [Vector2, radius]
var bridges: Array[Dictionary] = []     # {id, arm, a: Vector2, b: Vector2, from_kind, to_kind, karma?}
var dots: Array[Dictionary] = []        # {room, arm, centre: Vector2, r, id}
var combat: Array[Dictionary] = []      # {karma, arm, centre: Vector2, id, u_dir: Vector2, carpet: Vector2, karma_spot: Vector2}
var lamps: Array[Dictionary] = []       # {karma, pos: Vector2, facing: Vector2}
var arms: Array = []


static func build(layout: Dictionary, t: Tables) -> LayoutMap:
	var m := LayoutMap.new()
	m.L = layout
	m.cell = float(layout["cell"])
	m.half = float(layout["half"])
	m.n = int(round(m.half * 2.0 / m.cell))
	m.walk.resize(m.n * m.n)
	m.region.resize(m.n * m.n)
	m.arms = layout["arms"]
	m._make(t)
	return m


func P(arm: Dictionary, u: float, v: float) -> Vector2:
	var d: Array = arm["d"]
	var b: Array = arm["b"]
	return Vector2(float(d[0]) * u + float(b[0]) * v, float(d[1]) * u + float(b[1]) * v)


func gi(x: float, z: float) -> int:
	var ix := int(floor((x + half) / cell))
	var iz := int(floor((z + half) / cell))
	if ix < 0 or iz < 0 or ix >= n or iz >= n:
		return -1
	return iz * n + ix


func _new_region(kind: String, name: String, extra: Dictionary = {}) -> int:
	var r := {"kind": kind, "name": name}
	r.merge(extra)
	regions.append(r)
	return regions.size() - 1


func _rect(x0: float, x1: float, z0: float, z1: float, id: int, kind: String, arm: String) -> void:
	var a := minf(x0, x1)
	var b := maxf(x0, x1)
	var c := minf(z0, z1)
	var d := maxf(z0, z1)
	rects.append({"x0": a, "x1": b, "z0": c, "z1": d, "id": id, "kind": kind, "arm": arm})
	var x := a + cell * 0.5
	while x < b:
		var z := c + cell * 0.5
		while z < d:
			var i := gi(x, z)
			if i >= 0:
				region[i] = id
				walk[i] = 1
			z += cell
		x += cell


func _arm_rect(arm: Dictionary, u0: float, u1: float, v0: float, v1: float, id: int, kind: String) -> void:
	var p := P(arm, u0, v0)
	var q := P(arm, u1, v1)
	_rect(p.x, q.x, p.y, q.y, id, kind, String(arm["id"]))


func _make(t: Tables) -> void:
	var hh := float(L["hall_half"])
	var ch := float(L["corridor_half"])
	var al := float(L["arm_length"])
	var uc0 := float(L["combat_near"])
	var uc1 := float(L["combat_far"])
	var cd := float(L["combat_half_depth"])
	var cv: Array = L["combat_v"]
	var bv: Array = L["bridge_v"]
	var dot: Dictionary = L["dot"]
	var dr: Dictionary = L["door_radius"]
	var hall := _new_region("hall", "Central Hall")
	_rect(-hh, hh, -hh, hh, hall, "hall", "")
	var ru := (uc0 + uc1) * 0.5
	for arm in arms:
		var aid := String(arm["id"])
		var pair := t.karmas_of_arm(aid)
		var corr := _new_region("corridor", String(arm["name"]), {"arm": aid})
		_arm_rect(arm, hh, al, -ch, ch, corr, "corridor")
		_arm_rect(arm, uc1, al, -ch, al, corr, "corridor")
		for j in range(2):
			var k := pair[j]
			var cid := _new_region("combat", k + " Room", {"arm": aid, "karma": k})
			_arm_rect(arm, uc0, uc1, float(cv[j]) - cd, float(cv[j]) + cd, cid, "combat")
			var dir_in := P(arm, -1.0, 0.0)   # from the far wall toward the hall
			combat.append({"karma": k, "arm": aid, "id": cid, "centre": P(arm, ru, float(cv[j])),
				"u_dir": dir_in, "carpet": P(arm, ru - 0.2, float(cv[j])), "karma_spot": P(arm, ru, float(cv[j]) + (cd - 1.4) * (1.0 if j == 1 else -1.0))})
		doors.append([P(arm, hh, 0.0), float(dr["arm"])])
		for j in range(2):
			doors.append([P(arm, uc1, float(cv[j])), float(dr["combat_bend"])])
			doors.append([P(arm, uc0, float(bv[j])), float(dr["bridge"])])
		doors.append([P(arm, ch, float(dot["v"])), float(dr["bridge"])])
		# The quiz and puzzle room on the dot: a round room, with a landing under each bridge end.
		var room_no := int(arm["room"])
		var did := _new_region("dot", String(t.room(room_no)["name"]), {"arm": aid, "room": room_no})
		var c := P(arm, float(dot["u"]), float(dot["v"]))
		var r := float(dot["r"])
		dots.append({"room": room_no, "arm": aid, "centre": c, "r": r, "id": did,
			"board": P(arm, float(dot["u"]) - 0.4, float(dot["v"]) + r - 1.0),
			"puzzle": P(arm, float(dot["u"]) - 0.4, float(dot["v"]) - r + 1.0)})
		_circle(c, r + 0.05, did)
		var ex := sqrt(r * r - 2.5 * 2.5)
		var u0 := float(dot["u"]) - r - 0.4
		var u1 := float(dot["u"]) + ex + 0.5
		_arm_rect(arm, u0, float(dot["u"]) - 2.2, float(dot["v"]) - 1.0, float(dot["v"]) + 1.0, did, "landing")
		for j in range(2):
			_arm_rect(arm, float(dot["u"]) + 1.0, u1, float(bv[j]) - 1.0, float(bv[j]) + 1.0, did, "landing")
		# Three bridges: from the next arm's corridor to the dot, and from the dot to
		# each of the arm's two combat rooms (REQ-BRIDGE-01, -02).
		var nxt: Dictionary = arms[(arms.find(arm) + 1) % 4]
		bridges.append({"id": aid + "_link", "arm": aid, "a": P(arm, ch, float(dot["v"])), "b": P(arm, u0, float(dot["v"])),
			"from": String(nxt["id"]) + " corridor", "to": "dot", "room": room_no})
		for j in range(2):
			bridges.append({"id": "%s_%d" % [aid, j + 1], "arm": aid, "a": P(arm, u1, float(bv[j])), "b": P(arm, uc0, float(bv[j])),
				"from": "dot", "to": "combat", "karma": pair[j], "room": room_no})
		# The two lamps of the arm stand in the hall beside that arm's door, one on each
		# side, as in the approved video (REQ-DUN-11: owner, "On that arm, the lamp
		# should glow"; layout.json "lamp", sample line 360).
		var lp: Dictionary = L.get("lamp", {"u": 4.3, "v": 2.4})
		for j in range(2):
			var side := -1.0 if j == 0 else 1.0
			lamps.append({"karma": pair[j], "pos": P(arm, float(lp["u"]), side * float(lp["v"])), "facing": P(arm, -1.0, 0.0)})


func _circle(c: Vector2, r: float, id: int) -> void:
	var x := c.x - r
	while x <= c.x + r:
		var z := c.y - r
		while z <= c.y + r:
			if Vector2(x, z).distance_to(c) <= r:
				var i := gi(x, z)
				if i >= 0:
					region[i] = id
					walk[i] = 1
			z += cell * 0.5
		x += cell * 0.5


func region_at(p: Vector2) -> int:
	var i := gi(p.x, p.y)
	return region[i] if i >= 0 else 0


func walkable(p: Vector2) -> bool:
	var i := gi(p.x, p.y)
	return i >= 0 and walk[i] == 1


func near_door(p: Vector2, extra: float = 0.0) -> bool:
	for d in doors:
		if p.distance_to(d[0]) < float(d[1]) + extra:
			return true
	return false


## Whether the cube may move from `from` to `to`: every point of its footprint must
## be on floor, and it may only pass from one region to another through a door.
func can_stand(from: Vector2, to: Vector2, radius: float) -> bool:
	var home := region_at(from)
	for off in [Vector2(radius, radius), Vector2(-radius, radius), Vector2(radius, -radius), Vector2(-radius, -radius), Vector2.ZERO]:
		var q: Vector2 = to + off
		if not walkable(q):
			return false
		var id := region_at(q)
		if id != home and not near_door(q):
			return false
	return true


func region_name(p: Vector2) -> String:
	var id := region_at(p)
	if id <= 0:
		return ""
	return String(regions[id]["name"])


func region_info(p: Vector2) -> Dictionary:
	var id := region_at(p)
	return regions[id] if id > 0 else {}


## The floor a region covers, as one box.
func region_rect(id: int) -> Rect2:
	var out := Rect2()
	var first := true
	for r: Dictionary in rects:
		if int(r["id"]) != id:
			continue
		var x0 := minf(r["x0"], r["x1"])
		var z0 := minf(r["z0"], r["z1"])
		var one := Rect2(x0, z0, absf(r["x1"] - r["x0"]), absf(r["z1"] - r["z0"]))
		out = one if first else out.merge(one)
		first = false
	return out


## How far the cube could walk from `p` going `dir` (up to `most`).
func clear_run(p: Vector2, dir: Vector2, most := 8.0) -> float:
	var home := region_at(p)
	var run := 0.0
	while run + 0.25 <= most:
		var q := p + dir * (run + 0.25)
		var id := region_at(q)
		if not walkable(q) or (id != home and not near_door(q)):
			break
		home = id
		run += 0.25
	return run


## The way to face at `p`: `prefer` if there is room ahead (3 m), else whichever of
## the four straight ways has the most room, so the cube never stands nose to a wall.
func open_facing(p: Vector2, prefer: Vector2) -> Vector2:
	if clear_run(p, prefer) >= 3.0:
		return prefer
	var best := prefer
	var most := clear_run(p, prefer)
	for d: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
		var run := clear_run(p, d)
		# Equal room: the way toward the Central Hall wins.
		if run > most + 0.01 or (absf(run - most) <= 0.01 and d.dot(-p) > best.dot(-p)):
			most = run
			best = d
	return best


## The bridge whose end the cube is standing at, or {} (with which end).
func bridge_end_at(p: Vector2, reach: float = 0.75) -> Dictionary:
	for b in bridges:
		if p.distance_to(b["a"]) < reach:
			return {"bridge": b, "from_a": true}
		if p.distance_to(b["b"]) < reach:
			return {"bridge": b, "from_a": false}
	return {}


func bridge(id: String) -> Dictionary:
	for b in bridges:
		if b["id"] == id:
			return b
	return {}


## Whether `p` is over one of the three bridges of quiz room `room` (within `half_width`
## of its middle line): open air, with no wall or roof, where the walking camera may
## stand behind a cube that has just come off that bridge (round 5, 9 Dec).
func over_bridge(p: Vector2, room: int, half_width: float) -> bool:
	for b in bridges:
		if int(b.get("room", 0)) != room:
			continue
		var a: Vector2 = b["a"]
		var e: Vector2 = b["b"]
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, e)) < half_width:
			return true
	return false


func combat_room(karma: String) -> Dictionary:
	for c in combat:
		if c["karma"] == karma:
			return c
	return {}


func dot_room(room: int) -> Dictionary:
	for d in dots:
		if int(d["room"]) == room:
			return d
	return {}
