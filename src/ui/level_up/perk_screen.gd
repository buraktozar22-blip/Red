class_name PerkScreen
extends Control
## Sonsuz Perki seçimi (20, 25, 30... dalga sonunda): 3 güçlü pasiften biri, tam genişlik kartlar.
## Bekleyen tüm seçimler (RunState.pending_perks) bitince `finished` yayılır.

signal finished

const COLOR := Color("ff5a3c")

var _options: Array[String] = []
var _title: Label
var _sub: Label
var _cards: VBoxContainer


func _ready() -> void:
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.06, 0.04, 0.05, 0.97)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var margin := SafeAreaMargin.new()
	margin.extra_margin = 18
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(margin)
	var root := VBoxContainer.new()
	root.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_theme_constant_override("separation", 18)
	margin.add_child(root)
	_title = UiKit.label("", 54, Color("ffcf4a"))
	_title.add_theme_font_override("font", UiFonts.STENCIL)
	_title.add_theme_color_override("font_outline_color", Color("5a1206"))
	_title.add_theme_constant_override("outline_size", 14)
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(_title)
	_sub = UiKit.label("", 21, Color("e8d8d0"))
	_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(_sub)
	_cards = VBoxContainer.new()
	_cards.add_theme_constant_override("separation", 16)
	root.add_child(_cards)


func open() -> void:
	visible = true
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.15)
	Sfx.play(&"level_up", 0.0, 0.8)
	_next()


func _next() -> void:
	if RunState.pending_perks <= 0:
		visible = false
		finished.emit()
		return
	_title.text = tr("PERK_TITLE")
	_sub.text = tr("PERK_SUBTITLE")
	_options = EndlessPerks.roll()
	if _options.is_empty():   # hepsi en fazla yığında
		RunState.pending_perks = 0
		_next()
		return
	_build()


func _build() -> void:
	for c in _cards.get_children():
		c.queue_free()
	var w := clampf(get_viewport_rect().size.x - 60.0, 420.0, 680.0)
	for i in _options.size():
		var id := _options[i]
		var n := EndlessPerks.stacks(id)
		var b := Button.new()
		b.custom_minimum_size = Vector2(w, 190)
		b.focus_mode = Control.FOCUS_NONE
		var bg := Color("221a1c")
		for st in ["normal", "hover", "pressed"]:
			var sb := UiKit.card_style(COLOR, 0.0, 3, bg.lightened(0.0 if st == "normal" else (0.06 if st == "hover" else 0.14)))
			sb.set_corner_radius_all(20)
			sb.shadow_color = Color(COLOR, 0.35)
			sb.shadow_size = 12
			sb.shadow_offset = Vector2.ZERO
			b.add_theme_stylebox_override(st, sb)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		UiKit.add_shine(b, 0.05)
		var row := HBoxContainer.new()
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		row.offset_left = 22
		row.offset_right = -22
		row.add_theme_constant_override("separation", 20)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(row)
		var ib := PanelContainer.new()
		var isb := UiKit.card_style(COLOR, 0.0, 3, Color("120e0f"))
		isb.set_corner_radius_all(22)
		ib.add_theme_stylebox_override("panel", isb)
		ib.custom_minimum_size = Vector2(118, 118)
		ib.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ib.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ib.add_child(UiKit.icon(EndlessPerks.icon(id), 82))
		row.add_child(ib)
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.add_theme_constant_override("separation", 4)
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(col)
		var tag := UiKit.label((tr("PERK_TAG") + ("  ×%d" % (n + 1) if n > 0 else "")).to_upper(), 16, COLOR.lightened(0.2), HORIZONTAL_ALIGNMENT_LEFT)
		tag.add_theme_font_override("font", UiFonts.STENCIL)
		col.add_child(tag)
		var nl := UiKit.label(EndlessPerks.title(id), 32, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
		nl.add_theme_font_override("font", UiFonts.STENCIL)
		col.add_child(nl)
		var dl := UiKit.label(EndlessPerks.describe(id), 18, Color("d8ccc4"), HORIZONTAL_ALIGNMENT_LEFT)
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		col.add_child(dl)
		for l in [tag, nl, dl]:
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.pressed.connect(_choose.bind(i))
		_cards.add_child(b)
		b.modulate.a = 0.0
		var tw := b.create_tween()
		tw.tween_interval(0.08 * i)
		tw.tween_property(b, "modulate:a", 1.0, 0.15)


func _choose(i: int) -> void:
	if i >= _options.size() or RunState.pending_perks <= 0:
		return
	EndlessPerks.add(_options[i])
	RunState.pending_perks -= 1
	Sfx.play(&"buy")
	Settings.vibrate(30)
	var p := Game.get_player()
	if p:
		p.refresh_stats()
	RunState.save_to_disk()
	_next()


## Test/otomatik: rastgele perk seç
static func auto_pick() -> void:
	while RunState.pending_perks > 0:
		var opts := EndlessPerks.roll()
		if opts.is_empty():
			RunState.pending_perks = 0
			break
		EndlessPerks.add(opts[0])
		RunState.pending_perks -= 1
