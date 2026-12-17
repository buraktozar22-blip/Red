class_name TitleLogo
extends Control
## Oyun logosu: ana görseldeki "REDHORDE / ZOMBIE ARENA" yazısı (assets/ui/menu/logo.png,
## tools/make_brand.py üretir; kızıl parıltı + gölge resmin içinde). Genişliğe sığdırılır, ortalanır,
## arkasında hafif nabız gibi atan kızıl ışık.

const TEX := preload("res://assets/ui/menu/logo.png")
const PAD := 60.0          # resimdeki parıltı payı (1120 px genişlikte, her yanda)
const MAX_W := 650.0       # 720 genişlikte tasarımdaki boy

var _t: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(0, 190)


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var ts := Vector2(TEX.get_size())
	var w := minf(size.x * 1.02, MAX_W)
	var h := ts.y * w / ts.x
	var r := Rect2((size.x - w) * 0.5, (size.y - h) * 0.5, w, h)
	var pulse := 0.5 + 0.5 * sin(_t * 1.6)
	var c := r.get_center()
	for i in 3:
		draw_circle(c, w * (0.18 + i * 0.07), Color(0.8, 0.06, 0.04, 0.025 + 0.02 * pulse))
	draw_texture_rect(TEX, r, false)
