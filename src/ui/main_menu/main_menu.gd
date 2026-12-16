extends Control
## Ana menü (zombi kıyameti teması). Tamamı koddan kurulur:
##   MenuBackground (kızıl ay, yıkık şehir, sisten gelen sürü, ay ışığında tüfekli hayatta kalan)
##   Dikey düzen: üstte elmas / en iyi dalga göstergeleri, ayın önünde TitleLogo ("REDHORDE"),
##   altta (başparmak bölgesi) [Devam Et] + OYNA + haftalık + 3x2 kutucuklar, en altta REKLAMLARI KALDIR
## Akış: OYNA -> Hayatta Kalan seçimi -> Tehlike Kademesi seçimi -> Başlangıç silahı -> oyun.

const BTN_W := 640.0   ## dikey ekran (720 genişlik) buton genişliği

var _buttons: VBoxContainer
var _settings_open: bool = false


func _ready() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	if GameArgs.has("--play"):   # Web ölçümü: ?play&test-wave=8&perf doğrudan oyuna girer
		get_tree().change_scene_to_file.call_deferred(GameConst.SCENE_GAME)
		return
	Sfx.music(&"menu")
	Ads.show_banner()   # banner yalnızca ana menüde (oyun sırasında joystick'i kapatmasın)
	tree_exiting.connect(Ads.hide_banner)
	add_child(MenuBackground.new())

	var margin := SafeAreaMargin.new()
	margin.extra_margin = 4
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(margin)
	var pad := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		pad.add_theme_constant_override("margin_" + side, 18)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(pad)
	# Dikey ekran: üstte göstergeler, ayın önünde logo, ortada sahne (kahraman + sürü),
	# altta başparmak bölgesinde butonlar; en altta REKLAMLARI KALDIR için boşluk
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(col)
	col.add_child(_top_bar())
	col.add_child(_spacer(0.6))

	var logo := TitleLogo.new()
	logo.font_size = 104
	logo.subtitle = tr("MENU_SUBTITLE")
	col.add_child(logo)
	col.add_child(_spacer(0.5))
	col.add_child(_side_badges())
	col.add_child(_spacer(1.0))

	_buttons = VBoxContainer.new()
	_buttons.add_theme_constant_override("separation", 14)
	_buttons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_buttons)
	_buttons.add_child(_weekly_strip())
	_buttons.add_child(_play_button())
	if SaveManager.has_run_save():
		var cb := UiKit.button("▶▶  " + tr("MENU_CONTINUE").to_upper(), 26, Vector2(0, 74))
		cb.pressed.connect(_on_continue)
		_buttons.add_child(cb)
	if not Ads.ad_free():
		var na := _no_ads_button()
		na.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		_buttons.add_child(na)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 4)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(gap)
	col.add_child(_tab_bar())

	var version := UiKit.label(_version_text(), 18, Color(1, 1, 1, 0.45), HORIZONTAL_ALIGNMENT_RIGHT)
	version.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	version.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	version.grow_vertical = Control.GROW_DIRECTION_BEGIN
	version.offset_left = -420
	version.offset_top = -34
	version.offset_right = -14
	version.offset_bottom = -8
	version.offset_top = -26
	version.offset_bottom = -4
	add_child(version)

	_intro(logo)
	if NickDialog.needed():   # ilk açılış: sıralamada görünecek takma ad
		add_child(NickDialog.new())
	# biten sezonun ödülü (ayda bir kez; dünya sırası sorulur)
	Season.check_rewards(func(summary: Dictionary) -> void:
		if is_inside_tree():
			add_child.call_deferred(SeasonDialog.new(summary)))
	if "--open-settings" in GameArgs.user():   # CI ekran görüntüsü
		_open_settings()


# ---------------- Taslak düzeni: üst çubuk, yan rozetler, haftalık şerit, OYNA, alt sekmeler ----------------

func _last_character() -> CharacterData:
	var id := String(SaveManager.meta.get("last_character", "veteran"))
	var c := CharacterDB.get_character(id)
	return c if c else CharacterDB.get_character("veteran")


