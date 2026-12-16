class_name Hud
extends Control
## Oyun içi HUD: can, XP/seviye, malzeme, dalga, geri sayım, duraklatma.
## Yalnızca Events sinyallerini dinler; oyun mantığına doğrudan bağlı değildir.

signal pause_pressed
signal dash_pressed
signal ultimate_pressed

@onready var hp_bar: ProgressBar = %HpBar
@onready var hp_label: Label = %HpLabel
@onready var xp_bar: ProgressBar = %XpBar
@onready var level_label: Label = %LevelLabel
@onready var materials_label: Label = %MaterialsLabel
@onready var bank_label: Label = %BankLabel
@onready var wave_label: Label = %WaveLabel
@onready var timer_label: Label = %TimerLabel
@onready var pause_button: Button = %PauseButton

var _wave: int = 1
var _danger_label: Label   ## "Tehlike 3" rozeti (+ gece dalgasında ay simgesi)
var _night: bool = false
var _boss_box: VBoxContainer   ## üst ortada büyük boss can barları
var _boss_wave: bool = false
var _boss_bars: Array = []     ## [{enemy, bar, label}]
var _banner: Label             ## "EZİCİ GELİYOR!" duyurusu
var ult_button: ActionButton
var dash_button: ActionButton
var _action_box: Control
var _combo_label: Label
var _combo_k: float = 0.0
var _syn_label: Label
var _syn_t: float = 0.0


func _ready() -> void:
	Events.player_health_changed.connect(_on_health_changed)
	Events.xp_changed.connect(_on_xp_changed)
	Events.materials_changed.connect(_on_materials_changed)
	Events.bank_changed.connect(_on_bank_changed)
	_on_bank_changed(RunState.banked_materials)
	Events.wave_started.connect(_on_wave_started)
	Events.boss_phase_started.connect(_on_boss_phase_started)
	Events.wave_timer_changed.connect(_on_timer_changed)
	Events.settings_changed.connect(_refresh_texts)
	pause_button.pressed.connect(pause_pressed.emit)
	_danger_label = Label.new()
	_danger_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_danger_label.add_theme_font_size_override("font_size", 22)
	_danger_label.add_theme_color_override("font_outline_color", Color("1a1418"))
	_danger_label.add_theme_constant_override("outline_size", 6)
	_danger_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	timer_label.add_sibling(_danger_label)
	_refresh_danger()
	_build_boss_ui()
	Events.boss_spawned.connect(_on_boss_spawned)
	_build_actions()
	_restyle()


# ---------------- Görünüm (taslak: portre, bölmeli can, metal butonlar) ----------------

var _lvl_badge: Label

