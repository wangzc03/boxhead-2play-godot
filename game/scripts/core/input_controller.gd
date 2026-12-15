# @GeneratedBy:AI
class_name InputController
extends RefCounted

# @GeneratedBy:AI
class KeyState:
	var keycode: int = 0
	var alt_keycode: int = 0
	var is_down_flag: bool = false
	var pressed_latch: bool = false
	var released_latch: bool = false
	var time_pressed_ms: int = 0
	var time_down_ms: int = 0
	var time_released_ms: int = 0

	# @GeneratedBy:AI
	func _init(kc: int, alt_kc: int = 0) -> void:
		keycode = kc
		alt_keycode = alt_kc

	# @GeneratedBy:AI
	func is_down() -> bool:
		var d := keycode != 0 and Input.is_physical_key_pressed(keycode)
		if not d and keycode != 0:
			d = Input.is_key_pressed(keycode)
		if not d and alt_keycode != 0:
			d = Input.is_physical_key_pressed(alt_keycode) or Input.is_key_pressed(alt_keycode)
		return d

	# @GeneratedBy:AI
	func update(now_ms: int) -> void:
		if is_down():
			if not is_down_flag:
				is_down_flag = true
				time_down_ms = now_ms
				if not pressed_latch:
					pressed_latch = true
					time_pressed_ms = now_ms
		elif is_down_flag:
			is_down_flag = false
			released_latch = true
			time_released_ms = now_ms

	# @GeneratedBy:AI
	func consume_pressed() -> bool:
		if pressed_latch:
			pressed_latch = false
			return true
		return false

	# @GeneratedBy:AI
	func consume_released() -> bool:
		if released_latch:
			released_latch = false
			pressed_latch = false
			return true
		return false

	# @GeneratedBy:AI
	func renew() -> void:
		released_latch = false
		pressed_latch = false
		is_down_flag = false


var keys: Dictionary = {}


# @GeneratedBy:AI
func setup(single_player: bool) -> void:
	keys.clear()
	var p1 := SaveData.p1_keys
	var p2 := SaveData.p2_keys
	keys["p1_up"] = KeyState.new(int(p1["up"]))
	keys["p1_down"] = KeyState.new(int(p1["down"]))
	keys["p1_left"] = KeyState.new(int(p1["left"]))
	keys["p1_right"] = KeyState.new(int(p1["right"]))
	# Single-player allows BOTH P1 fire key (/) AND Spacebar, matching CThing_Creature_Player.as L139!
	keys["p1_fire"] = KeyState.new(int(p1["fire"]), KEY_SPACE if single_player else 0)
	keys["p1_next"] = KeyState.new(int(p1["next_weapon"]))
	keys["p1_prev"] = KeyState.new(int(p1["prev_weapon"]))

	# In Single Player, also allow WASD as optional convenience ONLY if not conflicting?
	# Keep 1:1 original bindings from SaveData; players can rebind in Controls menu anytime.
	keys["p2_up"] = KeyState.new(int(p2["up"]))
	keys["p2_down"] = KeyState.new(int(p2["down"]))
	keys["p2_left"] = KeyState.new(int(p2["left"]))
	keys["p2_right"] = KeyState.new(int(p2["right"]))
	keys["p2_fire"] = KeyState.new(int(p2["fire"]))
	keys["p2_next"] = KeyState.new(int(p2["next_weapon"]))
	keys["p2_prev"] = KeyState.new(int(p2["prev_weapon"]))

	keys["pause"] = KeyState.new(KEY_P, KEY_ESCAPE)
	for i in range(10):
		var kc := KEY_0 + i
		keys["select_%d" % i] = KeyState.new(kc)


# @GeneratedBy:AI
func poll() -> void:
	var now_ms := Time.get_ticks_msec()
	for k in keys.values():
		k.update(now_ms)


# @GeneratedBy:AI
func get_key(id: String) -> KeyState:
	return keys.get(id)