## Kare portre kutusu (karakter çizimi)
func _portrait(px: float, border: Color) -> Control:
	var p := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("2a2018")
	sb.set_corner_radius_all(14)
	sb.border_color = border
	sb.set_border_width_all(3)
	p.add_theme_stylebox_override("panel", sb)
	p.custom_minimum_size = Vector2(px, px)
	p.clip_contents = true
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var c := _last_character()
	if c:
		var icon := UiKit.character_icon(c, px / 58.0)
		icon.position = Vector2(px * 0.5, px * 0.78)
		p.add_child(icon)
	return p


func _pill(icon_name: String, text_value: String, size: int = 24) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.045, 0.05, 0.82)
	sb.set_corner_radius_all(22)
	sb.border_color = Color.BLACK
	sb.set_border_width_all(2)
	sb.content_margin_left = 8
	sb.content_margin_right = 16
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h := UiKit.icon_label(icon_name, text_value, size, Color.WHITE, size * 1.4)
	(h.get_child(1) as Label).add_theme_font_override("font", UiFonts.TITLE)
	p.add_child(h)
	return p


func _top_bar() -> Control:
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	outer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer.add_child(row)
	row.add_child(_portrait(78, Color("f2b51e")))
	var who := VBoxContainer.new()
	who.alignment = BoxContainer.ALIGNMENT_CENTER
	who.mouse_filter = Control.MOUSE_FILTER_IGNORE
	who.add_theme_constant_override("separation", 0)
	row.add_child(who)
	who.add_child(UiKit.label(Leaderboard.player_name(), 24, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT))
	var best := int(SaveManager.meta["stats"].get("best_wave", 0))
	who.add_child(UiKit.icon_label("hourglass", tr("MENU_BEST").format({"n": best}), 17, Color("ffc83d"), 22))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(sp)
	var gems := _pill("gem", UiKit.thousands(int(SaveManager.meta.get("gems", 0))), 26)
	gems.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(gems)
	# 2. satır: günlük hediye (ödüllü reklam) / başlangıç paketi
	var r2 := HBoxContainer.new()
	r2.add_theme_constant_override("separation", 10)
	r2.alignment = BoxContainer.ALIGNMENT_END
	r2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var left := Ads.daily_left("gift", Ads.DAILY_GIFTS)
	if left > 0 and Ads.rewarded_ready("gift"):
		var gift := UiKit.button(tr("AD_GIFT").format({"n": Ads.DAILY_GIFT_GEMS, "left": left}), 17, Vector2(0, 46), Color("2a6f9a"))
		gift.pressed.connect(func() -> void:
			gift.disabled = true
			if await Ads.rewarded("gift"):
				Ads.daily_use("gift")
				SaveManager.add_gems(Ads.DAILY_GIFT_GEMS)
				Sfx.play(&"buy")
				SceneRouter.go_to(GameConst.SCENE_MAIN_MENU)
			gift.disabled = false)
		r2.add_child(gift)
	if Products.starter_offer_left() > 0 and Ads.iap_available():
		var stp := UiKit.button(tr("STARTER_MENU"), 17, Vector2(0, 46), Color("c8501e"))
		stp.pressed.connect(func() -> void:
			UiSound.click()
			SaveManager.meta["market_tab"] = 4
			SceneRouter.go_to(GameConst.SCENE_SHELTER))
		r2.add_child(stp)
	if r2.get_child_count() > 0:
		outer.add_child(r2)
	return outer