func _restyle() -> void:
	var root := get_node("SafeArea/Root") as Control
	var tl := get_node("SafeArea/Root/TopLeft") as Control
	tl.offset_left = 104.0
	tl.offset_top = 4.0
	tl.offset_right = 104.0 + 272.0
	tl.add_theme_constant_override("separation", 6)
	# portre (karakter) + seviye rozeti
	var ring := Panel.new()
	var rsb := StyleBoxFlat.new()
	rsb.bg_color = Color("2a2018")
	rsb.set_corner_radius_all(46)
	rsb.border_color = Color("c81e2b")
	rsb.set_border_width_all(4)
	rsb.shadow_color = Color(0, 0, 0, 0.6)
	rsb.shadow_size = 6
	ring.add_theme_stylebox_override("panel", rsb)
	ring.position = Vector2(4, 0)
	ring.size = Vector2(92, 92)
	ring.clip_contents = true
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(ring)
	var ch := RunState.get_character()
	if ch:
		var icon := UiKit.character_icon(ch, 1.5)
		icon.position = Vector2(46, 70)
		ring.add_child(icon)
	_lvl_badge = UiKit.label("1", 20, Color("1a1206"))
	_lvl_badge.add_theme_font_override("font", UiFonts.TITLE)
	_lvl_badge.add_theme_constant_override("outline_size", 0)
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = Color("f2b51e")
	bsb.set_corner_radius_all(8)
	bsb.border_color = Color("0b0c0e")
	bsb.set_border_width_all(3)
	bsb.content_margin_left = 8
	bsb.content_margin_right = 8
	_lvl_badge.add_theme_stylebox_override("normal", bsb)
	_lvl_badge.position = Vector2(60, 68)
	_lvl_badge.custom_minimum_size = Vector2(44, 0)
	root.add_child(_lvl_badge)
	level_label.visible = false
	# can çubuğu: koyu yuva, kırmızı dolgu, bölmeler
	var hbg := StyleBoxFlat.new()
	hbg.bg_color = Color("140608")
	hbg.set_corner_radius_all(9)
	hbg.border_color = Color("0b0c0e")
	hbg.set_border_width_all(3)
	var hfill := StyleBoxFlat.new()
	hfill.bg_color = Color("d42a2a")
	hfill.set_corner_radius_all(7)
	hfill.border_color = Color(0, 0, 0, 0)
	hfill.set_border_width_all(3)
	hp_bar.add_theme_stylebox_override("background", hbg)
	hp_bar.add_theme_stylebox_override("fill", hfill)
	hp_bar.custom_minimum_size = Vector2(272, 40)
	var seg := Control.new()
	seg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	seg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	seg.draw.connect(func() -> void:
		seg.draw_rect(Rect2(4, 4, seg.size.x - 8, (seg.size.y - 8) * 0.4), Color(1, 1, 1, 0.12))
		var x := 30.0
		while x < seg.size.x - 6:
			seg.draw_line(Vector2(x, 4), Vector2(x, seg.size.y - 4), Color(0, 0, 0, 0.4), 2.0)
			x += 30.0)
	hp_bar.add_child(seg)
	hp_bar.move_child(seg, 0)
	hp_label.add_theme_font_override("font", UiFonts.TITLE)
	hp_label.add_theme_font_size_override("font_size", 24)
	hp_label.add_theme_color_override("font_outline_color", Color.BLACK)
	hp_label.add_theme_constant_override("outline_size", 7)
	hp_bar.move_child(hp_label, hp_bar.get_child_count() - 1)
	# XP: ince yeşil çizgi
	var xbg := hbg.duplicate() as StyleBoxFlat
	xbg.bg_color = Color("06100a")
	xbg.set_border_width_all(2)
	xbg.set_corner_radius_all(7)
	var xfill := StyleBoxFlat.new()
	xfill.bg_color = Color("7ad04a")
	xfill.set_corner_radius_all(6)
	xp_bar.add_theme_stylebox_override("background", xbg)
	xp_bar.add_theme_stylebox_override("fill", xfill)
	xp_bar.custom_minimum_size = Vector2(220, 14)
	# malzeme: elmas simgesi + kalın rakam
	var mrow := get_node("SafeArea/Root/TopLeft/MaterialsRow") as HBoxContainer
	(mrow.get_node("MaterialIcon") as CanvasItem).visible = false
	var mi := UiKit.icon("material", 34)
	mrow.add_child(mi)
	mrow.move_child(mi, 0)
	materials_label.add_theme_font_override("font", UiFonts.TITLE)
	materials_label.add_theme_font_size_override("font_size", 30)
	materials_label.add_theme_color_override("font_outline_color", Color.BLACK)
	bank_label.add_theme_font_override("font", UiFonts.TITLE)
	# dalga hapı + büyük sayaç
	var wsb := StyleBoxFlat.new()
	wsb.bg_color = Color(0, 0, 0, 0.7)
	wsb.set_corner_radius_all(8)
	wsb.border_color = Color("0b0c0e")
	wsb.set_border_width_all(2)
	wsb.content_margin_left = 12
	wsb.content_margin_right = 12
	wave_label.add_theme_stylebox_override("normal", wsb)
	wave_label.add_theme_font_override("font", UiFonts.STENCIL)
	wave_label.add_theme_font_size_override("font_size", 22)
	wave_label.add_theme_color_override("font_color", Color("ffc83d"))
	wave_label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	timer_label.add_theme_font_override("font", UiFonts.TITLE)
	timer_label.add_theme_font_size_override("font_size", 64)
	timer_label.add_theme_color_override("font_outline_color", Color.BLACK)
	timer_label.add_theme_constant_override("outline_size", 10)
	_danger_label.add_theme_color_override("font_color", Color("ff8a5a"))
	_danger_label.add_theme_font_size_override("font_size", 18)
	# duraklat: koyu metal buton
	pause_button.add_theme_stylebox_override("normal", UiKit.btn_style(Color("3b3f47")))
	pause_button.add_theme_stylebox_override("hover", UiKit.btn_style(Color("454a53")))
	pause_button.add_theme_stylebox_override("pressed", UiKit.btn_style(Color("2f3238"), true))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		pause_button.add_theme_color_override(k, Color.WHITE)
	# sinerji listesi: yarı saydam kutuda
	var ssb := StyleBoxFlat.new()
	ssb.bg_color = Color(0, 0, 0, 0.5)
	ssb.set_corner_radius_all(10)
	ssb.content_margin_left = 10
	ssb.content_margin_right = 10
	ssb.content_margin_top = 4
	ssb.content_margin_bottom = 4
	_syn_label.add_theme_stylebox_override("normal", ssb)
	_syn_label.add_theme_font_size_override("font_size", 17)


