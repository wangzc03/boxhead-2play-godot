# @GeneratedBy:AI
extends Node

const OUT_DIR := "C:/Users/91513/.gemini/antigravity/brain/c98ff83f-00df-4c17-9a22-7e137466f93d/scratch"


# @GeneratedBy:AI
func _ready() -> void:
	var app = load("res://scenes/main.tscn").instantiate()
	add_child(app)

	# -1) Preloader Screen (LOADING at 85% + LOADED! at 100%)
	await _wait_frames(2)
	app._preloader_elapsed = 0.96
	app._set_preloader_progress(0.85)
	await _wait_frames(2)
	_snap("v6_preloader_loading.png")
	app._preloader_elapsed = 1.25
	app._set_preloader_progress(1.0)
	await _wait_frames(2)
	_snap("v6_preloader_loaded.png")

	# 0a) Intro Sequence 1 (Sean Cooper at frame 100 — 4x crisp shader logo!)
	app._show_intro()
	await _wait_frames(2)
	if app._intro_view != null:
		app._intro_view._seq_idx = 0
		app._intro_view._last_frame = 100
		app._intro_view._sync_visuals()
		app._intro_view.queue_redraw()
	await _wait_frames(2)
	_snap("v3_intro_sc.png")

	# 0b) Intro Sequence 2 (Crazy Monkey Games at frame 55)
	if app._intro_view != null:
		app._intro_view._seq_idx = 1
		app._intro_view._last_frame = 55
		app._intro_view._sync_visuals()
		app._intro_view.queue_redraw()
	await _wait_frames(2)
	_snap("v3_intro_cmg.png")

	# 1) Main Menu (also simulate hovering COOPERATIVE to verify exact soft Gaussian Blur + DropShadow!)
	app._show_main_menu()
	await _wait_frames(3)
	_snap("v3_main_menu.png")

	# Hover COOPERATIVE button (2nd MainMenuJitterBtn)
	var jbtns: Array = []
	for c in app.ui_root.get_children():
		if c is TextureRect and c.has_method("set_hovered"):
			jbtns.append(c)
	if jbtns.size() >= 2:
		jbtns[1].set_hovered(true)
	await _wait_frames(3)
	_snap("v4_menu_hover.png")

	# Mid-transition cross-fade check (Main Menu -> Select World at 50% alpha!)
	app.current_mode = "Single"
	app._transition_to(app._show_select_world)
	app._trans_alpha = 0.50
	app._trans_rect.modulate = Color(1.0, 1.0, 1.0, 0.50)
	await _wait_frames(2)
	_snap("v4_crossfade.png")
	app._is_transitioning = false
	app._trans_rect.visible = false
	app._show_main_menu()

	# 1b) Instructions Modal (Vibecoding credit + CMG guide + GitHub icon, ZERO overflow!)
	app._open_instructions_modal()
	await _wait_frames(3)
	_snap("v3_instructions.png")

	# 2) Select World (Single Play -> 3/18 MAZEY, Bambo! Matches user's Image 3 comparison!)
	SaveData.p1_character_index = 3
	SaveData.level_index_single = 2
	app.current_mode = "Single"
	app._show_select_world()
	await _wait_frames(3)
	_snap("v3_select_world.png")
	SaveData.level_index_single = 8

	# 2b) Select World (DeathMatch -> verify "OBJECTIVE KILL EACH OTHER" + subtitle!)
	app.current_mode = "DeathMatch"
	app._show_select_world()
	await _wait_frames(3)
	_snap("v5_select_dm.png")

	# 2c) Empty Highscores Modal (verify clean centered empty-state text!)
	app.current_mode = "Single"
	app._show_select_world()
	var saved_hs := SaveData.highscores.duplicate(true)
	SaveData.highscores.erase("Single_8")
	app._open_highscores_modal("Single", 8)
	await _wait_frames(3)
	_snap("v5_highscores_empty.png")
	SaveData.highscores = saved_hs
	app._show_select_world()

	# 3) Controls Modal
	app._open_controls_modal()
	await _wait_frames(3)
	_snap("v2_controls.png")

	# 4) Options Modal
	app._show_select_world()
	SaveData.difficulty = 2 # Expert (matching user screenshot!)
	SaveData.game_amount = 3 # First to 50 (matching user screenshot!)
	app._open_options_modal()
	await _wait_frames(3)
	_snap("v2_options.png")
	SaveData.difficulty = 0
	SaveData.game_amount = 1

	# 5) Live Combat in BIG BOXY (Room 8) with Bambo firing Shotgun + x23 ring + zombies + barrels!
	SaveData.p1_character_index = 3
	SaveData.devils_active = true
	app._start_game("Single", 8)
	var sim: WorldSim = app.sim
	for m in range(2, 24):
		sim.upgrades.set_multiplier(m, false)
	sim.total_score = 14400
	var p: Dictionary = sim.players[0]
	p["invincible"] = 0
	p["x"] = 6.5
	p["y"] = 4.5
	p["angle"] = 0.0
	p["anim_key"] = "shotgunstand"
	sim.map.mapwho_move(p)
	sim._select_weapon(p, "shotgun")
	sim.hud_messages.clear()

	# Place zombies in right lane just like Ruffle Image 6!
	for zp in [Vector2(9.2, 3.6), Vector2(10.0, 5.2), Vector2(12.8, 3.8), Vector2(12.8, 5.2), Vector2(15.5, 4.5), Vector2(18.0, 6.2)]:
		var z := sim._create_zombie(zp)
		z["angle"] = PI
		z["state"] = "GOTO_PLAYER"
		z["anim_key"] = "walk"
	sim._flush_pending()
	sim.has_last_track = false
	sim._update_cameras()
	# Fire shotgun and step 1 tick so bullets run Process_Init & draw clipped whisper-faint lines!
	sim._fire_weapon(p, p["weapons"]["shotgun"], 0.0)
	sim.step_tick()
	sim.has_last_track = false
	sim._update_cameras()
	sim.brightness = 0.0
	app.renderer.refresh_draw()
	await _wait_frames(3)
	_snap("v2_ingame_big_boxy_shotgun.png")

	# 6) Live BOXY (Room 0) matching user's Image 5 (timer at ~55% so coral dot sits at bottom of U-track!)
	app._start_game("Single", 0)
	sim = app.sim
	for m in range(2, 28):
		sim.upgrades.set_multiplier(m, false)
	sim.upgrades.multiplier_tick = int(float(sim.upgrades.multiplier_tick_total) * 0.55)
	p = sim.players[0]
	p["invincible"] = 0
	p["x"] = 8.5
	p["y"] = 8.5
	p["angle"] = 0.0
	sim.map.mapwho_move(p)
	sim.hud_messages.clear()
	for zp in [Vector2(10.5, 4.5), Vector2(11.5, 4.2), Vector2(10.5, 13.5), Vector2(11.5, 13.2)]:
		var z := sim._create_zombie(zp)
		z["angle"] = PI * 0.5
		z["state"] = "GOTO_PLAYER"
		z["anim_key"] = "walk"
	sim.step_tick()
	app.renderer.refresh_draw()
	await _wait_frames(3)
	_snap("v2_ingame_boxy.png")

	# 7) Pause Screen (Terracotta + 3-col Upgrade List — check centered vertical alignment!)
	sim.paused = true
	app._sync_pause_overlay()
	await _wait_frames(3)
	_snap("v2_pause.png")

	# 8) DeathMatch Split-Screen Stress Test (reproducing user's Image 3: P1 right past P2's right edge!)
	SaveData.p1_character_index = 2 # BERT (GI Joe)
	SaveData.p2_character_index = 0 # BON (SWAT)
	SaveData.dm_view_side = 1 # P2 left, P1 right (exact Image 3!)
	app._start_game("DeathMatch", 0)
	sim = app.sim
	sim.players[0]["invincible"] = 0
	sim.players[1]["invincible"] = 0
	sim.players[1]["x"] = 10.5
	sim.players[1]["y"] = 8.5
	sim.players[0]["x"] = 18.0 # Just outside P2's right camera edge! Must NOT bleed into right screen!
	sim.players[0]["y"] = 8.5
	sim.map.mapwho_move(sim.players[0])
	sim.map.mapwho_move(sim.players[1])
	sim.step_tick()
	app.renderer.refresh_draw()
	await _wait_frames(3)
	_snap("v2_dm_split.png")

	# 8) Debrief Screen (Skull + Score)
	app._show_debrief("Single", 8, 14400)
	await _wait_frames(3)
	_snap("v2_debrief.png")

	# 9) DeathMatch Winner Screen
	SaveData.p1_character_index = 0 # BON (SWAT)
	app._show_dm_winner(0, 0)
	await _wait_frames(3)
	_snap("v2_dm_winner.png")

	print("=== CAPTURED ALL 9 V2 VISUAL VERIFICATION SCREENSHOTS ===")
	if app.sim != null:
		app.sim.dispose()
	get_tree().quit(0)


# @GeneratedBy:AI
func _wait_frames(n: int) -> void:
	for _i in range(n):
		await get_tree().process_frame


# @GeneratedBy:AI
func _snap(filename: String) -> void:
	var img := get_viewport().get_texture().get_image()
	var path := OUT_DIR + "/" + filename
	img.save_png(path)
	print("Saved screenshot: " + path)
