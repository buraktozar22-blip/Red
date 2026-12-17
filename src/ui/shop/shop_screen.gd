class_name ShopScreen
extends Control
## Dalga arası mağaza: 4 teklif (silah / eşya), satın al, kilitle, yenile.
## Alt kısımda sahip olunan silahlar (WeaponSlots): dokun -> tüm özellikler, sat veya aynısıyla birleştir.
## Arayüz koddan kurulur (UiKit); kurallar ShopLogic'te.

signal closed

const CARD_SIZE := Vector2(330, 300)

var _offers: Array = []

var _title: Label
var _materials: Label
var _reroll: Button
var _ad_reroll: Button
var _go: Button
var _cards: GridContainer
var _slots: WeaponSlots
var _items_label: Label


func _ready() -> void:
	visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	Events.materials_changed.connect(_on_materials_changed)


func _on_materials_changed(_n: int) -> void:
	if visible:
		_refresh_top()


var _scroll: ScrollContainer
var _harden_row: PanelContainer
var _harden_info: Label
var _harden_buy: Button
var _last_scroll_h: float = 0.0


func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.075, 0.08, 0.09, 0.97)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var margin := SafeAreaMargin.new()
	margin.extra_margin = 4
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(margin)
	var pad := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		pad.add_theme_constant_override("margin_" + side, 14)
	margin.add_child(pad)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 6)
	pad.add_child(root)

	# --- Üst çubuk (dikey ekran: başlık + malzeme) ---
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 14)
	root.add_child(top)
	_title = UiKit.label("", 40, UiKit.GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	_title.add_theme_font_override("font", UiFonts.STENCIL)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_title)
	_materials = UiKit.label("", 30, Color("9bf06b"))
	top.add_child(_materials)

	# --- Teklifler (2 sütun; çok teklif varsa kaydırılır) ---
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)
	_scroll = scroll
	scroll.resized.connect(func() -> void:
		if visible and absf(scroll.size.y - _last_scroll_h) > 4.0:
			_refresh_cards())
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL   # kartlar dikeyde ortalanır
	scroll.add_child(center)
	_cards = GridContainer.new()
	_cards.columns = 2
	_cards.add_theme_constant_override("h_separation", 14)
	_cards.add_theme_constant_override("v_separation", 14)
	center.add_child(_cards)

	# --- Sertleşme (yalnızca Sonsuz Mod): her alımda pahalanan kalıcı can + hasar azaltma ---
	_harden_row = PanelContainer.new()
	var hsb := UiKit.card_style(Color("8fa8c8"), 0.0, 3, Color("1a1e25"))
	hsb.set_corner_radius_all(14)
	hsb.content_margin_left = 12
	hsb.content_margin_right = 8
	hsb.content_margin_top = 6
	hsb.content_margin_bottom = 6
	_harden_row.add_theme_stylebox_override("panel", hsb)
	root.add_child(_harden_row)
	var hr := HBoxContainer.new()
	hr.add_theme_constant_override("separation", 12)
	_harden_row.add_child(hr)
	var hic := UiKit.icon("armor", 52)
	hic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hr.add_child(hic)
	_harden_info = UiKit.label("", 17, Color("e8eef8"), HORIZONTAL_ALIGNMENT_LEFT)
	_harden_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_harden_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hr.add_child(_harden_info)
	_harden_buy = UiKit.button("", 24, Vector2(170, 60), Color("3f9a34"))
	_harden_buy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_harden_buy.pressed.connect(_on_harden)
	hr.add_child(_harden_buy)

	# --- Silahlar (seçilen silahın tüm özellikleri + sat / birleştir) ---
	_slots = WeaponSlots.new(true, Vector2(96, 84))
	_slots.changed.connect(_refresh_all)
	_slots.selection_changed.connect(_refresh_cards)   # yer yokken 'X yerine al' notu seçili silaha göre değişir
	root.add_child(_slots)

	_items_label = UiKit.label("", 15, Color("e8e0f0"), HORIZONTAL_ALIGNMENT_LEFT)
	_items_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_items_label.max_lines_visible = 2   # uzun eşya listesi kartların yerini yemesin
	_items_label.custom_minimum_size.y = 44
	_items_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	root.add_child(_items_label)

	# --- Alt çubuk: başparmak bölgesi ---
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 12)
	root.add_child(bottom)
	_reroll = UiKit.button("", 24, Vector2(0, 72))
	_reroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_reroll.pressed.connect(_on_reroll)
	bottom.add_child(_reroll)
	_ad_reroll = UiKit.button("", 20, Vector2(0, 72), Color("2a6f9a"))   # ödüllü reklam: ücretsiz yenile
	_ad_reroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ad_reroll.pressed.connect(_on_ad_reroll)
	bottom.add_child(_ad_reroll)
	_go = UiKit.button("", 30, Vector2(0, 92), Color("2f8f4e"))
	_go.pressed.connect(_on_go)
	root.add_child(_go)


