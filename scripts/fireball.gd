extends Area2D
# Magická střela. hostile = true -> střílí boss.

var dir = 1
var vy = 0.0
var speed = 520.0
var life = 1.4
var dmg = 30
var hostile = false
var t = 0.0
var done = false


func _ready():
	collision_layer = 0
	collision_mask = 1 | (2 if hostile else 4)
	var cs = CollisionShape2D.new()
	var c = CircleShape2D.new()
	c.radius = 7.0
	cs.shape = c
	add_child(cs)
	body_entered.connect(_on_body)
	if hostile:
		life = 3.0


func _physics_process(delta):
	position += Vector2(dir * speed, vy) * delta
	t += delta
	life -= delta
	if life <= 0.0:
		queue_free()
	queue_redraw()


func _on_body(b):
	if done:
		return
	if b.is_in_group("player"):
		if not hostile:
			return
		b.take_damage(dmg, dir)
	elif b.is_in_group("enemy"):
		if hostile:
			return
		b.hurt(dmg, dir)
	_pop()


func _pop():
	done = true
	get_tree().current_scene.burst(global_position, _col(), 16)
	queue_free()


func _col():
	return Color("#b066ff") if hostile else Color("#ff8a2a")


func _draw():
	var c = _col()
	draw_circle(Vector2.ZERO, 10.0 + sin(t * 30.0) * 1.5, Color(c, 0.35))
	draw_circle(Vector2.ZERO, 6.0, c)
	draw_circle(Vector2(-dir * 3, 0), 3.0, Color(1, 1, 0.8))
