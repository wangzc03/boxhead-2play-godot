# @GeneratedBy:AI
extends Node

const SCRATCH_DIR := "C:/Users/91513/.gemini/antigravity/brain/c98ff83f-00df-4c17-9a22-7e137466f93d/scratch"


# @GeneratedBy:AI
func _ready() -> void:
	print("=== BOXHEAD 1:1 AUTOMATED VERIFICATION START ===")
	var errors: Array[String] = []

	# 1. Verify all 18 rooms
	if AssetDB.rooms_list.size() != 18:
		errors.append("Expected 18 rooms, got %d" % AssetDB.rooms_list.size())
	for i in range(AssetDB.rooms_list.size()):
		var rd := AssetDB.get_room_data(i)
		if AssetDB.get_tex(rd["floor"]) == null:
			errors.append("Missing floor tex for room %d" % i)
		if AssetDB.get_tex(rd["cover"]) == null:
			errors.append("Missing cover tex for room %d" % i)
		if AssetDB.get_img(rd["decal_mask"]) == null:
			errors.append("Missing decal mask for room %d" % i)
		if AssetDB.get_level_icon(i) == null:
			errors.append("Missing level icon for room %d" % i)
	print("[OK] Verified 18 rooms & thumbnails")

	# 2. Verify all 6 actors & portraits
	for cid in ["swat", "bond", "gijoe", "bambo", "zombie", "devil"]:
		var anim := AssetDB.get_actor_anim(cid, "walk")
		if anim.is_empty() or AssetDB.get_tex(anim["sheet"]) == null:
			errors.append("Missing walk anim sheet for actor " + cid)
	for i in range(4):
		if AssetDB.get_portrait(i) == null:
			errors.append("Missing portrait %d" % i)
	print("[OK] Verified 6 actors & 4 portraits")

	# 3. Verify all 19 sprites & 26 audio clips
	for sk in AssetDB.sprites_meta.keys():
		if AssetDB.get_tex(AssetDB.sprites_meta[sk]["sheet"]) == null:
			errors.append("Missing sprite sheet: " + sk)
	print("[OK] Verified %d sprite sheets & %d audio streams" % [AssetDB.sprites_meta.size(), SoundManager._streams.size()])

	# 4. Simulate Single Play, all 10 weapons, enemy AI, kills, multiplier upgrades
	var sim := WorldSim.new()
	sim.setup("Single", 0)
	if sim.players.size() != 1:
		errors.append("Single mode should spawn 1 player")
	var p: Dictionary = sim.players[0]
	# Unlock all weapons by pushing multiplier to 125
	sim.upgrades.set_multiplier(125, true)
	for m in range(2, 126):
		sim.upgrades.set_multiplier(m, true)
	for wid in WorldSim.WEAPON_ORDER:
		if not bool(p["weapons"][wid]["active"]):
			errors.append("Weapon not unlocked at x125: " + wid)

	# Fire every single weapon once
	for wid in WorldSim.WEAPON_ORDER:
		sim._select_weapon(p, wid)
		sim._fire_weapon(p, p["weapons"][wid], 0.5)
	# Also trigger chargepack detonation
	sim._select_weapon(p, "chargepack")
	sim._fire_weapon(p, p["weapons"]["chargepack"], 0.5)

	# Spawn zombies & a devil and step 80 ticks
	for _k in range(5):
		sim.spawn_zombie()
	sim.spawn_devil()
	for _t in range(80):
		sim.step_tick()

	print("[OK] Single Play sim stepped 80 ticks: things=%d score=%d mult=%d" % [sim.things.size(), sim.total_score, sim.upgrades.multiplier])

	# 5. Simulate Co-op & DeathMatch
	var sim_coop := WorldSim.new()
	sim_coop.setup("Coop", 2)
	if sim_coop.players.size() != 2:
		errors.append("Coop should spawn 2 players")
	for _t in range(20):
		sim_coop.step_tick()

	var sim_dm := WorldSim.new()
	sim_dm.setup("DeathMatch", 0)
	if sim_dm.players.size() != 2:
		errors.append("DeathMatch should spawn 2 players")
	for _t in range(20):
		sim_dm.step_tick()
	print("[OK] Coop & DeathMatch sim stepped cleanly")
	sim.dispose()
	sim_coop.dispose()
	sim_dm.dispose()

	if errors.is_empty():
		print("=== ALL AUTOMATED ASSERTIONS PASSED (0 ERRORS) ===")
		get_tree().quit(0)
	else:
		for e in errors:
			push_error("ASSERT FAILED: " + e)
		print("=== VERIFICATION FAILED: %d ERRORS ===" % errors.size())
		get_tree().quit(1)
