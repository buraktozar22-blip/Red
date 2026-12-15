class_name UiKit
extends RefCounted
## Koddan kurulan ekranlar (mağaza, karakter seçimi) için ortak stil ve ikon yardımcıları.

const OUTLINE := Color("0e0f12")
const CARD_BG := Color("23262c")   ## koyu metal panel
const EDGE := Color("0b0c0e")       ## buton/panel dış hattı
const GOLD := Color("ffd84a")


static func card_style(border: Color, lighten: float = 0.0, width: int = 6, bg: Color = CARD_BG) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg.lightened(lighten)
	sb.border_color = border
	sb.set_border_width_all(mini(width, 4))
	sb.set_corner_radius_all(16)
	sb.set_content_margin_all(10)
	sb.shadow_color = Color(0, 0, 0, 0.55)
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(0, 6)
	sb.anti_aliasing = true
	return sb


## Kartın kenarına nadirlik rengiyle hafif parıltı (taslaktaki ışıltı)
static func glow_style(border: Color, bg: Color = CARD_BG) -> StyleBoxFlat:
	var sb := card_style(border, 0.0, 3, bg)
	sb.shadow_color = Color(border, 0.35)
	sb.shadow_size = 14
	sb.shadow_offset = Vector2.ZERO
	return sb


## Koyu metal panel (siyah hat + gölge)
static func metal_panel(radius: int = 16) -> StyleBoxFlat:
	var sb := card_style(EDGE, 0.0, 3)
	sb.set_corner_radius_all(radius)
	return sb


static func label(text: String, size: int = 24, color: Color = Color.WHITE, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", OUTLINE)
	l.add_theme_constant_override("outline_size", maxi(4, size / 5))
	return l


static func button(text: String, size: int = 26, min_size := Vector2(0, 64), color: Color = Color("3b3f47")) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = min_size
	b.add_theme_font_override("font", UiFonts.STENCIL)
	b.add_theme_font_size_override("font_size", size)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.4))
	b.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.55))
	b.add_theme_constant_override("outline_size", maxi(4, size / 6))
	b.add_theme_stylebox_override("normal", btn_style(color))
	b.add_theme_stylebox_override("hover", btn_style(color.lightened(0.08)))
	b.add_theme_stylebox_override("pressed", btn_style(color.darkened(0.08), true))
	b.add_theme_stylebox_override("disabled", btn_style(Color("2c2e33")))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	add_shine(b)
	return b


## Basılabilir 3B buton: siyah hat, altta kalın "derinlik", gölge
static func btn_style(color: Color, pressed := false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.border_color = EDGE
	sb.set_border_width_all(3)
	sb.border_width_bottom = 3 if pressed else 8
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10 if pressed else 6
	sb.content_margin_bottom = 4 if pressed else 8
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 5)
	sb.anti_aliasing = true
	return sb


## Üst yarıya yarı saydam parlaklık (taslaktaki gradyan hissi)
static func add_shine(c: Control, alpha := 0.13) -> void:
	var p := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, alpha)
	sb.corner_radius_top_left = 11
	sb.corner_radius_top_right = 11
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.anchor_right = 1.0
	p.anchor_bottom = 0.45
	p.offset_left = 3
	p.offset_top = 3
	p.offset_right = -3
	c.add_child(p)
	c.move_child(p, 0)


## Ortalanmış Node2D ikon taşıyan kutu (Control boyutu değişince ortalar)
static func icon_box(node: Node2D, min_size: Vector2, offset := Vector2.ZERO) -> Control:
	var c := Control.new()
	c.custom_minimum_size = min_size
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(node)
	var recenter := func() -> void: node.position = c.size * 0.5 + offset * node.scale.x
	c.resized.connect(recenter)
	recenter.call()
	return c


## assets/ui/icons/<ad>.png (tools/weapon_art/icons.js) -> TextureRect
static func icon(icon_name: String, px: float) -> TextureRect:
	var t := TextureRect.new()
	var path := "res://assets/ui/icons/%s.png" % icon_name
	t.texture = load(path) if ResourceLoader.exists(path) else null
	t.custom_minimum_size = Vector2(px, px)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## Simgeli satır: [ikon] metin
