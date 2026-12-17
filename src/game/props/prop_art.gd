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


## Karakter resmi (assets/chars/<id>.png), yoksa null
static func char_tex(id: StringName) -> Texture2D:
	var path := "res://assets/chars/%s.png" % id
	return load(path) if ResourceLoader.exists(path) else null


## asset("zombies/runner") -> res://assets/zombies/runner.png (önbellekli; yoksa null)
static func asset(key: String) -> Texture2D:
	var k := "@" + key
	if not _cache.has(k):
		var path := "res://assets/%s.png" % key
		_cache[k] = load(path) if ResourceLoader.exists(path) else null
	return _cache[k]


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


## Tek kare çizilmiş figürü (karakter/zombi/boss) parçalara bölüp oynatır: bacaklar sırayla kalkar
## (diz bükülür gibi kısalır), gövde kalçadan sallanır, kollar ters yönde savrulur, kafa gecikmeli
## sallanır; dururken nefes alır. base: çağıranın dönüşümü; r: resmin yerel dikdörtgeni (ayak altta).
## p: adım fazı (radyan), m: hareket miktarı (0..1), br: nefes (-1..1).
## o: {"head": kafa alt sınırı, "legs": bacak üst sınırı, "arm_u": kol genişliği, "arm_v": omuz} (oran)
static func draw_rig(ci: CanvasItem, t: Texture2D, base: Transform2D, r: Rect2, p: float, m: float,
		br: float, o: Dictionary = {}) -> void:
	var hv: float = o.get("head", 0.36)
	var lv: float = o.get("legs", 0.74)
	var au: float = o.get("arm_u", 0.3)
	var av: float = o.get("arm_v", 0.28)
	var amp: float = o.get("amp", 1.0)
	var tn: float = o.get("turn", 0.0)   # yana dönüş (0..1): +x yönüne (bakış yönü) bakar
	var w := r.size.x
	var s := sin(p) * m
	var lift := r.size.y * 0.055 * amp
	# Bacaklar (önce; gövde üst kısımlarını örter -> kalkan bacak kısalır, diz bükülmüş gibi)
	_part(ci, t, base, r, Rect2(0.0, lv, 0.5, 1.0 - lv), Vector2(0.3, lv),
		Vector2(-tn * w * 0.04 + s * tn * w * 0.08, -maxf(s, 0.0) * lift), s * 0.10 * amp)
	_part(ci, t, base, r, Rect2(0.5, lv, 0.5, 1.0 - lv), Vector2(0.7, lv),
		Vector2(tn * w * 0.04 - s * tn * w * 0.08, -maxf(-s, 0.0) * lift), s * 0.10 * amp)
	# Gövde kalçadan sallanır; adım basışında hafif çöker, nefeste şişer
	var dip := (absf(cos(p)) - 0.5) * m * r.size.y * 0.025 * amp
	var torso := _xf(base, r, Vector2(0.5, lv + 0.04), Vector2(tn * w * 0.03, dip), s * 0.045 * amp + br * 0.012)
	var tsz := Vector2(t.get_size())
	var arm := -s * 0.11 * amp
	if tn > 0.05:   # arka kol (-x) gövdenin ARKASINDA: içe kayar, gölgede kalır, adımla öne-arkaya savrulur
		ci.draw_set_transform_matrix(_xf(torso, r, Vector2(au, av + 0.05), Vector2(tn * w * 0.16, -br * 0.4), arm * (1.0 + tn)))
		var bf := Rect2(0.0, av, au + 0.05, lv + 0.06 - av)
		ci.draw_texture_rect_region(t, _dst(r, bf), _src(tsz, bf), Color(1, 1, 1).darkened(0.3 * tn))
	ci.draw_set_transform_matrix(torso)
	var tu := au * 0.7   # kol sütunları gövdeden çıkarılır (yoksa kol çift görünür); bir şerit üst üste biner
	var tr := Rect2(tu, hv - 0.06, 1.0 - 2.0 * tu, lv + 0.08 - (hv - 0.06))
	# kolların altında kalan yerde gövdenin üst kısmı (omuz-sırt) tam genişlik: boşluk kalmasın
	ci.draw_texture_rect_region(t, _dst(r, Rect2(0.0, hv - 0.06, 1.0, av - hv + 0.08)),
		_src(tsz, Rect2(0.0, hv - 0.06, 1.0, av - hv + 0.08)))
	ci.draw_texture_rect_region(t, _dst(r, tr), _src(tsz, tr))
	# Kollar gövdeyle birlikte, omuzdan ters yönde savrulur (nefeste hafif açılır); dönükken ön kol öne kayar
	if tn <= 0.05:
		_part(ci, t, torso, r, Rect2(0.0, av, au + 0.05, lv + 0.06 - av), Vector2(au, av + 0.05),
			Vector2(0, -br * 0.4), arm + br * 0.02)
	_part(ci, t, torso, r, Rect2(0.95 - au, av, au + 0.05, lv + 0.06 - av), Vector2(1.0 - au, av + 0.05),
		Vector2(-tn * w * 0.06, -br * 0.4), -arm * tn + arm * (1.0 - tn) - br * 0.02)
	# Kafa en üstte: gecikmeli sallanma + nefeste hafif inip kalkma
	var hp := sin(p - 0.7) * m
	_part(ci, t, torso, r, Rect2(0.12, 0.0, 0.76, hv), Vector2(0.5, hv),
		Vector2(tn * w * 0.09, dip * 0.6 - br * 0.6), hp * 0.07 * amp + br * 0.015 + tn * 0.06)
	ci.draw_set_transform_matrix(base)


static func _dst(r: Rect2, f: Rect2) -> Rect2:
	return Rect2(r.position + f.position * r.size, f.size * r.size)


static func _src(ts: Vector2, f: Rect2) -> Rect2:
	return Rect2(f.position * ts, f.size * ts)


static func _xf(base: Transform2D, r: Rect2, pivot_f: Vector2, off: Vector2, rot: float) -> Transform2D:
	var pv := r.position + pivot_f * r.size
	return base * Transform2D(rot, pv + off) * Transform2D(0.0, -pv)


static func _part(ci: CanvasItem, t: Texture2D, base: Transform2D, r: Rect2, f: Rect2, pivot_f: Vector2,
		off: Vector2, rot: float) -> void:
	ci.draw_set_transform_matrix(_xf(base, r, pivot_f, off, rot))
	ci.draw_texture_rect_region(t, _dst(r, f), _src(Vector2(t.get_size()), f))