# ---------------- Ulti / Kaçış / Kombo ----------------

func _build_actions() -> void:
	_action_box = Control.new()
	_action_box.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_action_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_action_box)
	# Dikey ekran: sağ başparmak bölgesi (alt sağ), sistem hareket çubuğundan biraz yukarıda
	ult_button = ActionButton.new(tr("HUD_ULT"), Color("ff6a3a"), 140.0)
	ult_button.ready_glow = true
	ult_button.icon_tex = load("res://assets/ui/icons/bolt.png")
	ult_button.position = Vector2(-172, -212)
	ult_button.set_fill(0.0)
	ult_button.pressed.connect(ultimate_pressed.emit)
	_action_box.add_child(ult_button)
	dash_button = ActionButton.new(tr("HUD_DASH"), Color("6ad0ff"), 104.0)
	dash_button.icon_tex = load("res://assets/ui/icons/dash.png")
	dash_button.position = Vector2(-300, -150)
	dash_button.pressed.connect(dash_pressed.emit)
	_action_box.add_child(dash_button)
	_combo_label = Label.new()
	_combo_label.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	_combo_label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_combo_label.offset_right = -24
	_combo_label.offset_top = -120
	_combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_combo_label.add_theme_font_size_override("font_size", 40)
	_combo_label.add_theme_color_override("font_outline_color", Color("1a1418"))
	_combo_label.add_theme_constant_override("outline_size", 9)
	_combo_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combo_label.pivot_offset = Vector2(160, 30)
	_combo_label.visible = false
	add_child(_combo_label)
	Events.rage_changed.connect(func(v: float, m: float) -> void: ult_button.set_fill(v / m))
	Events.dash_changed.connect(dash_button.set_fill)
	Events.combo_changed.connect(_on_combo)
	_syn_label = Label.new()
	_syn_label.position = Vector2(18, 168)
	_syn_label.add_theme_font_size_override("font_size", 18)
	_syn_label.add_theme_color_override("font_outline_color", Color("1a1418"))
	_syn_label.add_theme_constant_override("outline_size", 6)
	_syn_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_syn_label)
	_refresh_synergies()


## Sol üstte sinerji setleri: "Kundakçı 2/3" (tamamlananlar altın renkte, ★)
func _refresh_synergies() -> void:
	if not RunState.is_active:
		return
	# Karakter kombinasyonu: "KASAPHANE 2/3 · eksik: Bileği Taşı" / tamamlanınca "★ KASAPHANE AKTİF"
	var id := Synergy.active_id()
	var n := Synergy.count(id) if id != "" else 0
	var done := n >= Synergy.NEED
	if id == "" or n <= 0:
		_syn_label.visible = false
		return
	var name := tr(Synergy.name_key(id)).to_upper()
	if done:
		_syn_label.text = "» " + tr("SYN_HUD_ACTIVE").format({"n": name})
	else:
		var missing: PackedStringArray = []
		for p in Synergy.pieces(id):
			if not bool(p[1]):
				missing.append(String(p[0]))
		_syn_label.text = "%s %d/%d · %s" % [name, n, Synergy.NEED, tr("SYN_HUD_MISSING").format({"list": ", ".join(missing)})]
	_syn_label.visible = true
	_syn_label.add_theme_color_override("font_color", Color("ffd84a") if done else Color("d8d0e0"))


## Olay duyurusu (ortada büyük yazı) + isteğe bağlı hedef oku
func announce(text: String, color: Color, target: Node2D = null) -> void:
	var l := UiKit.label(text, 44, color)
	l.set_anchors_preset(Control.PRESET_CENTER_TOP)
	l.grow_horizontal = Control.GROW_DIRECTION_BOTH
	l.offset_top = 240
	l.offset_left = -340
	l.offset_right = 340
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_outline_color", Color("1a1418"))
	l.add_theme_constant_override("outline_size", 10)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	var tw := l.create_tween()
	tw.tween_interval(2.2)
	tw.tween_property(l, "modulate:a", 0.0, 0.6)
	tw.tween_callback(l.queue_free)
	if target:
		var a := EventArrow.new()
		a.target = target
		a.color = color
		add_child(a)
		target.tree_exiting.connect(a.queue_free)


