extends Node2D
# Hlavní scéna: staví level, HUD, zvuky a ukládá statistiky pro hypotézy.

const Enemy = preload("res://scripts/enemy.gd")
const Flyer = preload("res://scripts/flyer.gd")
const Boss = preload("res://scripts/boss.gd")
const Pickup = preload("res://scripts/pickup.gd")
const Spikes = preload("res://scripts/spikes.gd")
const Player = preload("res://scripts/player.gd")
const STATS = "user://stats.cfg"

static var sfx_cache := {}
static var music_stream: AudioStreamWAV

var world: Node2D
var player
var camera: Camera2D
var boss
var score = 0
var coins = 0
var attempt = 1
var stats_sword = 0
var stats_spell = 0
var state = "play"
var message = ""
var time = 0.0
var saved = false
var shake_amt = 0.0
var cfg = ConfigFile.new()
var sfx_players = []
var sfx_i = 0
var music: AudioStreamPlayer


func _ready():
	_setup_input()
	cfg.load(STATS)
	attempt = cfg.get_value("run", "attempt", 1)

	var bgl = CanvasLayer.new()
	bgl.layer = -1
	add_child(bgl)
	var bg = preload("res://scripts/bg.gd").new()
	bg.main = self
	bgl.add_child(bg)

	world = Node2D.new()
	add_child(world)
	_build_level()

	player = Player.new()
	player.position = Vector2(64, -40)
	world.add_child(player)
	player.died.connect(_on_player_died)

	camera = Camera2D.new()
	camera.zoom = Vector2(1.6, 1.6)
	camera.position_smoothing_enabled = true
	camera.limit_left = -32
	camera.limit_right = 4432
	camera.limit_bottom = 200
	player.add_child(camera)

	var hl = CanvasLayer.new()
	add_child(hl)
	var hud = preload("res://scripts/hud.gd").new()
	hud.main = self
	hl.add_child(hud)

	_setup_audio()


func _setup_input():
	var map = {
		"left": [KEY_A, KEY_LEFT],
		"right": [KEY_D, KEY_RIGHT],
		"jump": [KEY_W, KEY_UP, KEY_SPACE],
		"run": [KEY_SHIFT],
		"dash": [KEY_L],
		"attack": [KEY_J],
		"spell": [KEY_K],
		"restart": [KEY_R],
	}
	for a in map:
		if not InputMap.has_action(a):
			InputMap.add_action(a)
			for k in map[a]:
				var ev = InputEventKey.new()
				ev.physical_keycode = k
				InputMap.action_add_event(a, ev)


# ---------------------------------------------------------------- level
func add_block(r: Rect2):
	var b = StaticBody2D.new()
	b.position = r.position + r.size / 2.0
	var cs = CollisionShape2D.new()
	var s = RectangleShape2D.new()
	s.size = r.size
	cs.shape = s
	b.add_child(cs)
	var body = ColorRect.new()
	body.color = Color("#241d33")
	body.position = -r.size / 2.0
	body.size = r.size
	b.add_child(body)
	var top = ColorRect.new()
	top.color = Color("#5b4a86")
	top.position = -r.size / 2.0
	top.size = Vector2(r.size.x, 4)
	b.add_child(top)
	var top2 = ColorRect.new()
	top2.color = Color("#3a2f5c")
	top2.position = -r.size / 2.0 + Vector2(0, 4)
	top2.size = Vector2(r.size.x, 6)
	b.add_child(top2)
	world.add_child(b)


func _enemy(scr, pos):
	var e = scr.new()
	e.position = pos
	world.add_child(e)


func _pickup(kind, pos):
	var p = Pickup.new()
	p.kind = kind
	p.position = pos
	world.add_child(p)


func spawn_pickup(kind, pos):
	var p = Pickup.new()
	p.kind = kind
	p.position = pos
	world.call_deferred("add_child", p)


