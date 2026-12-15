# @GeneratedBy:AI
extends Node

const CHARACTER_IDS: Array[String] = ["swat", "bond", "gijoe", "bambo"]
const CHARACTER_NAMES: Array[String] = ["BON", "BIND", "BERT", "BAMBO"]

var actors_meta: Dictionary = {}
var sprites_meta: Dictionary = {}
var rooms_list: Array = []
var p_factor: float = -0.70710678

var _tex_cache: Dictionary = {}
var _img_cache: Dictionary = {}


# @GeneratedBy:AI
func _ready() -> void:
	_load_metadata()


# @GeneratedBy:AI
func _load_metadata() -> void:
	var am = _read_json("res://assets/actors/actors_meta.json")
	if typeof(am) == TYPE_DICTIONARY:
		p_factor = float(am.get("p_factor", -0.70710678))
		actors_meta = am.get("actors", {})

	var sm = _read_json("res://assets/sprites/sprites_meta.json")
	if typeof(sm) == TYPE_DICTIONARY:
		sprites_meta = sm

	var rm = _read_json("res://assets/rooms/rooms.json")
	if typeof(rm) == TYPE_DICTIONARY:
		rooms_list = rm.get("rooms", [])


# @GeneratedBy:AI
func _read_json(path: String):
	if not FileAccess.file_exists(path):
		push_error("AssetDB missing json: " + path)
		return null
	var f := FileAccess.open(path, FileAccess.READ)
	var text := f.get_as_text()
	f.close()
	return JSON.parse_string(text)


# @GeneratedBy:AI
func get_tex(res_path: String) -> Texture2D:
	if _tex_cache.has(res_path):
		return _tex_cache[res_path]
	var tex: Texture2D = null
	if ResourceLoader.exists(res_path):
		tex = load(res_path)
	if tex == null:
		var img := get_img(res_path)
		if img:
			tex = ImageTexture.create_from_image(img)
	_tex_cache[res_path] = tex
	return tex


# @GeneratedBy:AI
func get_img(res_path: String) -> Image:
	if _img_cache.has(res_path):
		return _img_cache[res_path]
	var img: Image = null
	if ResourceLoader.exists(res_path):
		var res = load(res_path)
		if res is Texture2D:
			img = res.get_image()
		elif res is Image:
			img = res
	if img == null:
		var abs_p := ProjectSettings.globalize_path(res_path)
		if FileAccess.file_exists(abs_p):
			img = Image.load_from_file(abs_p)
	if img != null and img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	_img_cache[res_path] = img
	return img


# @GeneratedBy:AI
func get_actor_anim(actor_id: String, anim_key: String) -> Dictionary:
	var a_dict: Dictionary = actors_meta.get(actor_id, {})
	if a_dict.has(anim_key):
		return a_dict[anim_key]
	# Mimic rules from CThing_Creature_Player.GetCollection
	if anim_key.ends_with("walk") and a_dict.has("walk"):
		return a_dict["walk"]
	if anim_key.ends_with("stand") and a_dict.has("stand"):
		return a_dict["stand"]
	return a_dict.get("stand", {})


# @GeneratedBy:AI
func get_sprite_meta(sprite_key: String) -> Dictionary:
	return sprites_meta.get(sprite_key, {})


# @GeneratedBy:AI
func get_room_data(room_index: int) -> Dictionary:
	if rooms_list.is_empty():
		return {}
	return rooms_list[clampi(room_index, 0, rooms_list.size() - 1)]


# @GeneratedBy:AI
func get_level_icon(room_index: int) -> Texture2D:
	var path := "res://assets/ui/level_icons/room_%04d.png" % (clampi(room_index, 0, 17) + 1)
	return get_tex(path)


# @GeneratedBy:AI
func get_portrait(char_index: int) -> Texture2D:
	var cid := CHARACTER_IDS[clampi(char_index, 0, 3)]
	return get_tex("res://assets/ui/portraits/%s.png" % cid)


# @GeneratedBy:AI
func get_winner_portrait(char_index: int) -> Texture2D:
	var cid := CHARACTER_IDS[clampi(char_index, 0, 3)]
	return get_tex("res://assets/ui/winners/%s.png" % cid)


# @GeneratedBy:AI
func get_ui_tex(filename: String) -> Texture2D:
	return get_tex("res://assets/ui/" + filename)


# @GeneratedBy:AI
func get_intro_meta() -> Dictionary:
	var m = _read_json("res://assets/ui/intro/intro_meta.json")
	return m if typeof(m) == TYPE_DICTIONARY else {}
