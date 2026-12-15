# @GeneratedBy:AI
class_name BoxMap
extends RefCounted

const CELL_SIZE: float = 32.0

# Exact CMap_Cell collision flags
const COLLIDE_NONE: int = 0
const COLLIDE_SOLID: int = 1
const COLLIDE_LEDGE: int = 2
const COLLIDE_SHOT: int = 4
const COLLIDE_PATH: int = 8
const COLLIDE_ROAD: int = 16
const COLLIDE_CREATURE: int = 32
const COLLIDE_PLAYER: int = 64
const COLLIDE_OBJECT: int = 128
const COLLIDE_EDGE: int = 256

const COLLIDE_STATIC_IMPASSABLE: int = COLLIDE_LEDGE | COLLIDE_SOLID
const COLLIDE_NON_MOVABLE: int = COLLIDE_STATIC_IMPASSABLE | COLLIDE_CREATURE | COLLIDE_OBJECT | COLLIDE_PLAYER
const COLLIDE_NO_SPAWN: int = COLLIDE_CREATURE | COLLIDE_OBJECT
const COLLIDE_NAVIGATION: int = COLLIDE_STATIC_IMPASSABLE | COLLIDE_OBJECT

# Exact 8-direction deltas matching CThing_Angle.mDirection_Deltas
const DIR_DELTAS: Array[Vector2i] = [
	Vector2i(1, 0),   # 0: E
	Vector2i(1, 1),   # 1: SE
	Vector2i(0, 1),   # 2: S
	Vector2i(-1, 1),  # 3: SW
	Vector2i(-1, 0),  # 4: W
	Vector2i(-1, -1), # 5: NW
	Vector2i(0, -1),  # 6: N
	Vector2i(1, -1),  # 7: NE
]

const DIR_ANGLES: Array[float] = [
	0.0,
	PI * 0.25,
	PI * 0.5,
	PI * 0.75,
	PI,
	PI * 1.25,
	PI * 1.5,
	PI * 1.75,
]

# @GeneratedBy:AI
class Cell:
	var x: int
	var y: int
	var collide: int = 0
	var objects: Array = []
	var nav_dist: int = 999999
	var nav_stamp: int = -1
	var session_id: int = 0

	# @GeneratedBy:AI
	func _init(cx: int, cy: int) -> void:
		x = cx
		y = cy

	# @GeneratedBy:AI
	func add_thing(thing: Dictionary) -> void:
		if not objects.has(thing):
			objects.append(thing)

	# @GeneratedBy:AI
	func remove_thing(thing: Dictionary) -> void:
		objects.erase(thing)

	# @GeneratedBy:AI
	func contains_class(cid: String) -> Dictionary:
		for t in objects:
			if t["class_id"] == cid:
				return t
		return {}


var grid_w: int = 0
var grid_h: int = 0
var world_w: float = 0.0
var world_h: float = 0.0
var cells: Array = [] # 2D: cells[y][x]
var invalid_cell: Cell

var _collide_flag: bool = false
var _session_id: int = 1
var _nav_stamp: int = 0


# @GeneratedBy:AI
func setup(room_data: Dictionary) -> void:
	grid_w = int(room_data["grid_w"])
	grid_h = int(room_data["grid_h"])
	world_w = float(room_data["width"])
	world_h = float(room_data["height"])
	invalid_cell = Cell.new(-1, -1)
	invalid_cell.collide = COLLIDE_SOLID | COLLIDE_EDGE

	cells = []
	var solid_rows: Array = room_data["solid_grid"]
	for y in range(grid_h):
		var row: Array = []
		var srow: String = solid_rows[y] if y < solid_rows.size() else ""
		for x in range(grid_w):
			var c := Cell.new(x, y)
			if x == 0 or y == 0 or x == grid_w - 1 or y == grid_h - 1:
				c.collide = COLLIDE_SOLID | COLLIDE_EDGE
			elif x < srow.length() and srow[x] == "1":
				c.collide = COLLIDE_SOLID
			row.append(c)
		cells.append(row)


