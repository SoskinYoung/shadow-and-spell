extends "res://scripts/enemy.gd"
# Létající příšera (netopýr) – pronásleduje hráče, když je blízko.


func _ready():
	size = Vector2(22, 18)
	hp = 25
	speed = 120.0
	contact = 12
	score = 70
	kind = "bat"
	super._ready()
	collision_mask = 0


func _physics_process(delta):
	if dying:
		return
	flash = max(0.0, flash - delta)
	anim += delta
	var p = get_tree().get_first_node_in_group("player")
	var target = Vector2(sin(anim) * 60.0, cos(anim * 2.0) * 30.0)
	if p and not p.dead and p.global_position.distance_to(global_position) < 300.0:
		target = (p.global_position + Vector2(0, -8) - global_position).normalized() * speed
		dir = 1 if target.x >= 0.0 else -1
	velocity = velocity.move_toward(target, 400.0 * delta)
	move_and_slide()
	_touch_player()
	queue_redraw()


func _draw():
	var w = sin(anim * 18.0) * 8.0
	draw_colored_polygon(PackedVector2Array([Vector2(-4, 0), Vector2(-22, -6 - w), Vector2(-14, 7)]), _c(Color("#3d2a4f")))
	draw_colored_polygon(PackedVector2Array([Vector2(4, 0), Vector2(22, -6 - w), Vector2(14, 7)]), _c(Color("#3d2a4f")))
	draw_circle(Vector2.ZERO, 8.0, _c(Color("#5a3d75")))
	draw_rect(Rect2(-5, -3, 3, 3), _c(Color("#ff3b3b")))
	draw_rect(Rect2(2, -3, 3, 3), _c(Color("#ff3b3b")))
