class_name ActionButton
extends Control
## Yuvarlak dokunmatik aksiyon butonu (ULTİ / KAÇIŞ). Doluluk halkası çizer;
## doluyken parlar. Dokunma/fare ile `pressed` yayar.

signal pressed

var label_text: String = ""
var color: Color = Color("ff7a4a")
var fill: float = 1.0          ## 0..1 (ulti: öfke, kaçış: bekleme süresi)
var ready_glow: bool = false
var icon_tex: Texture2D       ## ortadaki simge (assets/ui/icons)
var _t: float = 0.0
var _press_k: float = 0.0


func _init(text: String, col: Color, diameter: float) -> void:
	label_text = text
	color = col
	custom_minimum_size = Vector2(diameter, diameter)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_STOP


func set_fill(v: float) -> void:
	fill = clampf(v, 0.0, 1.0)
	queue_redraw()


func _process(delta: float) -> void:
	_t += delta
	_press_k = maxf(_press_k - delta * 5.0, 0.0)
	if ready_glow and fill >= 1.0 or _press_k > 0.0:
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	var pressed_now := false
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		pressed_now = true
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		pressed_now = true
	if pressed_now:
		_press_k = 1.0
		pressed.emit()
		accept_event()


func _draw() -> void:
	var c := size / 2.0
	var r := minf(size.x, size.y) / 2.0 - 6.0
	r *= 1.0 - _press_k * 0.08
	var full := fill >= 1.0
	if full and ready_glow:
		var pulse := 0.5 + 0.5 * sin(_t * 6.0)
		draw_circle(c, r + 8.0 + pulse * 4.0, Color(color, 0.16 + 0.14 * pulse))
	# halka yuvası + doluluk (taslak: kalın renkli halka)
	draw_circle(c, r + 3.0, Color(0, 0, 0, 0.85))
	draw_arc(c, r - 4.0, 0.0, TAU, 56, Color(0, 0, 0, 0.55), 9.0, true)
	if fill > 0.0:
		draw_arc(c, r - 4.0, -PI / 2.0, -PI / 2.0 + TAU * fill, 56, color if full else Color(color, 0.85), 9.0, true)
	# gövde: koyu metal + üstte parlaklık
	var body := r - 10.0
	draw_circle(c, body, color.darkened(0.78))
	draw_circle(c + Vector2(0, -body * 0.22), body * 0.72, Color(color.lightened(0.3), 0.10 if full else 0.05))
	draw_arc(c, body, 0.0, TAU, 48, Color(0, 0, 0, 0.9), 3.0, true)
	var a := 1.0 if full else 0.55
	if icon_tex:
		var isz := body * 0.95
		draw_texture_rect(icon_tex, Rect2(c + Vector2(-isz / 2.0, -isz * 0.72), Vector2(isz, isz)), false, Color(1, 1, 1, a))
	var font: Font = UiFonts.STENCIL
	var fs := int(r * (0.26 if icon_tex else 0.42))
	var ts := font.get_string_size(label_text, HORIZONTAL_ALIGNMENT_CENTER, -1, fs)
	var pos := c + Vector2(-ts.x / 2.0, (body * 0.55) if icon_tex else fs * 0.36)
	draw_string_outline(font, pos, label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0, 0, 0, 0.9))
	draw_string(font, pos, label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 1, 1, a))
