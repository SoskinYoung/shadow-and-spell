extends Area2D
# Sběratelské předměty: coin (skóre), hp (lektvar zdraví), mana (lektvar magie).

var kind = "coin"
var t = 0.0
var taken = false


func _ready():
	collision_layer = 0
	collision_mask = 2
	var cs = CollisionShape2D.new()
	var c = CircleShape2D.new()
	c.radius = 10.0
	cs.shape = c
	add_child(cs)
	body_entered.connect(_on_body)
	t = randf() * 6.0


func _process(d):
	t += d
	queue_redraw()


func _on_body(b):
	if taken or not b.is_in_group("player"):
		return
	taken = true
	get_tree().current_scene.collect(kind)
	queue_free()


func _draw():
	var y = sin(t * 3.0) * 3.0
	if kind == "coin":
		draw_circle(Vector2(0, y), 6.0, Color("#ffcf3f"))
		draw_rect(Rect2(-1, y - 3, 2, 6), Color("#b8860b"))
	else:
		var c = Color("#d64545") if kind == "hp" else Color("#4a8cff")
		draw_rect(Rect2(-5, y - 2, 10, 10), c)
		draw_rect(Rect2(-2, y - 7, 4, 5), Color("#cfd6e6"))
		draw_rect(Rect2(-3, y - 9, 6, 2), Color("#7a5a3a"))
