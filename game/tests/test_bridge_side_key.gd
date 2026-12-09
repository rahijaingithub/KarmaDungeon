extends GutTest
## Final play, 9 December: a child who pushes sideways into a bridge and keeps holding
## the key walks on across, not straight back off. After letting go, left and right
## follow the screen again.


func test_held_side_key_goes_forward_until_let_go() -> void:
	var v := BridgeView.new()
	v.right_is_forward = true
	v.carried_side = -1.0   # Left was held when the crossing began
	assert_eq(v.side_push(-1.0), 1.0, "held Left goes forward")
	assert_eq(v.side_push(0.0), 0.0, "letting go stops the cube")
	assert_eq(v.side_push(-1.0), -1.0, "a new Left press follows the screen: back")
	assert_eq(v.side_push(1.0), 1.0, "Right follows the screen: forward")
	v.free()


func test_no_carried_key_follows_the_screen() -> void:
	var v := BridgeView.new()
	v.right_is_forward = false
	assert_eq(v.side_push(1.0), -1.0)
	assert_eq(v.side_push(-1.0), 1.0)
	v.free()


func test_other_side_key_ends_the_carry() -> void:
	var v := BridgeView.new()
	v.right_is_forward = true
	v.carried_side = 1.0
	assert_eq(v.side_push(1.0), 1.0)
	assert_eq(v.side_push(-1.0), -1.0, "the other key is read from the screen")
	assert_eq(v.side_push(1.0), 1.0)
	v.free()