## Yan rozet (kare metal kutu: ikon + ad + değer; uyarı noktası)
func _badge_tile(icon_name: String, title: String, value: String, value_col: Color, action: Callable, alert := false) -> Control:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(108, 108)
	b.add_theme_stylebox_override("normal", UiKit.btn_style(Color("2a2d33")))
	b.add_theme_stylebox_override("hover", UiKit.btn_style(Color("33373e")))
	b.add_theme_stylebox_override("pressed", UiKit.btn_style(Color("24272c"), true))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_top = 6
	v.offset_bottom = -8
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var ic := UiKit.icon(icon_name, 48)
	v.add_child(ic)
	var t := UiKit.label(title, 15, Color("e8e2d8"))
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(t)
	if value != "":
		var vl := UiKit.label(value, 15, value_col)
		vl.add_theme_font_override("font", UiFonts.TITLE)
		vl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(vl)
	if alert:
		var dot := UiKit.label("!", 18, Color.WHITE)
		var dsb := StyleBoxFlat.new()
		dsb.bg_color = Color("e3262f")
		dsb.set_corner_radius_all(14)
		dsb.border_color = Color.BLACK
		dsb.set_border_width_all(2)
		dot.add_theme_stylebox_override("normal", dsb)
		dot.custom_minimum_size = Vector2(28, 28)
		dot.position = Vector2(88, -8)
		b.add_child(dot)
	b.pressed.connect(func() -> void:
		UiSound.click()
		action.call())
	return b


func _side_badges() -> Control:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := VBoxContainer.new()
	l.add_theme_constant_override("separation", 14)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(l)
	var qd := Quests.done_count()
	l.add_child(_badge_tile("gift", tr("MENU_T_DAILY"), "%d/3" % qd, Color("8fe04a"), SceneRouter.go_to.bind(GameConst.SCENE_DAILY), qd < 3))
	var pass_n := SeasonPass.claimable_count()
	l.add_child(_badge_tile("ticket", tr("MENU_PASS").get_slice(" ", 0), "%d/%d" % [SeasonPass.tier(), SeasonPass.TIERS], Color("ffc83d"),
			SceneRouter.go_to.bind(GameConst.SCENE_PASS), pass_n > 0))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(sp)
	var r := VBoxContainer.new()
	r.add_theme_constant_override("separation", 14)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(r)
	r.add_child(_badge_tile("trophy", tr("MENU_T_RANK"), "", Color.WHITE, SceneRouter.go_to.bind(GameConst.SCENE_LEADERBOARD)))
	r.add_child(_badge_tile("gear", tr("MENU_T_SETTINGS"), "", Color.WHITE, _open_settings))
	if not (OS.has_feature("mobile") or OS.has_feature("web")):
		r.add_child(_badge_tile("lock", tr("MENU_T_QUIT"), "", Color.WHITE, get_tree().quit))
	return row


