class_name MenuBackground
extends Control
## Ana menü arka planı "Kızıl ufuk": derin siyah gökyüzü, ufukta kor ışık, iki katman yıkık şehir silüeti
## (yanan pencereler), yumuşak sis. Resim tools/menu_bg/menu_bg.js ile SVG'den üretilir
## (assets/ui/menu/menu_bg.png, 720x1560), ekranı kaplayacak biçimde ortalanır.
## Üstünde canlı közler / kül zerreleri yükselir.

const BG := preload("res://assets/ui/menu/menu_bg.png")
const ASH_COUNT := 46

var _fx: Control
var _ash: Array = []        # {p, v, r, a, ember, w}
var _rng := RandomNumberGenerator.new()
var _t: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rng.seed = 4141
	var base := ColorRect.new()
	base.color = Color("060304")
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base)
	var bg := TextureRect.new()
	bg.texture = BG
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	_fx = Control.new()
	_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.draw.connect(_draw_fx)
	add_child(_fx)
	for i in ASH_COUNT:
		_ash.append(_new_ash(true))


func _new_ash(anywhere: bool) -> Dictionary:
	var s := size if size.x > 0.0 else Vector2(720, 1280)
	var ember := _rng.randf() < 0.6
	return {
		"p": Vector2(_rng.randf() * s.x, _rng.randf_range(0.15, 1.0) * s.y if anywhere else s.y * _rng.randf_range(0.55, 0.75)),
		"v": Vector2(_rng.randf_range(-8.0, 14.0), -_rng.randf_range(10.0, 32.0)),
		"r": _rng.randf_range(0.8, 2.2),
		"a": _rng.randf_range(0.35, 0.85),
		"ember": ember,
		"w": _rng.randf() * TAU,
	}


func _process(delta: float) -> void:
	_t += delta
	var s := size
	for i in _ash.size():
		var a: Dictionary = _ash[i]
		a["w"] += delta * 1.3
		a["p"] += (a["v"] + Vector2(sin(a["w"]) * 9.0, 0.0)) * delta
		if a["p"].y < s.y * 0.12 or a["p"].x > s.x + 10.0 or a["p"].x < -10.0:
			_ash[i] = _new_ash(false)
	_fx.queue_redraw()


func _draw_fx() -> void:
	var s := size
	for a in _ash:
		var p: Vector2 = a["p"]
		var fade := clampf((p.y - s.y * 0.12) / (s.y * 0.2), 0.0, 1.0)   # yükseldikçe söner
		if a["ember"]:
			var flick := (0.6 + 0.4 * sin(_t * 9.0 + a["w"] * 3.0)) * fade
			_fx.draw_circle(p, a["r"] * 3.0, Color(1.0, 0.35, 0.12, 0.09 * flick))
			_fx.draw_circle(p, a["r"], Color(1.0, 0.75, 0.5, a["a"] * flick))
		else:
			_fx.draw_circle(p, a["r"], Color(0.7, 0.62, 0.6, a["a"] * 0.35 * fade))
