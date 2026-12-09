class_name MoveFx
extends RefCounted
## How each of the 14 moves looks (REQ-MOVE-14, -15; COMBAT_DRAFT.md section 3):
## one small piece of code per move that moves, stretches, tints and adds effects to
## a cube. Used in the fight and on the new-move card. Soft and cute: nothing is hit
## or hurt; karma falls away like dust (REQ-FIGHT-23).

const ROCK := Color("#8f8478")     # grey-brown stone, kept as in the samples
const RUST := Color("#9a4a22")     # rusty iron, far from Rock in colour (REQ-MOVE-15)

## Told the moment a Shedding move lands (cube, energy lost): the fight shows its
## dots and the floating number then, not a second later.
static var on_touch: Callable


## Waits on a tween bound to the node, so the wait stops while the node is paused
## (a fight's "Stop for now?" box stops the whole round, 2026-12-09), which a
## SceneTree timer would not.
static func wait(node: Node, seconds: float) -> void:
	if not is_instance_valid(node) or not node.is_inside_tree():
		return
	var tw := node.create_tween()
	tw.tween_interval(seconds)
	await tw.finished


static func tween(node: Node) -> Tween:
	return node.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## A shielding move takes its pose. Returns after the pose is in place.
static func shield_on(c: CubeActor, move: String, boosted: bool, glow: Color) -> void:
	var tw := tween(c)
	match move:
		"Jelly":
			c.body_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			tw.tween_property(c.body_mat, "albedo_color:a", 0.55, 0.3)
			tw.parallel().tween_method(func(v: float) -> void: c.squash(0.18 * sin(v * TAU * 2.0) * (1.0 - v)), 0.0, 1.0, 0.6)
		"Hop Away":
			var p0 := c.position
			tw.tween_property(c, "position", p0 + Vector3(0, 1.6, 0) - c.basis.z * 1.4, 0.35).set_ease(Tween.EASE_OUT)
		"Heal":
			c.set_glow(true, Color("#fff3a8"), 1.0)
			c.set_face("calm")
			tw.tween_interval(0.4)
		"Rock":
			c.body_mat.albedo_color = ROCK
			c.body_mat.roughness = 1.0
			c.body_mat.emission = Color.BLACK     # no soft light of its own colour on stone
			c.set_face("calm")
			tw.tween_method(c.squash, 0.0, -0.05, 0.25)
		"Anchor":
			c.body_mat.albedo_color = RUST
			c.body_mat.albedo_texture = Shapes.noise_texture(21, 0.12, RUST.darkened(0.35), RUST.lightened(0.25))
			c.body_mat.metallic = 0.5
			c.body_mat.roughness = 0.9
			c.body_mat.emission = Color.BLACK
			tw.tween_method(c.squash, 0.0, 0.06, 0.25)
		"Fog":
			Fx.mist(c, 1.6)
			c.body_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			tw.tween_property(c.body_mat, "albedo_color:a", 0.25, 0.4)
		"Shape-Shift":
			tw.tween_method(c.squash, 0.0, 0.55, 0.35)
	if boosted and glow != Color.TRANSPARENT:
		c.set_glow(true, glow, 0.9)
	await tw.finished


## The pose goes back to normal.
static func shield_off(c: CubeActor, move: String, base_colour: Color) -> void:
	var tw := tween(c)
	match move:
		"Hop Away":
			tw.tween_property(c, "position", c.get_meta("home", c.position), 0.3)
		"Jelly", "Fog":
			tw.tween_property(c.body_mat, "albedo_color:a", 1.0, 0.3)
		"Shape-Shift", "Rock", "Anchor":
			tw.tween_method(c.squash, 0.3 if move == "Shape-Shift" else 0.03, 0.0, 0.3)
		_:
			tw.tween_interval(0.05)
	await tw.finished
	c.body_mat.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
	c.body_mat.albedo_color = base_colour
	c.body_mat.albedo_texture = Shapes.white_texture()
	c.body_mat.metallic = 0.0
	c.body_mat.roughness = Look.number("cube_rough", 0.4)
	c.set_glow(false)
	c.set_face("open")
	c.squash(0.0)