## Haftalık meydan okuma şeridi: sarı-siyah uyarı bandı + kurallar + kalan süre
func _weekly_strip() -> Control:
	var wk := Weekly.setup()
	var names := PackedStringArray()
	for m: StringName in wk["mutators"]:
		names.append(Weekly.mutator_name(m))
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 104)
	var sb := UiKit.card_style(Color("0b0c0e"), 0.0, 3, Color("202328"))
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_stylebox_override("hover", UiKit.card_style(Color("0b0c0e"), 0.04, 3, Color("202328")))
	b.add_theme_stylebox_override("pressed", UiKit.card_style(Color("0b0c0e"), 0.08, 3, Color("202328")))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var hz := Control.new()   # sol kenarda uyarı şeridi
	hz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hz.position = Vector2(4, 4)
	hz.size = Vector2(14, 96)
	hz.draw.connect(func() -> void:
		hz.draw_rect(Rect2(Vector2.ZERO, hz.size), Color("f2b51e"))
		var y := -14.0
		while y < hz.size.y:
			hz.draw_colored_polygon(PackedVector2Array([Vector2(0, y), Vector2(14, y - 10), Vector2(14, y), Vector2(0, y + 10)]), Color("141414"))
			y += 20.0)
	b.add_child(hz)
	var h := HBoxContainer.new()
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 32
	h.offset_right = -18
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(h)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(v)
	var t := UiKit.label(tr("WEEKLY_TITLE").to_upper(), 24, Color("ffc83d"), HORIZONTAL_ALIGNMENT_LEFT)
	t.add_theme_font_override("font", UiFonts.STENCIL)
	v.add_child(t)
	var rl := UiKit.label(" · ".join(names), 18, Color("cfc8bd"), HORIZONTAL_ALIGNMENT_LEFT)
	rl.clip_text = true
	v.add_child(rl)
	var secs := Weekly.seconds_left()
	var left := "%dG %dS" % [secs / 86400, (secs % 86400) / 3600] if TranslationServer.get_locale().begins_with("tr") \
			else "%dd %dh" % [secs / 86400, (secs % 86400) / 3600]
	var tl := UiKit.label(left, 30, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
	tl.add_theme_font_override("font", UiFonts.TITLE)
	h.add_child(tl)
	for n in [t, rl, tl]:
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.pressed.connect(SceneRouter.go_to.bind(GameConst.SCENE_WEEKLY))
	return b


## Büyük kırmızı OYNA: solda son karakterin portresi, altında karakter · harita · tehlike
func _play_button() -> Control:
	var b := UiKit.button("", 60, Vector2(0, 164), Color("c8281f"))
	b.pressed.connect(_on_play)
	var h := HBoxContainer.new()
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 16
	h.offset_right = -16
	h.offset_top = 12
	h.offset_bottom = -18
	h.add_theme_constant_override("separation", 14)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(h)
	var por := _portrait(130, Color(0, 0, 0, 0.35))
	(por.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = Color(0, 0, 0, 0.28)
	h.add_child(por)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(v)
	var t := UiKit.label(tr("MENU_PLAY").to_upper(), 66, Color.WHITE)
	t.add_theme_font_override("font", UiFonts.STENCIL)
	t.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.5))
	t.add_theme_constant_override("outline_size", 10)
	v.add_child(t)
	var c := _last_character()
	var map_id := String(SaveManager.meta.get("last_map", "city"))
	var sub := "%s · %s · %s" % [tr(c.name_key) if c else "", tr("MAP_" + map_id.to_upper()),
			tr("HUD_DANGER").format({"n": int(SaveManager.meta.get("last_danger", 1))})]
	var sl := UiKit.label(sub, 19, Color("ffd9cf"))
	sl.add_theme_constant_override("outline_size", 4)
	sl.clip_text = true
	v.add_child(sl)
	for n in [t, sl]:
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b


## Alt sekme çubuğu (başparmak bölgesi): Market · Kod Defteri · [SAVAŞ] · Başarımlar · Sıralama
func _tab_bar() -> Control:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("16171b")
	sb.border_color = Color.BLACK
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(18)
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	sb.shadow_color = Color(0, 0, 0, 0.6)
	sb.shadow_size = 10
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(h)
	var tabs := [
		["market", tr("MENU_T_SHELTER"), SceneRouter.go_to.bind(GameConst.SCENE_SHELTER)],
		["book", tr("MENU_T_CODEX"), SceneRouter.go_to.bind(GameConst.SCENE_CODEX)],
		["swords", tr("MENU_FIGHT"), _on_play],
		["medal", tr("MENU_T_AWARDS"), SceneRouter.go_to.bind(GameConst.SCENE_ACHIEVEMENTS)],
		["people", tr("MENU_T_HEROES"), _on_play],
	]
	for i in tabs.size():
		var tb: Array = tabs[i]
		var center := i == 2
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 104)
		var empty := StyleBoxEmpty.new()
		for st in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(st, empty)
		var v := VBoxContainer.new()
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_theme_constant_override("separation", 2)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(v)
		if center:   # ortadaki kırmızı yükseltilmiş sekme
			var cp := PanelContainer.new()
			cp.add_theme_stylebox_override("panel", UiKit.btn_style(Color("c8281f")))
			cp.custom_minimum_size = Vector2(86, 72)
			cp.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			cp.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cp.add_child(UiKit.icon(String(tb[0]), 52))
			v.add_child(cp)
		else:
			v.add_child(UiKit.icon(String(tb[0]), 52))
		var l := UiKit.label(String(tb[1]), 15, Color.WHITE if center else Color("b8b8b8"))
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(l)
		var act: Callable = tb[2]
		b.pressed.connect(func() -> void:
			UiSound.click()
			act.call())
		h.add_child(b)
	return p