# ---------------- Akış ----------------

func open() -> void:
	if RunState.shop_wave != RunState.wave or RunState.shop_offers.is_empty():
		RunState.shop_offers = ShopLogic.refill(RunState.shop_offers)
		RunState.shop_wave = RunState.wave
	_offers = RunState.shop_offers
	_slots.selected = 0 if GameArgs.has("--select-slot") else -1   # CI: seçili silah özellikleri
	visible = true
	if TutorialMerge.wanted() and get_node_or_null("TutMerge") == null and TutorialMerge.prepare():
		var tm := TutorialMerge.new()   # eğitim: silah birleştirme dersi (hediye kopya + oklar)
		tm.name = "TutMerge"
		tm.slots = _slots
		add_child(tm)
	else:
		TutorialHint.show_once(self, "shop", tr("HINT_SHOP"), true)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.15)
	RunState.save_to_disk()
	_refresh_all()


func _on_go() -> void:
	RunState.shop_offers = _offers
	RunState.save_to_disk()
	visible = false
	closed.emit()


func _on_reroll() -> void:
	var cost := ShopLogic.reroll_cost()
	if not RunState.spend_materials(cost):
		Sfx.play(&"deny")
		return
	Sfx.play(&"buy", -3.0, 0.8)
	RunState.reroll_count += 1
	_offers = ShopLogic.refill(_offers)
	RunState.shop_offers = _offers
	Settings.vibrate(15)
	_refresh_all()


func _on_ad_reroll() -> void:
	_ad_reroll.disabled = true
	if await Ads.rewarded("shop_reroll"):
		RunState.ad_reroll_wave = RunState.wave
		_offers = ShopLogic.refill(_offers)
		RunState.shop_offers = _offers
		Sfx.play(&"buy", -3.0, 0.8)
		RunState.save_to_disk()
	_ad_reroll.disabled = false
	_refresh_all()


## "» KOMBO PARÇASI: Kasaphane 2/3"
func _piece_note(id: String) -> String:
	return "» " + tr("SYN_PIECE").format({"n": tr(Synergy.name_key(id)), "a": Synergy.count(id), "b": Synergy.NEED})


