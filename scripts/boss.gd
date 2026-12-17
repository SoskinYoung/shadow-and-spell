extends "res://scripts/enemy.gd"
# Temný pán – finální boss. Po 50 % HP zuří (rychlejší, střílí trojici střel).

const FB = preload("res://scripts/fireball.gd")
const MAX_HP = 400

var active = false
var timer = 2.0


func _ready():
	size = Vector2(52, 72)
	hp = MAX_HP
	speed = 80.0
	contact = 25
	score = 1000
	kind = "boss"
	knock_mult = 0.15
	super._ready()


func hurt(n, k):
	if not active:
		return
	super.hurt(n, k)


func _physics_process(delta):
	if dying:
		return
	flash = max(0.0, flash - delta)
	anim += delta
	velocity.y += 1400.0 * delta
	if active:
		var p = get_tree().get_first_node_in_group("player")
		if p and not p.dead:
			dir = 1 if p.global_position.x >= global_position.x else -1
			var rage = hp < MAX_HP / 2
			velocity.x = move_toward(velocity.x, dir * speed * (1.7 if rage else 1.0), 500.0 * delta)
			timer -= delta
			if timer <= 0.0:
				timer = 1.3 if rage else 2.2
				if is_on_floor() and randf() < 0.4:
					velocity.y = -620.0
				else:
					_shoot(rage)
			_touch_player()
		else:
			velocity.x = 0.0
	else:
		velocity.x = 0.0
	move_and_slide()
	queue_redraw()


func _shoot(rage):
	var m = get_tree().current_scene
	m.sfx("spell")
	var n = 3 if rage else 1
	for i in n:
		var f = FB.new()
		f.hostile = true
		f.dir = dir
		f.speed = 280.0
		f.dmg = 15
		f.vy = (i - (n - 1) / 2.0) * 90.0
		f.position = global_position + Vector2(dir * 34, -12)
		m.world.add_child(f)


func _draw():
	var f = float(dir)
	draw_circle(Vector2(0, -6), 46.0 + sin(anim * 4.0) * 3.0, Color(0.5, 0.1, 0.8, 0.15))
	draw_colored_polygon(PackedVector2Array([Vector2(-30, 36), Vector2(-18, -24), Vector2(18, -24), Vector2(30, 36)]), _c(Color("#1e1430")))
	draw_rect(Rect2(-14, -40, 28, 20), _c(Color("#2e2147")))
	for i in 3:
		var x = -12 + i * 10
		draw_colored_polygon(PackedVector2Array([Vector2(x, -40), Vector2(x + 4, -52), Vector2(x + 8, -40)]), _c(Color("#d4a72c")))
	draw_rect(Rect2(-8 + f * 2, -33, 5, 3), Color("#ff40ff"))
	draw_rect(Rect2(3 + f * 2, -33, 5, 3), Color("#ff40ff"))
	draw_rect(Rect2(f * 30 - 2, -40, 4, 76), _c(Color("#5a4632")))
	draw_circle(Vector2(f * 30, -44), 6.0, Color("#b066ff"))
