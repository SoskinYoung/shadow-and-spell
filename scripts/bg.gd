extends Node2D
# Paralaxní pozadí: zatmělé slunce, hory, temný les, jiskry.

var main


func _process(_d):
	queue_redraw()


func _draw():
	var vs = get_viewport_rect().size
	var cx = 0.0
	if main and main.player:
		cx = main.player.global_position.x
	var bands = [Color("#0b0914"), Color("#140f24"), Color("#1d1533"), Color("#271c40")]
	var bh = vs.y / bands.size()
	for i in bands.size():
		draw_rect(Rect2(0, i * bh, vs.x, bh + 1), bands[i])

	var sp = Vector2(vs.x * 0.78, vs.y * 0.22)
	draw_circle(sp, 56.0, Color(0.6, 0.3, 0.9, 0.12))
	draw_circle(sp, 40.0, Color("#c9a0ff"))
	draw_circle(sp + Vector2(-4, -2), 37.0, Color("#0b0914"))

	var o1 = fposmod(cx * 0.08, 240.0)
	for i in range(-1, int(vs.x / 240.0) + 3):
		var x = i * 240 - o1
		draw_colored_polygon(PackedVector2Array([Vector2(x - 40, vs.y), Vector2(x + 120, vs.y * 0.45), Vector2(x + 280, vs.y)]), Color("#1a1430"))

	var o2 = fposmod(cx * 0.25, 90.0)
	var base = floor(cx * 0.25 / 90.0)
	for i in range(-1, int(vs.x / 90.0) + 3):
		var x = i * 90 - o2
		var h = 110.0 + 80.0 * fposmod(sin((base + i) * 12.9898) * 43758.5453, 1.0)
		var col = Color("#0f0b1a")
		draw_rect(Rect2(x - 4, vs.y - 30, 8, 30), col)
		for k in 3:
			var y = vs.y - 30.0 - k * h * 0.28
			var w = 34.0 - k * 8.0
			draw_colored_polygon(PackedVector2Array([Vector2(x - w, y), Vector2(x, y - h * 0.45), Vector2(x + w, y)]), col)

	var tt = Time.get_ticks_msec() / 1000.0
	for i in 28:
		var px = fposmod(i * 97.0 - cx * 0.4 + sin(tt + i) * 20.0, vs.x)
		var py = fposmod(vs.y - (tt * (14.0 + i % 5 * 6.0)) - i * 53.0, vs.y)
		draw_rect(Rect2(px, py, 2, 2), Color(1.0, 0.6, 0.3, 0.5))