func _build_level():
	var solids = [
		Rect2(-64, -600, 64, 800),
		Rect2(0, 0, 800, 200),
		Rect2(960, 0, 600, 200),
		Rect2(1620, -50, 110, 20),
		Rect2(1800, -110, 110, 20),
		Rect2(1980, -60, 110, 20),
		Rect2(2160, 0, 800, 200),
		Rect2(2500, -64, 96, 64),
		Rect2(2700, -130, 120, 20),
		Rect2(3160, 0, 1240, 200),
		Rect2(3900, -110, 100, 20),
		Rect2(4150, -110, 100, 20),
		Rect2(4400, -600, 64, 800),
	]
	for r in solids:
		add_block(r)

	for s in [[1200, 64], [2300, 64], [3350, 64]]:
		var sp = Spikes.new()
		sp.w = s[1]
		sp.position = Vector2(s[0], 0)
		world.add_child(sp)

	for x in [1400, 2350, 2800, 3500]:
		_enemy(Enemy, Vector2(x, -20))
	for v in [Vector2(1850, -220), Vector2(2600, -200), Vector2(3300, -180), Vector2(3550, -210)]:
		_enemy(Flyer, v)

	boss = Boss.new()
	boss.position = Vector2(4200, -40)
	world.add_child(boss)

	for x in range(200, 760, 90):
		_pickup("coin", Vector2(x, -30))
	for v in [Vector2(1675, -80), Vector2(1855, -140), Vector2(2035, -90), Vector2(2548, -90),
			Vector2(3020, -120), Vector2(3060, -140), Vector2(3100, -120), Vector2(2760, -160)]:
		_pickup("coin", v)
	_pickup("hp", Vector2(2200, -30))
	_pickup("hp", Vector2(3620, -30))
	_pickup("mana", Vector2(2760, -190))
	_pickup("mana", Vector2(3200, -30))


# ---------------------------------------------------------------- loop
func _process(delta):
	time += delta
	if Input.is_action_just_pressed("restart"):
		if state != "win":
			_commit_stats()
			cfg.set_value("run", "attempt", attempt + 1)
		else:
			cfg.set_value("run", "attempt", 1)
		cfg.save(STATS)
		get_tree().reload_current_scene()
		return
	if Input.is_action_just_pressed("ui_cancel"):
		_quit()
		return

	if state == "play" and is_instance_valid(boss) and not boss.active \
			and player.global_position.x > 3760.0:
		boss.active = true
		add_block(Rect2(3660, -400, 20, 400))
		sfx("boss")
		shake(8)

	var fight = is_instance_valid(boss) and boss.active
	if not fight:
		for e in get_tree().get_nodes_in_group("enemy"):
			if e.global_position.distance_to(player.global_position) < 320.0:
				fight = true
				break
	if music:
		music.pitch_scale = lerp(music.pitch_scale, 1.25 if fight else 1.0, delta * 2.0)

	camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_amt + Vector2(0, -30)
	shake_amt = move_toward(shake_amt, 0.0, 40.0 * delta)


func shake(a):
	shake_amt = max(shake_amt, a)


func collect(kind):
	match kind:
		"coin":
			coins += 1
			score += 10
		"hp":
			player.hp = min(player.max_hp, player.hp + 40)
			score += 5
		"mana":
			player.mana = min(player.max_mana, player.mana + 60.0)
			score += 5
	sfx("coin")


func on_enemy_killed(e):
	score += e.score
	shake(4)
	if e == boss:
		_win()
		return
	var r = randf()
	var pos = e.global_position + Vector2(0, -10)
	if r < 0.25:
		spawn_pickup("mana", pos)
	elif r < 0.4:
		spawn_pickup("hp", pos)
	else:
		spawn_pickup("coin", pos)


func burst(pos, col, amount := 14):
	call_deferred("_burst", pos, col, amount)


func _burst(pos, col, amount):
	var p = CPUParticles2D.new()
	p.position = pos
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = amount
	p.lifetime = 0.45
	p.spread = 180.0
	p.initial_velocity_min = 60.0
	p.initial_velocity_max = 200.0
	p.gravity = Vector2(0, 300)
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.0
	p.color = col
	world.add_child(p)
	p.emitting = true
	get_tree().create_timer(1.0).timeout.connect(p.queue_free)


# ---------------------------------------------------------------- konec hry + statistiky
func _on_player_died():
	state = "dead"
	_commit_stats()
	cfg.save(STATS)
	message = "PADL JSI...\n\nStiskni R a zkus to znovu (pokus č. %d)" % (attempt + 1)


func _win():
	state = "win"
	player.dead = true
	_commit_stats()
	var clears = cfg.get_value("results", "clear_attempts", [])
	clears.append(attempt)
	cfg.set_value("results", "clear_attempts", clears)
	cfg.set_value("run", "attempt", 1)
	cfg.save(STATS)
	var tot = max(1, stats_sword + stats_spell)
	var all_s = cfg.get_value("totals", "sword", 0)
	var all_m = cfg.get_value("totals", "spell", 0)
	var all_t = max(1, all_s + all_m)
	message = "SVĚTLO SE VRACÍ! Temný pán je poražen.\n\nSkóre: %d   |   Úroveň dokončena na %d. pokus\nTato hra: meč %d %% / magie %d %%\nVšechny hry: meč %d %% / magie %d %%\n\nR = hrát znovu" % [
		score, attempt,
		int(round(100.0 * stats_sword / tot)), int(round(100.0 * stats_spell / tot)),
		int(round(100.0 * all_s / all_t)), int(round(100.0 * all_m / all_t))]
	sfx("win")