## Sonsuz Mod başlangıcı (ve her 10 dalgada): ekranın ortasında büyük "HAYATTA KAL!" yazısı
func survive_banner(milestone: int = 0) -> void:
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var big := UiKit.label(tr("SURVIVE_TITLE"), 84, Color("ff4f5e"))
	big.add_theme_color_override("font_outline_color", Color("1a0a0c"))
	big.add_theme_constant_override("outline_size", 16)
	box.add_child(big)
	var sub_text := tr("SURVIVE_SUB") if milestone <= 0 else tr("SURVIVE_MILESTONE").format({"n": milestone})
	var sub := UiKit.label(sub_text, 34, Color("ffd84a"))
	sub.add_theme_color_override("font_outline_color", Color("1a0a0c"))
	sub.add_theme_constant_override("outline_size", 10)
	box.add_child(sub)
	for c in box.get_children():
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	box.pivot_offset = box.size * 0.5
	box.scale = Vector2(1.6, 1.6)
	box.modulate.a = 0.0
	var tw := box.create_tween()
	tw.tween_property(box, "modulate:a", 1.0, 0.25)
	tw.parallel().tween_property(box, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(2.4)
	tw.tween_property(box, "modulate:a", 0.0, 0.7)
	tw.tween_callback(box.queue_free)
	Events.screen_shake_requested.emit(0.4, 0.3)
	print("[Vlys] Hayatta kal! | dalga: %d" % RunState.wave)


func action_controls() -> Array[Control]:
	return [ult_button, dash_button]


func _on_combo(n: int) -> void:
	if n < 5:
		_combo_label.visible = false
		return
	_combo_label.visible = true
	_combo_label.text = tr("HUD_COMBO").format({"n": n})
	var col := Color("ffd23a")
	if n >= 100:
		col = Color("ff4a6a")
	elif n >= 50:
		col = Color("ff8a3a")
	_combo_label.add_theme_color_override("font_color", col)
	_combo_k = 1.0


func _tick_combo(delta: float) -> void:
	if _combo_k > 0.0:
		_combo_k = maxf(_combo_k - delta * 6.0, 0.0)
		_combo_label.scale = Vector2.ONE * (1.0 + _combo_k * 0.25)


# ---------------- Boss ----------------

func _build_boss_ui() -> void:
	_boss_box = VBoxContainer.new()
	_boss_box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_boss_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_boss_box.grow_vertical = Control.GROW_DIRECTION_END
	_boss_box.offset_top = 160
	_boss_box.custom_minimum_size = Vector2(640, 0)
	_boss_box.offset_left = -320
	_boss_box.offset_right = 320
	_boss_box.add_theme_constant_override("separation", 4)
	_boss_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_boss_box)
	_banner = UiKit.label("", 54, Color("ff4f5e"))
	_banner.set_anchors_preset(Control.PRESET_CENTER)
	_banner.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_banner.grow_vertical = Control.GROW_DIRECTION_BOTH
	_banner.offset_top = -140
	_banner.offset_bottom = -60
	_banner.offset_left = -350
	_banner.offset_right = 350
	_banner.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner.add_theme_constant_override("outline_size", 12)
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.visible = false
	add_child(_banner)


func _on_boss_spawned(enemy: Node2D) -> void:
	var e := enemy as Enemy
	if e == null:
		return
	var name_text := e.brain.display_name() if e.brain else tr(e.data.name_key)
	var label := UiKit.label(name_text.to_upper(), 26, Color("ffd84a"))
	label.add_theme_constant_override("outline_size", 8)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(640, 30 if _boss_bars.is_empty() else 22)
	bar.max_value = e.max_hp
	bar.value = e.hp
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("2b1d2e")
	bg.set_corner_radius_all(6)
	bg.set_border_width_all(3)
	bg.border_color = Color("1a1418")
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("c8323c")
	fill.set_corner_radius_all(5)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_box.add_child(label)
	_boss_box.add_child(bar)
	_boss_bars.append({"enemy": e, "bar": bar, "label": label, "id": e.get_instance_id()})
	_banner.text = tr("BOSS_INCOMING").format({"name": tr(e.brain.name_key if e.brain and e.brain.name_key != "" else e.data.name_key).to_upper()})
	_banner.visible = true
	_banner.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(1.8)
	tw.tween_property(_banner, "modulate:a", 0.0, 0.5)
	tw.tween_callback(_banner.hide)