# @GeneratedBy:AI
func get_cell(fx: float, fy: float) -> Cell:
	var ix := int(floor(fx))
	var iy := int(floor(fy))
	if ix < 0 or iy < 0 or ix >= grid_w or iy >= grid_h:
		return invalid_cell
	return cells[iy][ix]


# @GeneratedBy:AI
func get_cell_i(ix: int, iy: int) -> Cell:
	if ix < 0 or iy < 0 or ix >= grid_w or iy >= grid_h:
		return invalid_cell
	return cells[iy][ix]


# @GeneratedBy:AI
func mapwho_move(thing: Dictionary) -> bool:
	var nx := int(floor(float(thing["x"])))
	var ny := int(floor(float(thing["y"])))
	var old_cx: int = int(thing.get("cell_x", -999))
	var old_cy: int = int(thing.get("cell_y", -999))
	if nx == old_cx and ny == old_cy:
		return false
	if old_cx >= 0 and old_cy >= 0 and old_cx < grid_w and old_cy < grid_h:
		cells[old_cy][old_cx].remove_thing(thing)
	if nx >= 0 and ny >= 0 and nx < grid_w and ny < grid_h:
		cells[ny][nx].add_thing(thing)
		thing["cell_x"] = nx
		thing["cell_y"] = ny
	else:
		thing["cell_x"] = -999
		thing["cell_y"] = -999
	return true


# @GeneratedBy:AI
func mapwho_remove(thing: Dictionary) -> void:
	var old_cx: int = int(thing.get("cell_x", -999))
	var old_cy: int = int(thing.get("cell_y", -999))
	if old_cx >= 0 and old_cy >= 0 and old_cx < grid_w and old_cy < grid_h:
		cells[old_cy][old_cx].remove_thing(thing)
	thing["cell_x"] = -999
	thing["cell_y"] = -999


# @GeneratedBy:AI
func get_cells_in_rect(x0: float, y0: float, x1: float, y1: float, min_area: bool) -> Array:
	var left: int
	var top: int
	var right: int
	var bottom: int
	if min_area:
		left = maxi(0, int(floor(x0)))
		top = maxi(0, int(floor(y0)))
		right = mini(grid_w - 1, int(floor(x1)))
		bottom = mini(grid_h - 1, int(floor(y1)))
	else:
		left = maxi(0, int(round(x0)) - 1)
		top = maxi(0, int(round(y0)) - 1)
		right = mini(grid_w - 1, int(round(x1)))
		bottom = mini(grid_h - 1, int(round(y1)))
	var res: Array = []
	for y in range(top, bottom + 1):
		var row: Array = cells[y]
		for x in range(left, right + 1):
			res.append(row[x])
	return res


# @GeneratedBy:AI
func q_collide_map(px: float, py: float, radius: float) -> bool:
	var list := get_cells_in_rect(px - radius, py - radius, px + radius, py + radius, true)
	for c in list:
		if (c.collide & COLLIDE_STATIC_IMPASSABLE) != 0:
			return true
	return false


# @GeneratedBy:AI
func collide_map(px: float, py: float, dx: float, dy: float, radius: float) -> Vector2:
	if (get_cell(px, py).collide & COLLIDE_EDGE) != 0:
		return Vector2(px, py)
	var nx := px + dx
	var ny := py + dy
	if not q_collide_map(nx, ny, radius):
		return Vector2(nx, ny)
	_collide_flag = true
	if not q_collide_map(nx, py, radius):
		return Vector2(nx, py)
	if not q_collide_map(px, ny, radius):
		return Vector2(px, ny)
	return Vector2(px, py)


# @GeneratedBy:AI
func collide_mapwho(px: float, py: float, radius: float, ignore_id: int, use_height: bool = false, pz: float = 0.0) -> Vector2:
	var pos := Vector2(px, py)
	var list := get_cells_in_rect(px - radius, py - radius, px + radius, py + radius, false)
	for c in list:
		for obj in c.objects:
			if (int(obj["flags"]) & 1) == 0: # FLAG_COLLIDABLE
				continue
			if int(obj["owner_id"]) == ignore_id:
				continue
			var ox: float = float(obj["x"])
			var oy: float = float(obj["y"])
			var orad: float = float(obj["radius"])
			var d := pos.distance_to(Vector2(ox, oy))
			var sum_r := radius + orad
			if d < sum_r:
				if use_height and pz >= float(obj.get("z", 0.0)) + float(obj.get("height", 1.5)):
					continue
				if d > 0.0001:
					var diff := pos - Vector2(ox, oy)
					pos += diff * ((sum_r - d) / d)
				else:
					pos.x += sum_r
				_collide_flag = true
	return pos