static func icon_label(icon_name: String, text: String, size: int = 20, color: Color = Color.WHITE, px: float = 0.0) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(icon(icon_name, px if px > 0.0 else size * 1.4))
	var l := label(text, size, color, HORIZONTAL_ALIGNMENT_LEFT)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(l)
	return h


static func weapon_icon(data: WeaponData, s: float = 1.4) -> Node2D:
	var art := WeaponArt.sprite(data.family, 74.0 * s)   # çizim varsa (tools/weapon_art)
	if art:
		return art
	var w := Weapon.new()
	w.setup(data, null)
	w.z_index = 0
	w.scale = Vector2(s, s)
	w.set_physics_process(false)
	return w


## Halkadaki gibi çizilen silah ikonunun yatay ortalama kaydırması
static func weapon_offset(data: WeaponData) -> Vector2:
	if WeaponArt.ui(data.family):
		return Vector2.ZERO
	return Vector2(-18.0 if data.is_melee() or data.style == WeaponData.Style.SHOT else -10.0, 0)


static func item_icon(item: ItemData, s: float = 1.0) -> Node2D:
	var n := ItemIcon.new()
	n.item = item
	n.scale = Vector2(s, s)
	return n


static func character_icon(c: CharacterData, s: float = 1.6) -> Node2D:
	var v := AdventurerVisual.new()
	v.size_scale = s
	v.outline_width = 2.6
	v.show_ring = false
	v.apply_character(c)
	return v


## "Hasar 10 · 0.8 sn · Menzil 420" gibi çok satırlı silah açıklaması
static func weapon_desc(data: WeaponData) -> String:
	var scale_key := "STAT_MELEE_DAMAGE" if data.is_melee() else "STAT_RANGED_DAMAGE"
	var lines: PackedStringArray = []
	if WeaponDB.is_signature(String(data.family)):   # mesleğin imza silahı
		lines.append(_t("WEAPON_SIGNATURE").format({"n": int(WeaponDB.SIGNATURE_BONUS)}))
	var dmg := "%s: %s" % [_t("SHOP_DAMAGE"), _num(data.base_damage)]
	if data.projectile_count > 1:
		dmg += " x%d" % data.projectile_count
	lines.append(dmg)
	lines.append("(+%d%% %s)" % [int(round(data.stat_scaling * 100.0)), _t(scale_key)])
	lines.append("%s: %s %s" % [_t("SHOP_COOLDOWN"), _num(data.cooldown), _t("SHOP_SECONDS")])
	lines.append("%s: %d" % [_t("SHOP_RANGE"), int(data.attack_range)])
	if data.crit_chance >= 0.1:
		lines.append("%s: %d%%" % [_t("STAT_CRIT_CHANCE"), int(round(data.crit_chance * 100.0))])
	if data.pierce > 0 and data.pierce < 50:
		lines.append(_t("SHOP_PIERCE").format({"n": data.pierce}))
	if data.aoe_radius > 0.0:
		lines.append(_t("SHOP_AOE"))
	for fx in data.effects:
		var pct := "" if fx.chance >= 1.0 else " %d%%" % int(round(fx.chance * 100.0))
		if fx is BleedEffect:
			lines.append(_t("SHOP_BLEED") + pct)
		elif fx is BurnEffect:
			lines.append(_t("SHOP_BURN") + pct)
		elif fx is SlowEffect:
			lines.append(_t("SHOP_SLOW") + pct)
		elif fx is PoisonEffect:
			lines.append(_t("SHOP_POISON") + pct)
	if data.tier >= 4:
		lines.append(_t("T4_" + Weapon.tier4_kind(data).to_upper()).format({"n": Weapon.tier4_every(data)}))
	return "\n".join(lines)


