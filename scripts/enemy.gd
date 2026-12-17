extends CharacterBody2D
# Pozemní rytíř (základ i pro létajícího netopýra a bosse).

var hp = 40
var speed = 70.0
var dir = -1
var contact = 15
var score = 50
var kind = "knight"
var size = Vector2(24, 32)
var knock_mult = 1.0
var flash = 0.0
var anim = 0.0
var dying = false


func _ready():
	add_to_group("enemy")
	collision_layer = 4
	collision_mask = 1
	var cs = CollisionShape2D.new()
	var r = RectangleShape2D.new()
	r.size = size
	cs.shape = r
	add_child(cs)


func _physics_process(delta):
	if dying:
		return
	flash = max(0.0, flash - delta)
	anim += delta
	velocity.y += 1400.0 * delta
	velocity.x = move_toward(velocity.x, dir * speed, 600.0 * delta)
	move_and_slide()
	if is_on_wall():
		dir = -dir
	if is_on_floor():
		var from = global_position + Vector2(dir * (size.x / 2.0 + 4.0), 0)
		var q = PhysicsRayQueryParameters2D.create(from, from + Vector2(0, size.y), 1)
		if get_world_2d().direct_space_state.intersect_ray(q).is_empty():
			dir = -dir
	_touch_player()
	queue_redraw()


func _touch_player():
	var p = get_tree().get_first_node_in_group("player")
	if p == null or p.dead:
		return
	var d = p.global_position - global_position
	if abs(d.x) < size.x / 2.0 + 10.0 and abs(d.y) < size.y / 2.0 + 18.0:
		p.take_damage(contact, 1 if d.x >= 0.0 else -1)


func hurt(n, k):
	if dying:
		return
	hp -= n
	flash = 0.12
	velocity.x = k * 220.0 * knock_mult
	var m = get_tree().current_scene
	m.burst(global_position, Color("#ffd27a"))
	m.sfx("hit")
	if hp <= 0:
		dying = true
		m.on_enemy_killed(self)
		queue_free()


func _c(col):
	return Color.WHITE if flash > 0.0 else col


func _draw():
	var f = float(dir)
	var b = sin(anim * 10.0)
	draw_rect(Rect2(-12, -16 + b, 24, 26), _c(Color("#4a4f63")))
	draw_rect(Rect2(-10, -24 + b, 20, 12), _c(Color("#6b7088")))
	draw_rect(Rect2(f * 3 - 3, -20 + b, 6, 2), _c(Color("#ff3b3b")))
	draw_rect(Rect2(-10, 10, 8, 6), _c(Color("#2a2d3a")))
	draw_rect(Rect2(2, 10, 8, 6), _c(Color("#2a2d3a")))
	draw_rect(Rect2(f * 14 - 2, -14, 3, 22), _c(Color("#9aa0b5")))