## Kombinasyon tamamlandı: ortada büyük bildirim (2,8 sn)
func _combo_banner() -> void:
	var id := Synergy.active_id()
	var col := Synergy.color(id)
	var p := PanelContainer.new()
	var sb := UiKit.card_style(col, 0.0, 4, Color("17181c"))
	sb.set_corner_radius_all(20)
	sb.shadow_color = Color(col, 0.5)
	sb.shadow_size = 24
	sb.shadow_offset = Vector2.ZERO
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 18
	sb.content_margin_bottom = 18
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.set_anchors_preset(Control.PRESET_CENTER)
	var bw := minf(get_viewport_rect().size.x - 60.0, 640.0)
	p.custom_minimum_size = Vector2(bw, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	var t := UiKit.label(tr("SYN_DONE").format({"n": tr(Synergy.name_key(id)).to_upper()}), 34, col.lightened(0.25))
	t.add_theme_font_override("font", UiFonts.STENCIL)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size.x = bw - 48.0
	v.add_child(t)
	var d := UiKit.label(tr(Synergy.desc_key(id)), 20, Color.WHITE)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.custom_minimum_size.x = bw - 48.0
	v.add_child(d)
	add_child(p)
	p.reset_size()
	p.position = (get_viewport_rect().size - p.size) / 2.0
	p.pivot_offset = p.size / 2.0
	p.scale = Vector2(0.6, 0.6)
	Sfx.play(&"level_up", 0.0, 1.1)
	Settings.vibrate(60)
	var tw := p.create_tween()
	tw.tween_property(p, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(2.6)
	tw.tween_property(p, "modulate:a", 0.0, 0.4)
	tw.tween_callback(p.queue_free)


func _on_harden() -> void:
	if not RunState.spend_materials(EndlessPerks.harden_price()):
		Sfx.play(&"deny")
		return
	RunState.harden += 1
	Sfx.play(&"buy", 0.0, 0.85)
	Settings.vibrate(25)
	var p := Game.get_player()
	if p:
		p.refresh_stats()
	RunState.save_to_disk()
	_refresh_all()


func _on_buy(offer: Dictionary) -> void:
	if not ShopLogic.buy(offer, ShopLogic.replace_index(_slots.selected)):
		Sfx.play(&"deny")
		return
	Sfx.play(&"buy")
	if Synergy.just_completed():
		_combo_banner()
	_offers.erase(offer)
	RunState.shop_offers = _offers
	_slots.selected = -1
	Settings.vibrate(25)
	RunState.save_to_disk()
	_refresh_all()


# ---------------- Görünüm ----------------

func _refresh_all() -> void:
	_refresh_top()
	_refresh_cards()
	_slots.refresh()
	_refresh_items()


func _refresh_top() -> void:
	_title.text = tr("SHOP_TITLE").format({"n": RunState.wave})
	_materials.text = tr("HUD_MATERIALS").format({"n": RunState.materials})
	var cost := ShopLogic.reroll_cost()
	_reroll.text = tr("SHOP_REROLL").format({"c": cost})
	_reroll.disabled = RunState.materials < cost
	_ad_reroll.text = tr("AD_FREE_REROLL")
	_ad_reroll.visible = Ads.rewarded_ready("shop_reroll") and RunState.ad_reroll_wave != RunState.wave
	_go.text = tr("SHOP_GO").format({"n": RunState.wave})
	_harden_row.visible = RunState.endless
	if RunState.endless:
		var price := EndlessPerks.harden_price()
		_harden_info.text = tr("HARDEN_INFO").format({"lv": RunState.harden,
				"hp": int(round(EndlessPerks.HARDEN_HP * 100.0)), "dr": int(round((1.0 - EndlessPerks.HARDEN_DR) * 100.0))})
		_harden_buy.text = "%d" % price
		_harden_buy.disabled = RunState.materials < price


func _refresh_cards() -> void:
	for c in _cards.get_children():
		_cards.remove_child(c)
		c.queue_free()
	for offer in _offers:
		_cards.add_child(_make_card(offer))
	if _offers.is_empty():
		_cards.add_child(UiKit.label(tr("SHOP_EMPTY"), 28, Color(1, 1, 1, 0.6)))
	# Para değişince satın al butonlarını tazelemek için üst çubuk da güncellenir
	_refresh_top()


## "Set: Kundakçı 2/3" satırları
func _synergy_text(sets: Array[String]) -> String:
	var out := ""
	for id in sets:
		out += "\n[%s %d/%d]" % [tr(Synergy.name_key(id)), Synergy.count(id), Synergy.NEED]
	return out


## 2 sütun: ekran genişliğine göre (dikey ekran)
func _card_width() -> float:
	var avail := get_viewport_rect().size.x - 60.0
	return clampf((avail - 14.0) / 2.0, 220.0, 420.0)


## Kartlar boş alanı doldursun: kaydırma alanının yüksekliği satır sayısına bölünür
func _card_height() -> float:
	var rows := maxi(1, ceili(_offers.size() / 2.0))
	var h := _scroll.size.y if _scroll and _scroll.size.y > 10.0 else get_viewport_rect().size.y * 0.55
	_last_scroll_h = h
	return clampf((h - 14.0 * (rows - 1)) / rows - 2.0, CARD_SIZE.y, 560.0)


func _make_card(offer: Dictionary) -> Control:
	var is_weapon: bool = offer["type"] == "weapon"
	var border: Color
	var tag: String         ## sol üst rozet (TIER II / NADİR)
	var name_text: String
	var art: Control
	var rows: Array = []
	var notes: PackedStringArray = []
	var can_buy := RunState.materials >= int(offer["price"])
	var h := _card_height()
	if is_weapon:
		var data := WeaponDB.get_weapon(offer["family"], int(offer["tier"]))
		border = data.get_tier_color()
		tag = "TIER " + GameConst.TIER_NUMERALS[data.tier - 1]
		name_text = tr(data.name_key)
		var tex := WeaponArt.ui(data.family)
		art = WeaponArt.rect(data.family, Vector2(0, 0)) if tex else UiKit.icon_box(UiKit.weapon_icon(data, 1.5), Vector2(0, 76), UiKit.weapon_offset(data))
		rows = UiKit.weapon_rows(data)
		if WeaponDB.is_signature(String(data.family)):
			notes.append("★ " + tr("WEAPON_SIGNATURE").format({"n": int(WeaponDB.SIGNATURE_BONUS)}))
		for id in Synergy.sets_for_weapon(String(offer["family"])):
			notes.append(_piece_note(id))
		if not ShopLogic.can_take_weapon(offer["family"], int(offer["tier"])):
			# Yer yok: seçili (ya da tek) silahın yerine alınabilir; satış parası fiyata sayılır
			var ri := ShopLogic.replace_index(_slots.selected)
			if ri >= 0:
				can_buy = RunState.materials + ShopLogic.sell_price(ri) >= int(offer["price"])
				notes.append(tr("SHOP_REPLACE").format({"w": WeaponSlots.title_of(RunState.weapons[ri]),
						"c": ShopLogic.sell_price(ri)}))
			else:
				can_buy = false
				notes.append(tr("BOSS_CHEST_NO_SLOT"))
	else:
		var item := ItemDB.get_item(offer["id"])
		border = GameConst.RARITY_COLORS[int(item.rarity)]
		tag = tr(GameConst.RARITY_KEYS[int(item.rarity)]).to_upper()
		if "cursed" in item.tags:
			border = Color("9a3aff")
			tag = tr("RARITY_CURSED").to_upper()
		name_text = tr(item.name_key)
		art = UiKit.icon_box(UiKit.item_icon(item, 1.3), Vector2(0, 0))
		for line in ItemDB.describe(item).split("\n"):
			if line.strip_edges() != "":
				rows.append([_item_row_icon(line), line])
		for id in Synergy.sets_for_item(String(item.id)):
			notes.append(_piece_note(id))
		var owned := int(RunState.items.get(String(item.id), 0))
		if owned > 0:
			notes.append(tr("SHOP_OWNED").format({"n": owned}))

	# Sıkışık ekran (çok satırlı Tier IV kartları + dolu silah şeridi): resim alanı ve yazılar küçülür,
	# fiyat butonu silah şeridinin altında kalmasın.
	var tight := h < 600.0
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_PASS   # kart üstünden sürükleyince kaydırma çalışsın
	panel.custom_minimum_size = Vector2(_card_width(), h)
	panel.add_theme_stylebox_override("panel", _card_sb(border))
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_theme_constant_override("separation", 4 if tight else 6)
	panel.add_child(box)
	# --- resim alanı: nadirlik renginde parlayan koyu sahne + rozetler ---
	var head := PanelContainer.new()
	var hsb := StyleBoxFlat.new()
	hsb.bg_color = Color("17191d").lerp(border, 0.2)
	hsb.set_corner_radius_all(12)
	hsb.border_color = Color(border, 0.35)
	hsb.border_width_bottom = 3
	head.add_theme_stylebox_override("panel", hsb)
	head.mouse_filter = Control.MOUSE_FILTER_PASS
	head.custom_minimum_size = Vector2(0, clampf(h * 0.22, 76.0, 110.0) if tight else clampf(h * 0.34, 110.0, 180.0))
	box.add_child(head)
	art.size_flags_vertical = Control.SIZE_EXPAND_FILL
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(art)
	var top := HBoxContainer.new()
	top.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(top)
	top.add_child(UiKit.badge(tag, border.lightened(0.1)))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	var kind := UiKit.label(tr("SHOP_WEAPON" if is_weapon else "SHOP_ITEM").to_upper(), 14, Color("d8d8d8"))
	top.add_child(kind)
	# --- ad + özellikler ---
	var name_label := UiKit.label(name_text, 22 if tight else 26, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	name_label.add_theme_font_override("font", UiFonts.STENCIL)
	name_label.clip_text = true
	box.add_child(name_label)
	var rb := UiKit.rows_box(rows, 16 if tight else 18)
	rb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(rb)
	for n in notes:
		var nl := UiKit.label(n, 13 if tight else 15, UiKit.GOLD if n.begins_with("»") else Color("ffb48a"), HORIZONTAL_ALIGNMENT_LEFT)
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(nl)
	# --- fiyat butonu (malzeme simgeli) ---
	var buy := UiKit.button("", 28, Vector2(0, 56 if tight else 66), Color("3f9a34"))
	var pr := UiKit.icon_label("material", str(int(offer["price"])), 30, Color.WHITE if can_buy else Color(1, 1, 1, 0.45), 34)
	(pr.get_child(1) as Label).add_theme_font_override("font", UiFonts.STENCIL)
	pr.alignment = BoxContainer.ALIGNMENT_CENTER
	pr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pr.offset_bottom = -4
	buy.add_child(pr)
	buy.disabled = not can_buy
	buy.pressed.connect(_on_buy.bind(offer))
	box.add_child(buy)
	return panel


func _card_sb(border: Color) -> StyleBoxFlat:
	var sb := UiKit.card_style(border, 0.0, 3, Color("1e2025"))
	sb.set_corner_radius_all(18)
	sb.shadow_color = Color(border, 0.3)
	sb.shadow_size = 12
	sb.shadow_offset = Vector2.ZERO
	sb.set_content_margin_all(10)
	return sb


## Eşya açıklama satırına uygun simge (metindeki stat adına göre)
func _item_row_icon(line: String) -> String:
	var best := ""
	var best_len := 0
	for stat in GameConst.STAT_NAME_KEYS:   # en uzun eşleşen ad ("Toplama Menzili" > "Menzil")
		var n := tr(GameConst.STAT_NAME_KEYS[stat])
		if n in line and n.length() > best_len:
			best = String(stat)
			best_len = n.length()
	return best if best != "" else "bolt"


func _refresh_items() -> void:
	if RunState.items.is_empty():
		_items_label.text = tr("SHOP_ITEMS").format({"list": "-"})
		return
	var parts: PackedStringArray = []
	for id in RunState.items:
		var it := ItemDB.get_item(str(id))
		if it:
			var n := int(RunState.items[id])
			parts.append(tr(it.name_key) + (" x%d" % n if n > 1 else ""))
	_items_label.text = tr("SHOP_ITEMS").format({"list": ", ".join(parts)})