## Simgeli özellik satırları [[ikon, metin], ...] (mağaza / silah seçimi kartları)
static func weapon_rows(data: WeaponData) -> Array:
	var rows: Array = []
	var dmg := _num(data.base_damage) + (" x%d" % data.projectile_count if data.projectile_count > 1 else "")
	dmg += "  (+%d%% %s)" % [int(round(data.stat_scaling * 100.0)), _t("STAT_MELEE_DAMAGE" if data.is_melee() else "STAT_RANGED_DAMAGE")]
	rows.append(["damage_pct", dmg])
	rows.append(["clock", "%s %s" % [_num(data.cooldown), _t("SHOP_SECONDS")]])
	rows.append(["attack_range", str(int(data.attack_range))])
	if data.crit_chance >= 0.1:
		rows.append(["crit_chance", "%s %d%%" % [_t("STAT_CRIT_CHANCE"), int(round(data.crit_chance * 100.0))]])
	if data.pierce > 0 and data.pierce < 50:
		rows.append(["pierce", _t("SHOP_PIERCE").format({"n": data.pierce})])
	if data.aoe_radius > 0.0:
		rows.append(["bolt", _t("SHOP_AOE")])
	for fx in data.effects:
		var pct := "" if fx.chance >= 1.0 else " %d%%" % int(round(fx.chance * 100.0))
		if fx is BleedEffect:
			rows.append(["bleed", _t("SHOP_BLEED") + pct])
		elif fx is BurnEffect:
			rows.append(["bolt", _t("SHOP_BURN") + pct])
		elif fx is SlowEffect:
			rows.append(["dodge", _t("SHOP_SLOW") + pct])
		elif fx is PoisonEffect:
			rows.append(["life_steal", _t("SHOP_POISON") + pct])
	if data.tier >= 4:
		rows.append(["skull", _t("T4_" + Weapon.tier4_kind(data).to_upper()).format({"n": Weapon.tier4_every(data)})])
	return rows


## Satırları kutuya dizer
static func rows_box(rows: Array, size: int = 19) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for r in rows:
		var h := icon_label(String(r[0]), String(r[1]), size, Color("ece6dc"), size * 1.35)
		(h.get_child(1) as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		(h.get_child(1) as Label).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_child(h)
	return v


## Nadirlik/tier rozeti ("TIER II", "NADİR")
static func badge(text: String, color: Color, size: int = 15) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 9
	sb.content_margin_right = 9
	sb.content_margin_top = 1
	sb.content_margin_bottom = 1
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := label(text, size, Color("0b0b0d"))
	l.add_theme_font_override("font", UiFonts.STENCIL)
	l.add_theme_constant_override("outline_size", 0)
	p.add_child(l)
	return p


static func _num(v: float) -> String:
	return str(int(v)) if is_equal_approx(v, roundf(v)) else ("%.2f" % v).rstrip("0").rstrip(".")


static func _t(key: String) -> String:
	return TranslationServer.translate(key)


## 1234567 -> "1.234.567"
static func thousands(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "." + s.right(3) + out
		s = s.left(s.length() - 3)
	return ("-" if n < 0 else "") + s + out


## Elmas çizimi (count tane üst üste)
static func gem_art(min_size: Vector2, count: int = 1, scale: float = 1.6) -> Control:
	var ic := Control.new()
	ic.custom_minimum_size = min_size
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.draw.connect(func() -> void:
		for i in count:
			var c := ic.size * 0.5 + Vector2((i - (count - 1) * 0.5) * 14.0 * scale * 0.6, (i % 2) * 6.0)
			var s := scale
			ic.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10) * s, c + Vector2(10, -2) * s, c + Vector2(0, 11) * s, c + Vector2(-10, -2) * s]), Color("6fe0ff"))
			ic.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10) * s, c + Vector2(10, -2) * s, c + Vector2(0, -2) * s]), Color("c8f6ff"))
			ic.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -2) * s, c + Vector2(10, -2) * s, c + Vector2(0, 11) * s]), Color("2fa8d8")))
	return ic