## A shedding move acts on the other cube. `loss` is the energy the other cube loses.
static func shed(c: CubeActor, other: CubeActor, move: String, boosted: bool, glow: Color, loss: int) -> void:
	var home: Vector3 = c.get_meta("home", c.position)
	var to_other := other.position - c.position
	to_other.y = 0
	var dir := to_other.normalized()
	var near := other.position - dir * 1.35
	if boosted and glow != Color.TRANSPARENT:
		c.set_glow(true, glow, 0.9)
	var tw := tween(c)
	match move:
		"Push":
			tw.tween_property(c, "position", near, 0.45)
			tw.tween_callback(func() -> void: _touch(other, dir, loss))
			tw.tween_property(c, "position", near + dir * 0.25, 0.12)
			tw.tween_property(c, "position", home, 0.4)
		"Dash":
			tw.tween_property(c, "position", near, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tw.tween_callback(func() -> void: _touch(other, dir, loss))
			tw.tween_method(c.squash, 0.3, 0.0, 0.2)
			tw.tween_property(c, "position", home, 0.35)
		"Stomp":
			var top := (c.position + other.position) * 0.5 + Vector3(0, 3.0, 0)
			tw.tween_property(c, "position", top, 0.4).set_ease(Tween.EASE_OUT)
			tw.tween_property(c, "position", near + Vector3(0, 0.0, 0), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tw.tween_callback(func() -> void: _touch(other, Vector3.DOWN, loss))
			tw.tween_method(c.squash, 0.35, 0.0, 0.3).set_trans(Tween.TRANS_ELASTIC)
			tw.tween_property(c, "position", home, 0.4)
		"Cover":
			# A cloth is thrown; the covered cube wanders about and bumps into the wall.
			tw.tween_callback(func() -> void: Fx.cloth(other, 2.4, loss > 0))
			tw.tween_interval(0.5)
			if loss > 0:
				tw.tween_callback(func() -> void: _wander(other, loss))
				tw.tween_interval(1.8)
		"Sticky":
			tw.tween_property(c, "position", near + dir * 0.3, 0.35)
			tw.tween_callback(func() -> void: Fx.goo(other))
			tw.tween_method(c.squash, 0.0, 0.25, 0.2)
			tw.tween_interval(0.5)
			tw.tween_callback(func() -> void: _touch(other, dir, loss))
			tw.tween_method(c.squash, 0.25, 0.0, 0.2)
			tw.tween_property(c, "position", home, 0.4)
		"Hot and Cold":
			tw.tween_property(c, "position", near + dir * 0.2, 0.3)
			tw.tween_callback(func() -> void: Fx.flames(other))
			tw.tween_interval(0.7)
			tw.tween_callback(func() -> void: Fx.ice(other))
			tw.tween_interval(0.6)
			tw.tween_callback(func() -> void: _touch(other, Vector3.UP, loss))
			tw.tween_property(c, "position", home, 0.4)
		"Big Press":
			tw.tween_property(c, "position", near - dir * 0.4, 0.3)
			tw.tween_property(c.pivot, "scale", Vector3.ONE * CubeActor.SCALE * 2.0, 0.45).set_ease(Tween.EASE_OUT)
			tw.tween_property(c.pivot, "rotation:x", 0.45, 0.25)
			tw.tween_callback(func() -> void: _touch(other, Vector3.DOWN, loss))
			tw.tween_interval(0.25)
			tw.tween_property(c.pivot, "rotation:x", 0.0, 0.2)
			tw.tween_property(c.pivot, "scale", Vector3.ONE * CubeActor.SCALE, 0.35)
			tw.tween_property(c, "position", home, 0.4)
	await tw.finished
	c.set_glow(false)


## The moment of touch: the karma's karma falls away like dust, it keeps its size
## and calm face; the child's cube may say "ouch" (REQ-FIGHT-23; COMBAT_DRAFT.md 2).
static func _touch(other: CubeActor, dir: Vector3, loss: int) -> void:
	if on_touch.is_valid():
		on_touch.call(other, loss)
	if loss <= 0:
		Fx.sparkle(other, Color("#e6f3ff"))
		return
	if other.karma != "":
		Fx.dust(other, other.colour, 10 + loss * 6)
	else:
		other.set_face("ouch")
		Fx.sparkle(other, Color("#ffb84d"))
		var tw := other.create_tween()
		tw.tween_method(other.squash, 0.0, 0.25, 0.12)
		tw.tween_method(other.squash, 0.25, 0.0, 0.25)
		tw.tween_callback(func() -> void: other.set_face("open"))
	if dir != Vector3.DOWN and dir != Vector3.UP:
		var p := other.position
		var tw2 := other.create_tween()
		tw2.tween_property(other, "position", p + dir * 0.35, 0.1)
		tw2.tween_property(other, "position", p, 0.25)


static func _wander(other: CubeActor, loss: int) -> void:
	var p := other.position
	var tw := other.create_tween().set_trans(Tween.TRANS_SINE)
	tw.tween_property(other, "position", p + Vector3(0.6, 0, -0.9), 0.45)
	tw.tween_property(other, "position", p + Vector3(-0.4, 0, -1.6), 0.45)
	tw.tween_callback(func() -> void: _touch(other, Vector3.BACK, loss))
	tw.tween_property(other, "position", p, 0.6)


## Heal: rests and glows (REQ-MOVE-14).
static func heal(c: CubeActor) -> void:
	Fx.sparkle(c, Color("#fff3a8"))