func _spacer(ratio: float) -> Control:
	var c := Control.new()
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c.size_flags_stretch_ratio = ratio
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


## Sol alt: REKLAMLARI KALDIR (her zaman görünür; satın alma yoksa nedenini söyler)
func _no_ads_button() -> Control:
	var b := UiKit.button("", 20, Vector2(330, 74), Color("2f6a24"))
	# Sol: üstü çizili "AD" simgesi
	var ic := Control.new()
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.position = Vector2(12, 13)
	ic.size = Vector2(48, 48)
	ic.draw.connect(func() -> void:
		var c := Vector2(24, 24)
		ic.draw_circle(c, 23.0, Color("1a1418"))
		ic.draw_circle(c, 20.0, Color("f4efe6"))
		var f := UiFonts.UI if UiFonts.UI else ThemeDB.fallback_font
		var w := f.get_string_size("AD", HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		ic.draw_string(f, Vector2(24 - w * 0.5, 31), "AD", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("1a1418"))
		ic.draw_arc(c, 20.0, 0.0, TAU, 32, Color("e0303a"), 5.0, true)
		ic.draw_line(c + Vector2(-14, -14), c + Vector2(14, 14), Color("e0303a"), 5.0, true))
	b.add_child(ic)
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.position = Vector2(70, 6)
	col.size = Vector2(250, 62)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 0)
	b.add_child(col)
	var t := UiKit.label(tr("NO_ADS_MENU_TITLE"), 24, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(t)
	var sub := UiKit.label("", 17, Color("ffd76a"), HORIZONTAL_ALIGNMENT_LEFT)
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(sub)
	var upd := func() -> void:
		if not is_instance_valid(b):
			return
		b.visible = not Ads.ad_free()
		var price := Ads.ad_free_price()
		sub.text = tr("NO_ADS_MENU_SUB").format({"g": Products.NO_ADS_GEMS}) + (" · " + price if price != "" else "")
	upd.call()
	Ads.ad_free_changed.connect(upd)
	b.tree_exiting.connect(func() -> void: Ads.ad_free_changed.disconnect(upd))
	b.pressed.connect(func() -> void:
		UiSound.click()
		if Ads.iap_available():
			Ads.buy_ad_free()
		else:
			Achievements.toast(tr("NO_ADS_TITLE"), tr("IAP_PLAY_ONLY")))
	return b


## Açılış: logo yukarıdan süzülür, butonlar sırayla belirir
func _intro(logo: Control) -> void:
	logo.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(logo, "modulate:a", 1.0, 0.7)
	var i := 0
	for b in _buttons.get_children():
		var c := b as Control
		c.modulate.a = 0.0
		var bt := create_tween()
		bt.tween_interval(0.25 + i * 0.08)
		bt.tween_property(c, "modulate:a", 1.0, 0.3)
		i += 1


func _on_play() -> void:
	# İlk kez OYNA'ya basan (hiç oynamamış) oyuncu önce kısa eğitime girer (atlanabilir)
	if not Tutorial.is_done() and int(SaveManager.meta["stats"]["runs"]) == 0 and not SaveManager.has_run_save():
		Tutorial.start_run()
		return
	SceneRouter.go_to(GameConst.SCENE_CHARACTER_SELECT)


func _on_continue() -> void:
	if RunState.load_from_disk():
		SceneRouter.go_to(GameConst.SCENE_GAME)


func _open_settings() -> void:
	if _settings_open:
		return
	_settings_open = true
	var p := SettingsPanel.new()
	p.closed.connect(func() -> void: _settings_open = false)
	add_child(p)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and not _settings_open:
		get_tree().quit()


## "v0.1.0 · abc1234" — derleme kimliği CI tarafından build_info.txt'ye yazılır.
func _version_text() -> String:
	var text := "v" + str(ProjectSettings.get_setting("application/config/version", "0.0.0"))
	if FileAccess.file_exists("res://build_info.txt"):
		text += " · " + FileAccess.get_file_as_string("res://build_info.txt").strip_edges()
	return text