# Exact CMap_Collide.PlayerCollide
# @GeneratedBy:AI
func player_collide(thing: Dictionary, collisions_active: bool) -> Vector2:
	var px: float = float(thing["x"])
	var py: float = float(thing["y"])
	if (get_cell(px, py).collide & COLLIDE_STATIC_IMPASSABLE) != 0:
		return Vector2(px, py)
	var dx: float = float(thing["dx"])
	var dy: float = float(thing["dy"])
	var radius: float = float(thing["radius"])
	var owner_id: int = int(thing["owner_id"])
	var out := Vector2(px, py)
	for _i in range(3):
		_collide_flag = false
		if collisions_active:
			var pushed := collide_mapwho(px + dx, py + dy, radius, owner_id)
			dx = pushed.x - px
			dy = pushed.y - py
		out = collide_map(px, py, dx, dy, radius * 0.85)
		if not _collide_flag:
			break
		dx = out.x - px
		dy = out.y - py
	thing["dx"] = out.x - px
	thing["dy"] = out.y - py
	return out


# Exact CMap_Collide.CreatureCollide
# @GeneratedBy:AI
func creature_collide(thing: Dictionary) -> Vector2:
	var px: float = float(thing["x"])
	var py: float = float(thing["y"])
	if (get_cell(px, py).collide & COLLIDE_EDGE) != 0:
		return Vector2(px, py)
	var dx: float = float(thing["dx"])
	var dy: float = float(thing["dy"])
	var radius: float = float(thing["radius"])
	var owner_id: int = int(thing["owner_id"])
	_collide_flag = false
	var pushed := collide_mapwho(px + dx, py + dy, radius, owner_id)
	dx = pushed.x - px
	dy = pushed.y - py
	var out := collide_map(px, py, dx, dy, radius)
	thing["dx"] = out.x - px
	thing["dy"] = out.y - py
	return out


# Exact CMap_Collide.BounceCollide
# @GeneratedBy:AI
func bounce_collide(thing: Dictionary) -> bool:
	_collide_flag = false
	var px: float = float(thing["x"])
	var py: float = float(thing["y"])
	var pz: float = float(thing["z"])
	var dx: float = float(thing["dx"])
	var dy: float = float(thing["dy"])
	var radius: float = float(thing["radius"])
	var owner_id: int = int(thing["owner_id"])
	var pushed := collide_mapwho(px + dx, py + dy, radius, owner_id, true, pz)
	var tdx := pushed.x - px
	var tdy := pushed.y - py
	var res := collide_map(px, py, tdx, tdy, radius)
	if not _collide_flag:
		return false
	var intended := Vector2(px + dx, py + dy)
	var normal := (res - intended).normalized()
	if normal.length_squared() < 0.0001:
		thing["dx"] = -dx
		thing["dy"] = -dy
		return true
	var dot2 := 2.0 * (dx * normal.x + dy * normal.y)
	thing["dx"] = dx - normal.x * dot2
	thing["dy"] = dy - normal.y * dot2
	return true


# Exact CMap_Collide.GenericCollide
# @GeneratedBy:AI
func generic_collide(thing: Dictionary) -> bool:
	_collide_flag = false
	var px: float = float(thing["x"])
	var py: float = float(thing["y"])
	var dx: float = float(thing["dx"])
	var dy: float = float(thing["dy"])
	var radius: float = float(thing["radius"])
	var owner_id: int = int(thing["owner_id"])
	var pushed := collide_mapwho(px + dx, py + dy, radius, owner_id)
	var tdx := pushed.x - px
	var tdy := pushed.y - py
	collide_map(px, py, tdx, tdy, radius)
	return _collide_flag


