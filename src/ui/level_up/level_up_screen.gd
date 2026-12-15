class_name LevelUpScreen
extends Control
## Dalga sonunda her seviye atlama için 4 stat yükseltmesinden biri seçilir.
## Kartların çerçeve rengi nadirliği gösterir (sıradan/nadir/epik/efsanevi).
## Malzemeyle yenileme (reroll) yapılabilir; ücret her kullanımda artar.

signal finished

const TABLE_PATH := "res://data/upgrades/upgrade_table.tres"
const OPTION_COUNT := 4

var _table: UpgradeTable
var _options: Array[Dictionary] = []
var _wave_reward: bool = false   ## şu anki seçim dalga ödülü mü (seviye atlama değil)

@onready var title_label: Label = %TitleLabel
@onready var subtitle_label: Label = %SubtitleLabel
@onready var cards_box: GridContainer = %Cards   ## dikey ekran: 2x2
@onready var reroll_button: Button = %RerollButton
@onready var materials_label: Label = %MaterialsLabel


func _ready() -> void:
	visible = false
	_table = load(TABLE_PATH) as UpgradeTable
	reroll_button.pressed.connect(_on_reroll)
	# taslak: büyük şablon yazılı başlık + altın yenile butonu
	title_label.add_theme_font_override("font", UiFonts.STENCIL)
	title_label.add_theme_font_size_override("font_size", 60)
	title_label.add_theme_color_override("font_outline_color", Color("5a3206"))
	title_label.add_theme_constant_override("outline_size", 14)
	reroll_button.add_theme_font_override("font", UiFonts.STENCIL)
	reroll_button.custom_minimum_size = Vector2(340, 88)


## Bekleyen tüm seviye atlamaları bitince `finished` yayılır.
func open() -> void:
	visible = true
	TutorialHint.show_once(self, "levelup", tr("HINT_LEVELUP"))
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.15)
	_next()


func _next() -> void:
	if RunState.pending_level_ups <= 0 and RunState.pending_wave_rewards <= 0:
		visible = false
		finished.emit()
		return
	_wave_reward = RunState.pending_level_ups <= 0
	if _wave_reward:
		title_label.text = tr("WAVE_REWARD_TITLE").format({"n": RunState.wave - 1})
		subtitle_label.text = tr("WAVE_REWARD_SUBTITLE")
		_roll()
		return
	var reached := RunState.level - RunState.pending_level_ups + 1
	title_label.text = tr("LEVELUP_TITLE").format({"n": reached})
	subtitle_label.text = tr("LEVELUP_SUBTITLE") + (
		"  (" + tr("LEVELUP_REMAINING").format({"n": RunState.pending_level_ups}) + ")" if RunState.pending_level_ups > 1 else "")
	_roll()


func _roll() -> void:
	var luck := 0.0
	var player := Game.get_player()
	if player:
		luck = player.stats.luck
	# Dalga ödülü biraz daha nadir seçenekler sunar
	var wave_for_rarity := RunState.wave + (3 if _wave_reward else 0)
	_options = _table.roll_options(OPTION_COUNT, wave_for_rarity, luck, RunState.rng)
	_build_cards()
	_refresh_reroll()


