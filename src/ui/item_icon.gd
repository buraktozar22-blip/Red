class_name ItemIcon
extends Node2D
## Eşya ikonu: nadirlik halkası + çizilmiş simge (assets/ui/icons/items/<id>.png, tools/weapon_art/item_icons.js).
## Simge yoksa (ya da PropArt.ENABLED=false: eski görünüm) renkli rozet + baş harf.

var item: ItemData:
	set(v): item = v; _sync_sprite(); queue_redraw()

var _sprite: Sprite2D


static func art_path(it: ItemData) -> String:
	return "res://assets/ui/icons/items/%s.png" % String(it.id)


static func has_art(it: ItemData) -> bool:
	return PropArt.ENABLED and it != null and ResourceLoader.exists(art_path(it))


## Simge Sprite2D ile çizilir (dokunun _draw içinde yüklenmesi beyaz görünüyordu)
func _sync_sprite() -> void:
	if not has_art(item):
		if _sprite:
			_sprite.visible = false
		return
	if _sprite == null:
		_sprite = Sprite2D.new()
		add_child(_sprite)
	_sprite.texture = load(art_path(item))
	_sprite.scale = Vector2.ONE * (54.0 / maxf(_sprite.texture.get_width(), 1.0))
	_sprite.visible = true


func _draw() -> void:
	if item == null:
		return
	if item.icon:
		draw_texture(item.icon, -item.icon.get_size() * 0.5)
		return
	var ring: Color = GameConst.RARITY_COLORS[int(item.rarity)]
	if has_art(item):
		draw_circle(Vector2(0, 4), 36.0, Color(0, 0, 0, 0.25))
		draw_circle(Vector2.ZERO, 36.0, UiKit.OUTLINE)
		draw_circle(Vector2.ZERO, 33.0, ring)
		draw_circle(Vector2.ZERO, 29.0, UiKit.OUTLINE)
		draw_circle(Vector2.ZERO, 27.5, ring.darkened(0.72))
		return
	draw_circle(Vector2(0, 4), 34.0, Color(0, 0, 0, 0.25))
	draw_circle(Vector2.ZERO, 34.0, UiKit.OUTLINE)
	draw_circle(Vector2.ZERO, 31.0, ring)
	draw_circle(Vector2.ZERO, 25.0, UiKit.OUTLINE)
	draw_circle(Vector2.ZERO, 23.0, item.color)
	draw_circle(Vector2(-8, -9), 6.0, Color(1, 1, 1, 0.45))
	var font := ThemeDB.fallback_font
	var letter := TranslationServer.translate(item.name_key).substr(0, 1).to_upper()
	var fs := 30
	var w := font.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(font, Vector2(-w * 0.5, 11), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 8, UiKit.OUTLINE)
	draw_string(font, Vector2(-w * 0.5, 11), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