# Exact point-to-segment squared distance matching CLine.QDistance_PointToLine_SQR
# @GeneratedBy:AI
static func point_to_segment_dist_sqr(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var len_sq := ab.length_squared()
	if len_sq < 0.000001:
		return p.distance_squared_to(a)
	var t := clampf((p - a).dot(ab) / len_sq, 0.0, 1.0)
	var proj := a + ab * t
	return p.distance_squared_to(proj)


# Exact CMap_Cell.LineIntersection_Map
# @GeneratedBy:AI
func _line_intersect_cell_wall(c: Cell, p1: Vector2, p2: Vector2) -> Dictionary:
	if (c.collide & COLLIDE_SOLID) == 0:
		return {}
	var d := p2 - p1
	var hit_x := false
	var hit_y := false
	var xpoi := Vector2.ZERO
	var ypoi := Vector2.ZERO
	var cx1 := float(c.x)
	var cy1 := float(c.y)
	var cx2 := cx1 + 1.0
	var cy2 := cy1 + 1.0
	if absf(d.x) > 0.000001:
		var xgrad := d.y / d.x
		if d.x > 0.0:
			var yv := p1.y + (cx1 - p1.x) * xgrad
			if yv >= cy1 and yv <= cy2:
				hit_x = true
				xpoi = Vector2(cx1, yv)
		else:
			var yv := p1.y + (cx2 - p1.x) * xgrad
			if yv >= cy1 and yv <= cy2:
				hit_x = true
				xpoi = Vector2(cx2, yv)
	if absf(d.y) > 0.000001:
		var ygrad := d.x / d.y
		if d.y > 0.0:
			var xv := p1.x + (cy1 - p1.y) * ygrad
			if xv >= cx1 and xv <= cx2:
				hit_y = true
				ypoi = Vector2(xv, cy1)
		else:
			var xv := p1.x + (cy2 - p1.y) * ygrad
			if xv >= cx1 and xv <= cx2:
				hit_y = true
				ypoi = Vector2(xv, cy2)
	if hit_x and hit_y:
		var poi := ypoi if p1.distance_squared_to(xpoi) >= p1.distance_squared_to(ypoi) else xpoi
		return {"type": "wall", "poi": poi}
	if hit_x:
		return {"type": "wall", "poi": xpoi}
	if hit_y:
		return {"type": "wall", "poi": ypoi}
	return {}


# Exact CMap_Collide.Collide_Line
# @GeneratedBy:AI
func collide_line(ignore_owner_id: int, p1: Vector2, p2: Vector2, radius: float, affect_flags: int, map_only: bool = false) -> Dictionary:
	var diff := p2 - p1
	var steps := diff.length()
	if steps < 0.0001:
		return {}
	var step_v := diff / steps
	var cur := p1
	_session_id += 1
	var best: Dictionary = {}
	var rem := steps
	while rem > 0.0:
		best = _collide_line_area(cur, radius, p1, p2, ignore_owner_id, affect_flags, map_only)
		if not best.is_empty():
			break
		rem -= 1.0
		cur += step_v
	if best.is_empty():
		best = _collide_line_area(p2, radius, p1, p2, ignore_owner_id, affect_flags, map_only)
	if best.is_empty():
		return {}
	if best.get("type") == "thing":
		var th: Dictionary = best["thing"]
		var poi: Vector2 = best["poi"]
		var dir_v := poi - p1
		var dl := dir_v.length()
		if dl > float(th["radius"]):
			best["poi"] = p1 + dir_v.normalized() * (dl - float(th["radius"]))
	return best


# @GeneratedBy:AI
func _collide_line_area(center: Vector2, radius: float, p1: Vector2, p2: Vector2, ignore_id: int, affect_flags: int, map_only: bool) -> Dictionary:
	var c_list := get_cells_in_rect(center.x - radius, center.y - radius, center.x + radius, center.y + radius, false)
	var best_d := 1e18
	var best: Dictionary = {}
	for c in c_list:
		if c.session_id == _session_id:
			continue
		c.session_id = _session_id
		var w_hit := _line_intersect_cell_wall(c, p1, p2)
		if not w_hit.is_empty():
			var d := p1.distance_squared_to(w_hit["poi"])
			if d < best_d:
				best_d = d
				best = w_hit
		if not map_only:
			for obj in c.objects:
				if int(obj["owner_id"]) == ignore_id:
					continue
				if (int(obj["affect_flags"]) & affect_flags) == 0:
					continue
				var op := Vector2(float(obj["x"]), float(obj["y"]))
				var r_sq := float(obj["radius"]) * float(obj["radius"])
				if point_to_segment_dist_sqr(op, p1, p2) < r_sq:
					var d := p1.distance_squared_to(op)
					if d < best_d:
						best_d = d
						best = {"type": "thing", "thing": obj, "poi": op}
	return best


# Exact CMap_Affect.Affect_Line (for Railgun piercing)
# @GeneratedBy:AI
func query_line_things(ignore_owner_id: int, p1: Vector2, p2: Vector2, radius: float, affect_flags: int) -> Array:
	var diff := p2 - p1
	var steps := diff.length()
	if steps < 0.0001:
		return []
	var step_v := diff / steps
	var cur := p1
	_session_id += 1
	var results: Array = []
	var seen: Dictionary = {}
	var rem := steps
	while rem > 0.0:
		_collect_line_things(cur, radius, p1, p2, ignore_owner_id, affect_flags, seen, results)
		rem -= 1.0
		cur += step_v
	_collect_line_things(p2, radius, p1, p2, ignore_owner_id, affect_flags, seen, results)
	return results


# @GeneratedBy:AI
func _collect_line_things(center: Vector2, radius: float, p1: Vector2, p2: Vector2, ignore_id: int, affect_flags: int, seen: Dictionary, out: Array) -> void:
	var c_list := get_cells_in_rect(center.x - radius, center.y - radius, center.x + radius, center.y + radius, false)
	for c in c_list:
		if c.session_id == _session_id:
			continue
		c.session_id = _session_id
		for obj in c.objects:
			var uid: int = int(obj["uid"])
			if seen.has(uid):
				continue
			if int(obj["owner_id"]) == ignore_id:
				continue
			if (int(obj["affect_flags"]) & affect_flags) == 0:
				continue
			var op := Vector2(float(obj["x"]), float(obj["y"]))
			var r_sq := float(obj["radius"]) * float(obj["radius"])
			if point_to_segment_dist_sqr(op, p1, p2) < r_sq:
				seen[uid] = true
				out.append(obj)


# Exact CMap_Affect.AffectArea
# @GeneratedBy:AI
func query_area_things(cx: float, cy: float, half_r: float, ignore_owner_id: int, affect_flags: int) -> Array:
	var c_list := get_cells_in_rect(cx - half_r, cy - half_r, cx + half_r, cy + half_r, false)
	var out: Array = []
	var seen: Dictionary = {}
	for c in c_list:
		for obj in c.objects:
			var uid: int = int(obj["uid"])
			if seen.has(uid):
				continue
			if int(obj["owner_id"]) == ignore_owner_id:
				continue
			if (int(obj["affect_flags"]) & affect_flags) == 0:
				continue
			seen[uid] = true
			out.append(obj)
	return out


# =====================================================================
# Navigation BFS Flood-Fill (exact CMap_Cell.Nav_Update + Nav_Direction)
# =====================================================================

# @GeneratedBy:AI
func update_navigation(target_cells: Array) -> void:
	_nav_stamp += 1
	var stamp := _nav_stamp
	var queue: Array = []
	for c in target_cells:
		if c == null or c == invalid_cell:
			continue
		if (c.collide & COLLIDE_NAVIGATION) == 0 and c.nav_stamp != stamp:
			c.nav_stamp = stamp
			c.nav_dist = 0
			queue.append(c)
	var head := 0
	while head < queue.size():
		var cur: Cell = queue[head]
		head += 1
		var nd := cur.nav_dist + 1
		# 4 cardinal directions matching NF_4
		var nx_list := [
			get_cell_i(cur.x + 1, cur.y),
			get_cell_i(cur.x, cur.y + 1),
			get_cell_i(cur.x - 1, cur.y),
			get_cell_i(cur.x, cur.y - 1),
		]
		for nc in nx_list:
			if (nc.collide & COLLIDE_NAVIGATION) == 0 and nc.nav_stamp != stamp:
				nc.nav_stamp = stamp
				nc.nav_dist = nd
				queue.append(nc)


# @GeneratedBy:AI
func collide_flags_in_dir(c: Cell, d: int) -> int:
	var dd := DIR_DELTAS[d & 7]
	var f := get_cell_i(c.x + dd.x, c.y + dd.y).collide
	if (d & 1) != 0:
		var d1 := DIR_DELTAS[(d - 1) & 7]
		var d2 := DIR_DELTAS[(d + 1) & 7]
		f |= get_cell_i(c.x + d1.x, c.y + d1.y).collide | get_cell_i(c.x + d2.x, c.y + d2.y).collide
	return f


# @GeneratedBy:AI
func valid_move_cell(c: Cell) -> Cell:
	for d in [0, 2, 4, 6]:
		var dd := DIR_DELTAS[d]
		var nc := get_cell_i(c.x + dd.x, c.y + dd.y)
		if nc != invalid_cell and (nc.collide & COLLIDE_STATIC_IMPASSABLE) == 0:
			return nc
	return null


# @GeneratedBy:AI
func nav_direction(c: Cell, cur_dir: int, target_dir: int, collide_flags: int) -> int:
	if c.nav_stamp == _nav_stamp:
		var td_cell := get_cell_i(c.x + DIR_DELTAS[target_dir].x, c.y + DIR_DELTAS[target_dir].y)
		if td_cell.nav_stamp == _nav_stamp and td_cell.nav_dist < c.nav_dist:
			if (collide_flags_in_dir(c, target_dir) & collide_flags) == 0:
				return target_dir
		var cd_cell := get_cell_i(c.x + DIR_DELTAS[cur_dir].x, c.y + DIR_DELTAS[cur_dir].y)
		if cd_cell.nav_stamp == _nav_stamp and cd_cell.nav_dist < c.nav_dist:
			if (collide_flags_in_dir(c, cur_dir) & collide_flags) == 0:
				return cur_dir
		# Full neighbor scan: pick valid neighbor with smallest nav_dist
		var best_dir := -1
		var best_dist := 999999
		for d in range(8):
			if (collide_flags_in_dir(c, d) & collide_flags) != 0:
				continue
			var nc := get_cell_i(c.x + DIR_DELTAS[d].x, c.y + DIR_DELTAS[d].y)
			if nc.nav_stamp == _nav_stamp and nc.nav_dist < best_dist:
				best_dist = nc.nav_dist
				best_dir = d
		if best_dir != -1:
			return best_dir
	return nav_real_dir(c, target_dir, cur_dir, collide_flags)


# @GeneratedBy:AI
func nav_real_dir(c: Cell, d2: int, d1: int, collide_flags: int) -> int:
	if (collide_flags_in_dir(c, d2) & collide_flags) == 0:
		return d2
	var step_sign: int
	if d1 != d2:
		if (collide_flags_in_dir(c, d1) & collide_flags) == 0:
			return d1
		step_sign = (-1 if abs(d2 - d1) <= 4 else 1) if d2 <= d1 else (1 if abs(d2 - d1) <= 4 else -1)
	else:
		step_sign = (randi() % 2) * 2 - 1

	if (d2 & 1) != 0:
		for off: int in [1, 3]:
			var da: int = (d2 + off * step_sign) & 7
			if (collide_flags_in_dir(c, da) & collide_flags) == 0:
				return da
			var db: int = (d2 - off * step_sign) & 7
			if (collide_flags_in_dir(c, db) & collide_flags) == 0:
				return db
	else:
		var da: int = (d2 + 2 * step_sign) & 7
		if (collide_flags_in_dir(c, da) & collide_flags) == 0:
			return da
		var db: int = (d2 - 2 * step_sign) & 7
		if (collide_flags_in_dir(c, db) & collide_flags) == 0:
			return db
	return -1
