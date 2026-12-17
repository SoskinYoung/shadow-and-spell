extends Control
# HUD: HP, mana, skóre, mince, číslo pokusu, boss bar, hlášky.

var main


func _ready():
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_d):
	queue_redraw()


func _bar(pos: Vector2, w: float, h: float, frac: float, col: Color, label: String):
	draw_rect(Rect2(pos - Vector2(2, 2), Vector2(w + 4, h + 4)), Color(0, 0, 0, 0.7))
	draw_rect(Rect2(pos, Vector2(w * clamp(frac, 0.0, 1.0), h)), col)
	if label != "":
		draw_string(ThemeDB.fallback_font, pos + Vector2(w + 10, h - 1), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)


func _draw():
	if main == null or main.player == null:
		return
	var font = ThemeDB.fallback_font
	var p = main.player
	var vs = size
	_bar(Vector2(20, 20), 220, 16, p.hp / float(p.max_hp), Color("#d64545"), "HP %d" % p.hp)
	_bar(Vector2(20, 44), 220, 10, p.mana / p.max_mana, Color("#4a8cff"), "MANA")
	draw_string(font, Vector2(20, 82), "Skóre: %d    Mince: %d" % [main.score, main.coins], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
	draw_string(font, Vector2(vs.x - 150, 30), "Pokus č. %d" % main.attempt, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)

	var b = main.boss
	if is_instance_valid(b) and b.active:
		draw_string(font, Vector2(vs.x / 2.0 - 45, vs.y - 44), "TEMNÝ PÁN", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#d9b8ff"))
		_bar(Vector2(vs.x / 2.0 - 200, vs.y - 34), 400, 14, b.hp / 400.0, Color("#9b4dff"), "")

	if main.time < 10.0 and main.message == "":
		draw_string(font, Vector2(20, vs.y - 16),
			"A/D pohyb | Shift běh | Space skok (2x) | L dash | J meč | K kouzlo | R restart | Esc konec",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1, 0.8))

	if main.message != "":
		draw_rect(Rect2(0, vs.y / 2.0 - 90, vs.x, 180), Color(0, 0, 0, 0.78))
		draw_multiline_string(font, Vector2(0, vs.y / 2.0 - 45), main.message, HORIZONTAL_ALIGNMENT_CENTER, vs.x, 22, -1, Color.WHITE)
