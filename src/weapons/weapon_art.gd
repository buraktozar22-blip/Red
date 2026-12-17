class_name WeaponArt
extends RefCounted
## Silah resimleri. Yeni (ChatGPT ile çizilmiş, PropArt.ENABLED): assets/weapons/art/<aile>.png (hem arayüz hem el;
## tutma noktası WeaponArtGrips). Eski (tools/weapon_art/gen.js SVG'den): ui/ (480x180), hand/ (240x90). Yoksa null -> kod çizimi.

static var _cache := {}


static func art(family: StringName) -> Texture2D:
	return _load("res://assets/weapons/art/%s.png" % family) if PropArt.ENABLED else null


static func ui(family: StringName) -> Texture2D:
	var a := art(family)
	return a if a else _load("res://assets/weapons/ui/%s.png" % family)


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
	s.scale = Vector2.ONE * (w / maxf(tex.get_width(), tex.get_height() * 2.4))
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
