class_name PropArt
extends RefCounted
## Çizilmiş (ChatGPT ile üretilmiş, docs/GORSEL_URETIM.md) sahne nesnesi resimleri: assets/props/<harita>/<ad>.png.
## Resimlerin arka planı şeffaf; burada yumuşak gölge ile birlikte çizilir. tools/cut_props.py ızgarayı ayırır.
## Yükleme ilk kullanımda (preload içe aktarma sırasına takılmasın).

## Yeni (çizilmiş) görseller açık mı. false = eski kod çizimlerine tam dönüş (kullanıcı beğenmezse).
const ENABLED := true

const CARS := ["city/car_sedan", "city/car_police", "city/car_green"]
## Haritaya göre ek araçlar (run_events araba seçimi)
const MAP_CARS := {&"hospital": ["hospital/ambulance"], &"highway": ["highway/truck", "highway/car_flipped"]}

static var _cache := {}


## Harita zemin dokusu (assets/ground/<harita>.png), yoksa null
static func ground(map_id: StringName) -> Texture2D:
	var path := "res://assets/ground/%s.png" % map_id
	return load(path) if ResourceLoader.exists(path) else null


## tex("city/lamp")
static func tex(key: String) -> Texture2D:
	if not _cache.has(key):
		_cache[key] = load("res://assets/props/%s.png" % key)
	return _cache[key]


## Resmi merkezi `pos` olacak, uzun kenarı `length` dünya pikseli, `rot` açısıyla çizer.
## shadow > 0: sağ alta düşen yumuşak gölge (world_rot: çizen düğümün dönüşü, gölge dünya ekseninde kalsın).
static func draw(ci: CanvasItem, t: Texture2D, pos: Vector2, length: float, rot: float = 0.0,
		modulate: Color = Color.WHITE, shadow: float = 0.5, world_rot: float = 0.0,
		base: Transform2D = Transform2D.IDENTITY) -> void:
	var ts := Vector2(t.get_size())
	var s := length / maxf(ts.x, ts.y)
	if shadow > 0.0:
		var off := Vector2(5, 9).rotated(-world_rot) * (length / 140.0 + 0.4)
		for k in 3:
			var g := 1.0 + 0.035 * (2 - k)
			ci.draw_set_transform_matrix(base * Transform2D(rot, Vector2(s, s) * g, 0.0, pos + off))
			ci.draw_texture(t, -ts * 0.5, Color(0, 0, 0, shadow * 0.33))
	ci.draw_set_transform_matrix(base * Transform2D(rot, Vector2(s, s), 0.0, pos))
	ci.draw_texture(t, -ts * 0.5, modulate)
	ci.draw_set_transform_matrix(base)