func _commit_stats():
	if saved:
		return
	saved = true
	cfg.set_value("totals", "sword", cfg.get_value("totals", "sword", 0) + stats_sword)
	cfg.set_value("totals", "spell", cfg.get_value("totals", "spell", 0) + stats_spell)


func _quit():
	if state != "win":
		_commit_stats()
		if attempt > 1 or (player and player.global_position.x > 200.0):
			cfg.set_value("results", "quits_before_clear", cfg.get_value("results", "quits_before_clear", 0) + 1)
		cfg.set_value("run", "attempt", 1)
		cfg.save(STATS)
	get_tree().quit()


func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_quit()


# ---------------------------------------------------------------- audio (generované za běhu)
func sfx(id):
	if not sfx_cache.has(id):
		return
	var a = sfx_players[sfx_i]
	sfx_i = (sfx_i + 1) % sfx_players.size()
	a.stream = sfx_cache[id]
	a.play()


func _setup_audio():
	for i in 6:
		var a = AudioStreamPlayer.new()
		a.volume_db = -6.0
		add_child(a)
		sfx_players.append(a)
	if sfx_cache.is_empty():
		sfx_cache = {
			"jump": _tone([300, 500], 0.12, "square", 0.25),
			"sword": _tone([0], 0.12, "noise", 0.35),
			"dash": _tone([0], 0.15, "noise", 0.2),
			"spell": _tone([400, 600, 800, 1000], 0.25, "square", 0.2),
			"hit": _tone([140, 90], 0.1, "square", 0.35),
			"hurt": _tone([220, 160, 110], 0.25, "square", 0.35),
			"coin": _tone([988, 1319], 0.15, "square", 0.2),
			"boss": _tone([110, 98, 87, 73], 0.8, "square", 0.35),
			"win": _tone([523, 659, 784, 1047], 0.8, "square", 0.25),
		}
	if music_stream == null:
		music_stream = _music()
	music = AudioStreamPlayer.new()
	music.stream = music_stream
	music.volume_db = -12.0
	add_child(music)
	music.play()


func _tone(freqs: Array, dur: float, wave: String, vol: float) -> AudioStreamWAV:
	var rate = 22050
	var n = int(dur * rate)
	var data = PackedByteArray()
	data.resize(n)
	var phase = 0.0
	for i in n:
		var t = float(i) / n
		var f = freqs[min(int(t * freqs.size()), freqs.size() - 1)]
		phase += f / rate
		var s = 0.0
		match wave:
			"square":
				s = 1.0 if fmod(phase, 1.0) < 0.5 else -1.0
			"noise":
				s = randf() * 2.0 - 1.0
			_:
				s = sin(phase * TAU)
		s *= vol * (1.0 - t)
		data[i] = int(clamp(s, -1.0, 1.0) * 127.0) & 0xFF
	var w = AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_8_BITS
	w.mix_rate = rate
	w.data = data
	return w


func _music() -> AudioStreamWAV:
	var rate = 11025
	var chords = [[110.0, 130.8, 164.8], [87.3, 110.0, 130.8], [98.0, 123.5, 146.8], [82.4, 103.8, 123.5]]
	var pattern = [0, 1, 2, 1, 0, 1, 2, 1]
	var step_len = int(0.2 * rate)
	var data = PackedByteArray()
	var pa = 0.0
	var pb = 0.0
	for c in 4:
		var ch = chords[c]
		for s in 8:
			var arp = ch[pattern[s]] * 2.0
			var bass = ch[0]
			for i in step_len:
				var env = 1.0 - float(i) / step_len
				pa += arp / rate
				pb += bass / rate
				var v = (1.0 if fmod(pa, 1.0) < 0.5 else -1.0) * 0.12 * env + sin(pb * TAU) * 0.25
				data.append(int(clamp(v, -1.0, 1.0) * 127.0) & 0xFF)
	var w = AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_8_BITS
	w.mix_rate = rate
	w.data = data
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = data.size()
	return w
