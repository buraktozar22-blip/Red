extends MetaScreen
## SEZON BİLETİ ekranı: 30 kademe, üstte ücretsiz hat, altta premium hat. Kademeye ulaşılan ödüller "AL" ile alınır.
## Premium hattı Play'den "season_pass" satın alınarak o sezon için açılır (Products / Ads.iap_buy).
## Test: --pass-xp=N, --pass-premium, --iap-test (satın alma hemen gerçekleşir)

const NUM_W := 56.0
const CARD_H := 158.0

var _scroll: ScrollContainer
var _strip: VBoxContainer
var _head: VBoxContainer


func _ready() -> void:
	build(tr("PASS_TITLE"), false)
	SeasonPass.apply_test_args()
	_head = VBoxContainer.new()
	_head.add_theme_constant_override("separation", 8)
	content.add_child(_head)
	# Dikey ekran: kademeler alt alta; her satırda ücretsiz + premium ödül yan yana
	var names := HBoxContainer.new()
	names.add_theme_constant_override("separation", 8)
	content.add_child(names)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(NUM_W, 0)
	names.add_child(gap)
	names.add_child(_lane_label(tr("PASS_FREE"), Color("8fe03a")))
	names.add_child(_lane_label(tr("PASS_PREMIUM"), Color("ffd84a")))
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(_scroll)
	_strip = VBoxContainer.new()
	_strip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_strip.add_theme_constant_override("separation", 8)
	_scroll.add_child(_strip)
	info_label.text = tr("PASS_INFO").format({"cap": SeasonPass.RUN_XP_CAP})
	Ads.ad_free_changed.connect(_rebuild)
	tree_exiting.connect(func() -> void: Ads.ad_free_changed.disconnect(_rebuild))
	if GameArgs.has("--pass-test"):   # CI: premium satın al (--iap-test) + bütün ödülleri al
		Ads.iap_buy(Products.PASS)
		print("[Vlys] Sezon Bileti testi: premium %s | kademe %d | alınan ödül %d | kıyafet %d" % [
			SeasonPass.is_premium(), SeasonPass.tier(), SeasonPass.claim_all(), Cosmetics.owned_list().size()])
	_rebuild()
	_scroll_to_current.call_deferred()


func _lane_label(t: String, col: Color) -> Control:
	var l := UiKit.label(t, 22, col)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


func _scroll_to_current() -> void:
	await get_tree().process_frame
	_scroll.scroll_vertical = int(maxf(SeasonPass.tier() - 2, 0) * (CARD_H + 8.0))


func _rebuild() -> void:
	refresh_gems()
	for c in _head.get_children():
		c.queue_free()
	for c in _strip.get_children():
		c.queue_free()
	# üst: sezon + kademe çubuğu; altında hepsini al + premium
	var left := VBoxContainer.new()
	_head.add_child(left)
	left.add_child(UiKit.label(tr("PASS_SEASON").format({"name": Season.display(Season.current()), "days": Season.days_left()}),
			22, Color("ffb070"), HORIZONTAL_ALIGNMENT_LEFT))
	var t := SeasonPass.tier()
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	left.add_child(row)
	row.add_child(UiKit.label(tr("PASS_TIER").format({"t": t, "m": SeasonPass.TIERS}), 26, UiKit.GOLD, HORIZONTAL_ALIGNMENT_LEFT))
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(240, 18)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.show_percentage = false
	bar.max_value = SeasonPass.XP_PER_TIER
	bar.value = SeasonPass.XP_PER_TIER if t >= SeasonPass.TIERS else SeasonPass.xp() % SeasonPass.XP_PER_TIER
	row.add_child(bar)
	if t < SeasonPass.TIERS:
		row.add_child(UiKit.label("%d / %d" % [int(bar.value), SeasonPass.XP_PER_TIER], 18, Color("d8d0e0")))
	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 12)
	_head.add_child(btns)
	var n := SeasonPass.claimable_count()
	var all := UiKit.button(tr("PASS_CLAIM_ALL").format({"n": n}), 22, Vector2(0, 64), Color("2f8f4e"))
	all.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	all.disabled = n == 0
	all.pressed.connect(func() -> void:
		if SeasonPass.claim_all() > 0:
			Sfx.play(&"level_up")
			_rebuild())
	btns.add_child(all)
	if SeasonPass.is_premium():
		btns.add_child(UiKit.label(tr("PASS_ACTIVE"), 24, UiKit.GOLD))
	else:
		var price := Ads.iap_price(Products.PASS)
		var buy := UiKit.button(tr("PASS_BUY").format({"p": price if price != "" else "—"}), 22, Vector2(0, 64), Color("b8781e"))
		buy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		buy.disabled = price == ""
		buy.pressed.connect(func() -> void:
			UiSound.click()
			Ads.iap_buy(Products.PASS))
		btns.add_child(buy)
		if not Ads.iap_available():
			buy.tooltip_text = tr("IAP_PLAY_ONLY")
	# 30 kademe satırı
	for k in range(1, SeasonPass.TIERS + 1):
		var row2 := HBoxContainer.new()
		row2.add_theme_constant_override("separation", 8)
		var num := UiKit.label(str(k), 28, UiKit.GOLD if k <= t else Color("7a7080"))
		num.custom_minimum_size = Vector2(NUM_W, 0)
		num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row2.add_child(num)
		row2.add_child(_reward_card(k, false))
		row2.add_child(_reward_card(k, true))
		_strip.add_child(row2)