func _process(delta: float) -> void:
	_tick_combo(delta)
	_syn_t -= delta
	if _syn_t <= 0.0:
		_syn_t = 1.0
		_refresh_synergies()
	# Boss çubuğu üstte genişçe durur; sinerji listesi onun altına kayar
	# (güvenli alan çentik payıyla aşağı itilse de malzeme satırının üstüne binmez)
	var tl := get_node("SafeArea/Root/TopLeft") as Control
	var tr := tl.get_global_rect()
	var y := tr.end.y + 8.0 - global_position.y
	if not _boss_bars.is_empty():
		y = maxf(y, _boss_box.get_global_rect().end.y + 10.0 - global_position.y)
	_syn_label.position = Vector2(tr.position.x - global_position.x + 2.0, y)
	for i in range(_boss_bars.size() - 1, -1, -1):
		var b: Dictionary = _boss_bars[i]
		var e: Enemy = b["enemy"]
		if not is_instance_valid(e) or not e.is_alive or not e.is_boss():
			(b["bar"] as Node).queue_free()
			(b["label"] as Node).queue_free()
			_boss_bars.remove_at(i)
			continue
		var bar: ProgressBar = b["bar"]
		bar.max_value = e.max_hp
		bar.value = e.hp


func set_night(on: bool) -> void:
	_night = on
	_refresh_danger()


func _refresh_danger() -> void:
	if _danger_label == null:
		return
	var d := RunState.get_danger()
	_danger_label.visible = d.level > 0 or _night
	var text := tr("HUD_DANGER").format({"n": d.level}) if d.level > 0 else ""
	if _night:
		text += ("  " if text != "" else "") + tr("HUD_NIGHT")
	_danger_label.text = text
	_danger_label.add_theme_color_override("font_color", d.color if not _night else Color("9fb4ff"))


func _on_health_changed(current: float, maximum: float) -> void:
	hp_bar.max_value = maximum
	hp_bar.value = current
	hp_label.text = "%d / %d" % [ceili(current), ceili(maximum)]


func _on_xp_changed(current: float, required: float, level: int) -> void:
	xp_bar.max_value = required
	xp_bar.value = current
	level_label.text = tr("HUD_LEVEL").format({"n": level})
	if _lvl_badge:
		_lvl_badge.text = str(level)


func _on_materials_changed(amount: int) -> void:
	materials_label.text = str(amount)


## Önceki dalgadan kalan malzeme: toplananlar bu miktar bitene kadar ikiye katlanır
func _on_bank_changed(amount: int) -> void:
	bank_label.visible = amount > 0
	bank_label.text = "(+%d)" % amount


func _on_wave_started(wave: int, duration: float) -> void:
	_wave = wave
	_boss_wave = false   # boss dalgası önce normal süreyle başlar; süre bitince boss_phase_started gelir
	_refresh_texts()
	timer_label.add_theme_font_size_override("font_size", 60)
	_on_timer_changed(duration)


## Boss dalgasında süre bitti: boss geldi, geri sayım durur, dalga boss ölünce biter
func _on_boss_phase_started(_wave_no: int) -> void:
	_boss_wave = true
	timer_label.text = tr("HUD_KILL_BOSS")
	timer_label.add_theme_font_size_override("font_size", 32)   # dikey: duraklat tuşuna taşmasın
	timer_label.modulate = Color("ff4f5e")


func _on_timer_changed(time_left: float) -> void:
	if _boss_wave:
		return
	var secs := ceili(time_left)
	timer_label.text = str(secs)
	timer_label.modulate = Color("ff4f5e") if secs <= 5 else Color.WHITE


func _refresh_texts() -> void:
	wave_label.text = tr("HUD_WAVE_ENDLESS" if RunState.endless else "HUD_WAVE").format({"n": _wave, "m": RunState.get_config().total_waves})
	level_label.text = tr("HUD_LEVEL").format({"n": RunState.level})
	if _lvl_badge:
		_lvl_badge.text = str(RunState.level)
	_refresh_danger()
