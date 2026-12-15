class_name WeaponArt
extends RefCounted
## Silah çizimleri (tools/weapon_art/gen.js ile SVG'den üretilen PNG'ler).
## ui/: arayüz (480x180), hand/: karakterin elinde (240x90, kalın dış çizgi). Yoksa null -> eski kod çizimi.

static var _cache := {}


static func ui(family: StringName) -> Texture2D:
	return _load("res://assets/weapons/ui/%s.png" % family)


static func hand(family: StringName) -> Texture2D:
	return _load("res://assets/weapons/hand/%s.png" % family)


static func _load(path: String) -> Texture2D:
	if not _cache.has(path):
		_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return _cache[path]


## Arayüz ikonu: ortalanmış Sprite2D, genişliği w piksel
static func sprite(family: StringName, w: float) -> Node2D:
	var tex := ui(family)
	if tex == null:
		return null
	var s := Sprite2D.new()
	s.texture = tex
	s.scale = Vector2.ONE * (w / tex.get_width())
	return s


## Arayüz ikonu (Control): ortalanır, oranı korunur
static func rect(family: StringName, min_size: Vector2) -> TextureRect:
	var t := TextureRect.new()
	t.texture = ui(family)
	t.custom_minimum_size = min_size
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t
