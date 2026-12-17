extends MetaScreen
## Sıralama ekranı (Megabonk tarzı): Yerel / Dünya sekmesi, karakter filtresi, oyuncu adı.
## Satırlar: sıra, ad, karakter, tehlike, dalga, öldürme, boss, skor. Son run vurgulanır.

## Dikey ekran: 6 sütun (öldürme / boss sütunları dar ekranda okunmadığı için gösterilmez)
const COLS := [[0.10, "RANK_COL_POS"], [0.27, "RANK_COL_NAME"], [0.20, "RANK_COL_CHAR"], [0.10, "RANK_COL_DANGER"],
	[0.11, "RANK_COL_WAVE"], [0.22, "RANK_COL_SCORE"]]

## Sekmeler ("Benim" sekmesi kaldırıldı — kullanıcı isteği): world (tüm zamanlar), season (bu ay, Season), country (ülke), weekly
var _mode: String = "world"
var _char: String = ""
var _weekly_btn: Button
var _rows: VBoxContainer
var _tabs: Dictionary = {}   ## mod -> Button
var _status: Label
var _best: Label
var _info: Label
var _country_pick: OptionButton
var _name_edit: LineEdit
var _req: int = 0   ## eski isteklerin geç gelen yanıtlarını yok saymak için


func _ready() -> void:
	build(tr("RANK_TITLE"), false)
	# üst satır: ad + karakter filtresi
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	content.add_child(top)
	top.add_child(UiKit.label(tr("RANK_NAME"), 22, Color("d8d0e0")))
	_name_edit = LineEdit.new()
	_name_edit.text = Leaderboard.player_name()
	_name_edit.max_length = 18
	_name_edit.custom_minimum_size = Vector2(240, 56)
	_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_edit.add_theme_font_size_override("font_size", 24)
	_name_edit.text_submitted.connect(func(_t: String) -> void: _save_name())
	top.add_child(_name_edit)
	WebTextInput.attach(_name_edit, tr("RANK_NAME"))
	var save := UiKit.button(tr("RANK_SAVE_NAME"), 22, Vector2(140, 56), Color("2f6f8f"))
	save.pressed.connect(_save_name)
	top.add_child(save)
	var top2 := HBoxContainer.new()   # dikey ekran: ülke + karakter süzgeci ikinci satırda
	top2.add_theme_constant_override("separation", 12)
	content.add_child(top2)
	top = top2
	_country_pick = OptionButton.new()
	_country_pick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_country_pick.clip_text = true
	_country_pick.custom_minimum_size = Vector2(220, 56)
	_country_pick.add_theme_font_size_override("font_size", 20)
	_fill_countries()
	_country_pick.item_selected.connect(func(i: int) -> void:
		OnlineBoard.set_country(String(_country_pick.get_item_metadata(i)))
		_refresh())
	top.add_child(_country_pick)
	var filter := OptionButton.new()
	filter.custom_minimum_size = Vector2(200, 56)
	filter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	filter.add_theme_font_size_override("font_size", 22)
	filter.add_item(tr("RANK_ALL_CHARS"))
	filter.set_item_metadata(0, "")
	for id: String in CharacterDB.IDS:
		filter.add_item(tr(CharacterDB.get_character(id).name_key))
		filter.set_item_metadata(filter.item_count - 1, id)
	filter.item_selected.connect(func(i: int) -> void:
		_char = String(filter.get_item_metadata(i))
		_refresh())
	top.add_child(filter)

	# ikinci satır: sekmeler
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	content.add_child(tabs)
	for t: Array in [["world", "RANK_TAB_WORLD"], ["season", "RANK_TAB_SEASON"],
			["country", "RANK_TAB_COUNTRY"], ["weekly", "RANK_TAB_WEEKLY"]]:
		var b := UiKit.button(tr(t[1]), 18, Vector2(80, 56))
		b.clip_text = true
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(_set_mode.bind(String(t[0])))
		tabs.add_child(b)
		_tabs[t[0]] = b

	_info = UiKit.label("", 19, Color("ffb070"), HORIZONTAL_ALIGNMENT_LEFT)
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(_info)
	_best = UiKit.label("", 22, UiKit.GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	_best.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(_best)
	_weekly_btn = UiKit.button(tr("WEEKLY_TITLE").to_upper() + "  ▶", 24, Vector2(0, 64), Color("2f8f4e"))
	_weekly_btn.pressed.connect(func() -> void: SceneRouter.go_to("res://src/ui/meta/weekly_screen.tscn"))
	content.add_child(_weekly_btn)
	content.add_child(_row_box(_header(), Color(0.55, 0.16, 0.12, 0.55)))
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(sc)
	_rows = VBoxContainer.new()
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows.add_theme_constant_override("separation", 4)
	sc.add_child(_rows)
	_status = UiKit.label("", 22, Color("a8a0b0"))
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(_status)
	info_label.text = tr("RANK_INFO")
	var start := GameArgs.value("--rank-tab")   # CI ekran görüntüsü: --rank-tab=season
	if start in _tabs:
		_mode = start
	_refresh.call_deferred()   # HTTP düğümü kök ağaca eklenebilsin (kurulum sırasında meşgul)


func _fill_countries() -> void:
	_country_pick.clear()
	var cur := String(SaveManager.meta.get("country", ""))
	SaveManager.meta["country"] = ""
	var auto := OnlineBoard.country_code()
	SaveManager.meta["country"] = cur
	_country_pick.add_item(tr("RANK_COUNTRY_AUTO").format({"c": OnlineBoard.country_name(auto) if auto != "" else "?"}))
	_country_pick.set_item_metadata(0, "")
	var codes: Array = OnlineBoard.COUNTRIES.keys()
	codes.sort_custom(func(a: String, b: String) -> bool: return OnlineBoard.country_name(a) < OnlineBoard.country_name(b))
	for c: String in codes:
		_country_pick.add_item("%s (%s)" % [OnlineBoard.country_name(c), c])
		_country_pick.set_item_metadata(_country_pick.item_count - 1, c)
		if c == cur:
			_country_pick.select(_country_pick.item_count - 1)


func _save_name() -> void:
	var n := NickDialog.clean(_name_edit.text)
	if n.length() < NickDialog.MIN_LEN:
		_name_edit.text = Leaderboard.player_name()
		Sfx.play(&"deny")
		return
	Leaderboard.set_player_name(n)
	SaveManager.meta["name_set"] = true
	_name_edit.text = Leaderboard.player_name()
	_name_edit.release_focus()
	Sfx.play(&"buy")


func _set_mode(m: String) -> void:
	_mode = m
	_refresh()


## Sekmenin dünya süzgeci ("" = tüm zamanlar)
func _extra() -> String:
	match _mode:
		"season":
			return Season.filter(Season.current())
		"country":
			return "country=eq." + OnlineBoard.country_code()
	return ""


func _refresh() -> void:
	_req += 1
	var req := _req
	for k: String in _tabs:
		var col := Color("b8781e") if k == _mode else Color("4a3a5c")
		var tb := _tabs[k] as Button
		for st: String in ["normal", "hover", "pressed"]:
			tb.add_theme_stylebox_override(st, UiKit.card_style(col.lightened(0.3 if st == "normal" else 0.45), 0.0, 4, col))
		tb.add_theme_color_override("font_color", Color.WHITE if k == _mode else Color("c8bcd8"))
	_country_pick.visible = _mode == "country"
	for c in _rows.get_children():
		c.queue_free()
	var mine := Leaderboard.filtered(_char)
	var my_best := int(mine[0]["score"]) if not mine.is_empty() else -1
	_info.text = _info_text()
	_info.visible = _info.text != ""
	if _mode == "season":
		my_best = Season.local_best(Season.current()) if _char == "" else -1
		if _char != "":
			var b := Season.bounds(Season.current())
			for e: Dictionary in mine:
				if int(e.get("time", 0)) >= b.x and int(e.get("time", 0)) < b.y and String(e.get("week", "")) == "":
					my_best = maxi(my_best, int(e["score"]))
	_weekly_btn.visible = _mode == "weekly"
	if _mode == "weekly":
		var wb: Dictionary = Weekly.bests().get(Weekly.week_id(), {})
		if wb.is_empty():
			_best.text = tr("WEEKLY_NO_BEST")
		else:
			var wc := String(wb.get("char", ""))
			_best.text = tr("WEEKLY_BEST").format({"score": UiKit.thousands(int(wb["score"])), "wave": int(wb["wave"]),
					"char": tr(CharacterDB.get_character(wc).name_key) if wc in CharacterDB.IDS else wc})
	elif mine.is_empty():
		_best.text = tr("RANK_NO_RUNS")
	else:
		var top: Dictionary = mine[0]
		_best.text = tr("RANK_YOUR_BEST").format({"score": UiKit.thousands(int(top["score"])), "wave": int(top["wave"])})
	if _mode == "local":
		_fill(mine, true)
		_status.text = "" if not mine.is_empty() else tr("RANK_EMPTY")
		return
	if not OnlineBoard.enabled():
		_status.text = tr("RANK_WORLD_OFF")
		return
	if _mode == "country" and OnlineBoard.country_code() == "":
		_status.text = tr("RANK_COUNTRY_PICK")
		return
	_status.text = tr("RANK_LOADING")
	var extra := _extra()
	OnlineBoard.fetch(_char, func(ok: bool, rows: Array) -> void:
		if not is_inside_tree() or req != _req:
			return
		if not ok and _mode == "country" and OnlineBoard.last_code == 400:
			_status.text = tr("RANK_COUNTRY_OFF")
			return
		var empty_key := "WEEKLY_WORLD_EMPTY" if _mode == "weekly" else "RANK_EMPTY"
		_status.text = "" if ok and not rows.is_empty() else (tr(empty_key) if ok else tr("RANK_WORLD_ERROR"))
		_fill(rows, false), Weekly.week_id() if _mode == "weekly" else "", extra)
	# "Dünyada / bu sezon / ülkende #N" — kendi en iyi skorunun sırası
	if _mode != "weekly" and my_best >= 0:
		var hero := ("&hero=eq." + _char) if _char != "" else ""
		OnlineBoard.rank_of(my_best, extra + hero, func(rank: int, total: int) -> void:
			if not is_inside_tree() or req != _req or rank <= 0:
				return
			var key: String = {"world": "RANK_MY_WORLD", "season": "RANK_MY_SEASON", "country": "RANK_MY_COUNTRY"}.get(_mode, "RANK_MY_WORLD")
			_best.text += "   ·   " + tr(key).format({"rank": UiKit.thousands(rank), "total": UiKit.thousands(total),
					"pct": maxi(ceili(100.0 * rank / total), 1), "country": OnlineBoard.country_name(OnlineBoard.country_code())}))


func _info_text() -> String:
	match _mode:
		"season":
			var t := tr("RANK_SEASON_INFO").format({"name": Season.display(Season.current()), "days": Season.days_left(),
					"g1": Season.REWARDS["first"], "g10": Season.REWARDS["top10"], "g25": Season.REWARDS["top25"]})
			var bs := Season.badges()
			if not bs.is_empty():
				var parts := PackedStringArray()
				for b: Dictionary in bs.slice(-3):
					parts.append("%s #%d" % [Season.display(String(b["season"])), int(b["rank"])])
				t += "\n" + tr("RANK_BADGES").format({"list": ", ".join(parts)})
			return t
		"weekly":
			return tr("WEEKLY_HEAD").format({"range": Weekly.date_range(), "left": _left_text()}) + "\n" + tr("WEEKLY_INFO")
		"country":
			if OnlineBoard.country_code() == "":
				return ""
			return tr("RANK_COUNTRY_INFO").format({"country": OnlineBoard.country_name(OnlineBoard.country_code())})
	return ""


func _left_text() -> String:
	var sec := Weekly.seconds_left()
	var d := sec / 86400
	var h := (sec % 86400) / 3600
	return tr("WEEKLY_LEFT_DH").format({"d": d, "h": h}) if d > 0 else tr("WEEKLY_LEFT_H").format({"h": h})


func _fill(arr: Array, local: bool) -> void:
	var last := int(SaveManager.meta.get("last_rank_time", -1))
	var me := Leaderboard.player_name()
	var i := 0
	for e: Dictionary in arr:
		i += 1
		if i > 100:
			break
		var cid := String(e.get("char", ""))
		var c: CharacterData = CharacterDB.get_character(cid) if cid in CharacterDB.IDS else null
		var dz := RunState.get_config().get_danger(int(e.get("danger", 1)))
		var cells := [
			"#%d" % i, String(e.get("name", "?")), tr(c.name_key) if c else String(e.get("char", "?")),
			str(int(e.get("danger", 1))), str(int(e.get("wave", 0))), UiKit.thousands(int(e.get("score", 0))),
		]
		var highlight := (local and int(e.get("time", -2)) == last) or (not local and String(e.get("name", "")) == me)
		var col := Color("ffd84a") if i == 1 else (Color("d8dde6") if i == 2 else (Color("e0a070") if i == 3 else Color("e8e0f0")))
		var row := _cells(cells, col, dz.color)
		var bg := Color(0.45, 0.12, 0.10, 0.55) if highlight else Color(1, 1, 1, 0.05 if i % 2 == 0 else 0.0)
		_rows.add_child(_row_box(row, bg))


func _header() -> HBoxContainer:
	var names := []
	for col in COLS:
		names.append(tr(col[1]))
	return _cells(names, Color("c0b0a0"), Color("c0b0a0"))


func _cells(texts: Array, col: Color, danger_col: Color) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	for k in texts.size():
		var l := UiKit.label(str(texts[k]), 20, danger_col if k == 3 else col, HORIZONTAL_ALIGNMENT_LEFT if k == 1 or k == 2 else HORIZONTAL_ALIGNMENT_CENTER)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.size_flags_stretch_ratio = float(COLS[k][0]) * 100.0
		l.clip_text = true
		hb.add_child(l)
	return hb


func _row_box(row: Control, bg: Color) -> PanelContainer:
	var p := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.set_corner_radius_all(4)
	st.content_margin_left = 10
	st.content_margin_right = 10
	st.content_margin_top = 4
	st.content_margin_bottom = 4
	p.add_theme_stylebox_override("panel", st)
	p.add_child(row)
	return p