func _reward_card(k: int, premium: bool) -> Control:
	var r := SeasonPass.reward(k, premium)
	var claimed := SeasonPass.is_claimed(k, premium)
	var can := SeasonPass.can_claim(k, premium)
	var reached := k <= SeasonPass.tier()
	var locked := premium and not SeasonPass.is_premium()
	var border := Color("8fe03a") if claimed else (UiKit.GOLD if can else (Color("b8781e") if premium else Color("5a4570")))
	var p := card(border)
	p.custom_minimum_size = Vector2(0, CARD_H)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	p.add_child(box)
	box.add_child(_reward_art(r))
	var name_l := UiKit.label(_reward_text(r), 16, Color("e8e0f0"))
	name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(name_l)
	if claimed:
		box.add_child(UiKit.label(tr("PASS_CLAIMED"), 18, Color("8fe03a")))
	elif can:
		var b := UiKit.button(tr("PASS_CLAIM"), 20, Vector2(0, 40), Color("2f8f4e"))
		b.pressed.connect(func() -> void:
			if SeasonPass.claim(k, premium):
				Sfx.play(&"buy")
				_rebuild())
		box.add_child(b)
	else:
		box.add_child(UiKit.label(tr("PASS_LOCKED") if locked else tr("PASS_TIER_N").format({"n": k}), 16, Color("8a8090")))
	if (locked or not reached) and not claimed:
		p.modulate = Color(0.62, 0.6, 0.66)
	return p


func _reward_text(r: Dictionary) -> String:
	match String(r["type"]):
		"gems":
			return tr("PASS_R_GEMS").format({"n": int(r["n"])})
		"boost":
			return tr("BOOST_" + String(r["id"]).to_upper())
		"skin":
			return Cosmetics.display_name(String(r["id"]))
	return ""


func _reward_art(r: Dictionary) -> Control:
	match String(r["type"]):
		"skin":
			var c := CharacterDB.get_character("butcher")
			var v := UiKit.character_icon(c, 0.95)
			(v as AdventurerVisual).apply_character(c, String(r["id"]))
			return UiKit.icon_box(v, Vector2(0, 72), Vector2(0, -4))
		"gems":
			return UiKit.gem_art(Vector2(0, 72), mini(1 + int(r["n"]) / 30, 4))
	var l := UiKit.label("✚" if String(r["id"]) == "revive_kit" else ("▣" if String(r["id"]) == "supply_crate" else "⚔"), 44, Color("7ad8ff"))
	l.custom_minimum_size = Vector2(0, 72)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l
