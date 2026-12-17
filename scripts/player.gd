extends CharacterBody2D
# Hrdina: chůze, běh, skok, dvojskok, dash, meč (kombo), kouzlo.

signal died

const FB = preload("res://scripts/fireball.gd")
const WALK = 180.0
const RUN = 290.0
const GRAVITY = 1400.0
const JUMP = -560.0
const DASH_SPEED = 650.0
const DASH_TIME = 0.16
const DASH_CD = 0.7
const SPELL_COST = 20.0

var max_hp = 100
var hp = 100
var max_mana = 100.0
var mana = 100.0
var facing = 1
var air_jumps = 1
var dash_t = 0.0
var dash_cd = 0.0
var attack_t = 0.0
var attack_cd = 0.0
var invuln = 0.0
var combo = 0
var combo_t = 0.0
var walk_t = 0.0
var dead = false


func _ready():
	add_to_group("player")
	collision_layer = 2
	collision_mask = 1
	var cs = CollisionShape2D.new()
	var r = RectangleShape2D.new()
	r.size = Vector2(18, 36)
	cs.shape = r
	add_child(cs)


func _physics_process(delta):
	queue_redraw()
	if dead:
		return
	var m = get_tree().current_scene
	mana = min(max_mana, mana + 6.0 * delta)
	invuln = max(0.0, invuln - delta)
	attack_t = max(0.0, attack_t - delta)
	attack_cd -= delta
	dash_cd -= delta
	combo_t -= delta

	var dir = Input.get_axis("left", "right")
	if dir != 0.0:
		facing = 1 if dir > 0.0 else -1

	if dash_t > 0.0:
		dash_t -= delta
		velocity = Vector2(facing * DASH_SPEED, 0)
	else:
		velocity.y += GRAVITY * delta
		var spd = RUN if Input.is_action_pressed("run") else WALK
		velocity.x = move_toward(velocity.x, dir * spd, 1800.0 * delta)
		if is_on_floor():
			air_jumps = 1
		if Input.is_action_just_pressed("jump"):
			if is_on_floor():
				velocity.y = JUMP
				m.sfx("jump")
			elif air_jumps > 0:
				air_jumps -= 1
				velocity.y = JUMP * 0.9
				m.sfx("jump")
				m.burst(global_position + Vector2(0, 18), Color("#9fb7ff"), 8)
		if Input.is_action_just_released("jump") and velocity.y < 0.0:
			velocity.y *= 0.5
		if Input.is_action_just_pressed("dash") and dash_cd <= 0.0:
			dash_t = DASH_TIME
			dash_cd = DASH_CD
			invuln = max(invuln, DASH_TIME)
			m.sfx("dash")

	if Input.is_action_just_pressed("attack") and attack_cd <= 0.0:
		_sword(m)
	if Input.is_action_just_pressed("spell"):
		_spell(m)

	move_and_slide()
	if is_on_floor() and abs(velocity.x) > 10.0:
		walk_t += delta
	if global_position.y > 400.0:
		take_damage(999)


func _sword(m):
	attack_cd = 0.25
	attack_t = 0.14
	combo = combo + 1 if combo_t > 0.0 else 1
	if combo > 3:
		combo = 1
	combo_t = 0.6
	var dmg = 35 if combo == 3 else 18
	m.stats_sword += 1
	m.sfx("sword")
	var hit = false
	for e in get_tree().get_nodes_in_group("enemy"):
		var d = e.global_position - global_position
		var fx = d.x * facing
		if fx > -12.0 and fx < 44.0 + e.size.x / 2.0 and abs(d.y) < 24.0 + e.size.y / 2.0:
			e.hurt(dmg, facing)
			hit = true
	if hit:
		m.shake(3)


func _spell(m):
	if mana < SPELL_COST:
		return
	mana -= SPELL_COST
	m.stats_spell += 1
	m.sfx("spell")
	var f = FB.new()
	f.dir = facing
	f.position = global_position + Vector2(facing * 16, -6)
	m.world.add_child(f)


func take_damage(n, knock := 0):
	if dead:
		return
	if invuln > 0.0 and n < 999:
		return
	var m = get_tree().current_scene
	hp = max(0, hp - n)
	invuln = 0.9
	velocity = Vector2(knock * 260.0, -260.0)
	dash_t = 0.0
	m.sfx("hurt")
	m.shake(6)
	m.burst(global_position, Color("#ff5050"))
	if hp <= 0:
		dead = true
		died.emit()


func _draw():
	if dash_t > 0.0:
		draw_rect(Rect2(-facing * 30 - 10, -14, 20, 30), Color(0.6, 0.7, 1.0, 0.25))
		draw_rect(Rect2(-facing * 16 - 10, -14, 20, 30), Color(0.6, 0.7, 1.0, 0.4))
	if invuln > 0.0 and dash_t <= 0.0 and int(invuln * 20.0) % 2 == 0:
		return
	var f = float(facing)
	var bob = 0.0
	if abs(velocity.x) > 10.0 and is_on_floor():
		bob = sin(walk_t * 14.0) * 1.5
	draw_rect(Rect2(-9, -14 + bob, 18, 30), Color("#3a2f6b"))
	draw_rect(Rect2(-9, 12, 7, 6), Color("#1d1a2e"))
	draw_rect(Rect2(2, 12, 7, 6), Color("#1d1a2e"))
	draw_rect(Rect2(-9, -26 + bob, 18, 14), Color("#5b4bb0"))
	draw_rect(Rect2(-4 + f * 3, -22 + bob, 8, 7), Color("#f1c9a0"))
	draw_rect(Rect2(f * 4, -20 + bob, 2, 2), Color("#111111"))
	draw_rect(Rect2(-f * 14 - 4, -12 + bob, 8, 4), Color("#e05a3a"))
	if attack_t > 0.0:
		var a0 = -1.3 if facing > 0 else PI - 1.3
		var rad = 36.0 if combo == 3 else 30.0
		draw_arc(Vector2(f * 6, -4), rad, a0, a0 + 2.6, 12, Color(1, 1, 1, 0.9), 5.0)
		draw_arc(Vector2(f * 6, -4), rad - 6.0, a0, a0 + 2.6, 12, Color(0.6, 0.8, 1.0, 0.5), 3.0)
	else:
		draw_rect(Rect2(f * 11 - 1.5, -16, 3, 16), Color("#c9d0e0"))
		draw_rect(Rect2(f * 11 - 4, 0, 8, 3), Color("#b8860b"))