func _build_cards() -> void:
	cards_box.columns = 1   # taslak: tam genişlikte, alt alta kartlar (tek elle kolay)
	for c in cards_box.get_children():
		c.queue_free()
	var player := Game.get_player()
	var w := clampf(get_viewport_rect().size.x - 60.0, 420.0, 680.0)
	for i in _options.size():
		var opt := _options[i]
		var rarity: int = opt["rarity"]
		var stat: StringName = opt["stat"]
		var amount: float = opt["amount"]
		var color: Color = GameConst.RARITY_COLORS[rarity]
		var b := Button.new()
		b.custom_minimum_size = Vector2(w, 168)
		b.focus_mode = Control.FOCUS_NONE
		var bg := Color("1d1f24")
		b.add_theme_stylebox_override("normal", _card_style(color, bg))
		b.add_theme_stylebox_override("hover", _card_style(color, bg.lightened(0.06)))
		b.add_theme_stylebox_override("pressed", _card_style(color, bg.lightened(0.14)))
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		UiKit.add_shine(b, 0.05)
		var row := HBoxContainer.new()
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		row.offset_left = 22
		row.offset_right = -24
		row.add_theme_constant_override("separation", 20)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(row)
		# ikon kutusu (nadirlik çerçeveli)
		var ib := PanelContainer.new()
		var isb := UiKit.card_style(color, 0.0, 3, Color("121316"))
		isb.shadow_color = Color(color, 0.35)
		isb.shadow_size = 10
		isb.shadow_offset = Vector2.ZERO
		isb.set_corner_radius_all(22)
		ib.add_theme_stylebox_override("panel", isb)
		ib.custom_minimum_size = Vector2(120, 120)
		ib.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ib.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ib.add_child(UiKit.icon(String(stat), 84))
		row.add_child(ib)
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.add_theme_constant_override("separation", 2)
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(col)
		var rl := UiKit.label(tr(GameConst.RARITY_KEYS[rarity]).to_upper(), 17, color, HORIZONTAL_ALIGNMENT_LEFT)
		rl.add_theme_font_override("font", UiFonts.STENCIL)
		col.add_child(rl)
		var nl := UiKit.label(tr(GameConst.STAT_NAME_KEYS[stat]), 34, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
		nl.add_theme_font_override("font", UiFonts.STENCIL)
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		col.add_child(nl)
		if player:
			var cur := float(player.stats.get(stat))
			col.add_child(UiKit.label(tr("LEVELUP_NOW").format({"a": _num(stat, cur), "b": _num(stat, cur + amount)}),
					19, Color("a9a39a"), HORIZONTAL_ALIGNMENT_LEFT))
		var vl := UiKit.label(format_stat(stat, amount), 62, Color("8fe04a") if rarity == 0 else color.lightened(0.15), HORIZONTAL_ALIGNMENT_RIGHT)
		vl.add_theme_font_override("font", UiFonts.TITLE)
		vl.add_theme_constant_override("outline_size", 10)
		vl.add_theme_color_override("font_outline_color", Color.BLACK)
		row.add_child(vl)
		for n in [rl, nl, vl]:
			n.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.pressed.connect(_choose.bind(i))
		cards_box.add_child(b)
		# Kartlar sırayla soldan kayarak gelir
		b.modulate.a = 0.0
		var tw := b.create_tween()
		tw.tween_interval(0.06 * i)
		tw.tween_property(b, "modulate:a", 1.0, 0.14)


func _card_style(color: Color, bg: Color) -> StyleBoxFlat:
	var sb := UiKit.card_style(color, 0.0, 3, bg)
	sb.set_corner_radius_all(18)
	sb.shadow_color = Color(color, 0.33)
	sb.shadow_size = 14
	sb.shadow_offset = Vector2.ZERO
	return sb


static func _num(stat: StringName, v: float) -> String:
	var t := str(int(roundf(v))) if is_equal_approx(v, roundf(v)) else "%.1f" % v
	return t + "%" if stat in GameConst.PERCENT_STATS or stat == &"pickup_range" else t


func _choose(index: int) -> void:
	var opt := _options[index]
	RunState.apply_upgrade(opt["stat"], opt["amount"])
	if _wave_reward:
		RunState.pending_wave_rewards -= 1
	else:
		RunState.pending_level_ups -= 1
	Settings.vibrate(20)
	_next()


func _on_reroll() -> void:
	var cost := _table.reroll_cost(RunState.wave, RunState.levelup_reroll_count)
	if RunState.spend_materials(cost):
		RunState.levelup_reroll_count += 1
		_roll()


func _refresh_reroll() -> void:
	var cost := _table.reroll_cost(RunState.wave, RunState.levelup_reroll_count)
	reroll_button.text = tr("LEVELUP_REROLL").format({"c": cost})
	reroll_button.disabled = RunState.materials < cost
	materials_label.text = tr("HUD_MATERIALS").format({"n": RunState.materials})


## "+5%", "+3", "-10%" gibi
static func format_stat(stat: StringName, amount: float) -> String:
	var sign_str := "+" if amount >= 0.0 else "-"
	var v := absf(amount)
	var num := str(int(v)) if is_equal_approx(v, roundf(v)) else "%.1f" % v
	if stat in GameConst.PERCENT_STATS or stat == &"pickup_range":
		return "%s%s%%" % [sign_str, num]
	return sign_str + num
