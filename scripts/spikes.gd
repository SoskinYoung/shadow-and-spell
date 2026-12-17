extends Area2D
# Pasti – ostré hroty na zemi.

var w = 64.0


func _ready():
	collision_layer = 0
	collision_mask = 2
	var cs = CollisionShape2D.new()
	var r = RectangleShape2D.new()
	r.size = Vector2(w, 10)
	cs.shape = r
	cs.position = Vector2(w / 2.0, -5)
	add_child(cs)


func _physics_process(_d):
	for b in get_overlapping_bodies():
		if b.is_in_group("player"):
			b.take_damage(20, 0)
			if not b.dead:
				b.velocity.y = -420.0


func _draw():
	for i in int(w / 16.0):
		var x = i * 16
		draw_colored_polygon(PackedVector2Array([Vector2(x, 0), Vector2(x + 8, -14), Vector2(x + 16, 0)]), Color("#b8b8c8"))
