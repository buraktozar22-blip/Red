class_name TutorialMerge
extends Control
## Eğitim run'ının ilk mağazasında silah birleştirme + satma dersi (kullanıcı isteği: oyuncular birleştirmeyi unutuyor).
## İlk silahın bir kopyası (birleştirmek için) + başka bir silah (satmak için) hediye edilir;
## ok sırayla yuvayı -> BİRLEŞTİR'i, sonra satılacak silahı -> SAT'ı gösterir.
## Bir kez gösterilir: meta["tut_merge_done"]. Test: --tut-merge (mağaza hemen açılır).

enum Step { SELECT, MERGE, SELL_SELECT, SELL, DONE }

var slots: WeaponSlots
var _step: int = Step.SELECT
var _t: float = 0.0
var _panel: PanelContainer
var _label: Label
var _family: String = ""
var _tier: int = 1
var _junk: String = ""   ## satma dersi için hediye silah ailesi ("" = satma adımı yok)


static func wanted() -> bool:
	if bool(SaveManager.meta.get("tut_merge_done", false)) and not GameArgs.has("--tut-merge"):
		return false
	return RunState.tutorial or GameArgs.has("--tut-merge")


## Hediye kopyayı ekler; olmazsa (yer yok / silah yok) false
static func prepare() -> bool:
	if RunState.weapons.is_empty() or not RunState.has_weapon_slot():
		return false
	var w: Dictionary = RunState.weapons[0]
	if int(w["tier"]) >= GameConst.MAX_TIER or Evolution.data_for(w) == null or Evolution.data_for(w).evolved:
		return false
	RunState.add_weapon(String(w["family"]), int(w["tier"]))
	if RunState.has_weapon_slot():   # satma dersi: farklı bir silah
		for f: String in WeaponDB.families_for(RunState.get_character()):
			if f != String(w["family"]):
				RunState.add_weapon(f, 1)
				break
	return true


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 50
	_family = String(RunState.weapons[0]["family"])
	_tier = int(RunState.weapons[0]["tier"])
	if RunState.weapons.size() >= 3 and String(RunState.weapons[-1]["family"]) != _family:
		_junk = String(RunState.weapons[-1]["family"])
	_panel = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.06, 0.09, 0.94)
	sb.border_color = Color("ffcf4a")
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(16)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	_panel.add_theme_stylebox_override("panel", sb)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)
	_label = UiKit.label("", 25, Color.WHITE)
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.custom_minimum_size = Vector2(600, 0)
	_panel.add_child(_label)
	slots.selection_changed.connect(_on_sel)
	slots.changed.connect(_on_changed)
	SaveManager.meta["tut_merge_done"] = true
	SaveManager.save_meta()
	_enter(Step.SELECT)


func _name() -> String:
	return WeaponSlots.title_of(RunState.weapons[0]) if not RunState.weapons.is_empty() else ""


func _enter(s: int) -> void:
	_step = s
	print("[Vlys] Birleştirme dersi: %s" % Step.keys()[s])
	match s:
		Step.SELECT:
			_label.text = tr("TUT_MERGE_GIFT").format({"w": _name()})
		Step.MERGE:
			_label.text = tr("TUT_MERGE_PRESS")
		Step.SELL_SELECT:
			_label.text = tr("TUT_MERGE_DONE").format({"w": _name()}) + "\n" + tr("TUT_SELL_PICK").format({"w": _junk_name()})
		Step.SELL:
			_label.text = tr("TUT_SELL_PRESS")
		Step.DONE:
			_label.text = tr("TUT_SELL_DONE") if _junk != "" else tr("TUT_MERGE_DONE").format({"w": _name()})
			var tw := create_tween()
			tw.tween_interval(3.5)
			tw.tween_property(self, "modulate:a", 0.0, 0.4)
			tw.tween_callback(queue_free)
	Sfx.play(&"pickup", 4.0, 1.5, 0.0)
	_panel.pivot_offset = _panel.size * 0.5
	_panel.scale = Vector2(1.1, 1.1)
	create_tween().tween_property(_panel, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK)


func _junk_index() -> int:
	for i in RunState.weapons.size():
		if String(RunState.weapons[i]["family"]) == _junk:
			return i
	return -1


func _junk_name() -> String:
	var i := _junk_index()
	return WeaponSlots.title_of(RunState.weapons[i]) if i >= 0 else ""


func _on_sel() -> void:
	if _step == Step.DONE:
		return
	if _step == Step.SELL_SELECT or _step == Step.SELL:
		_enter(Step.SELL if slots.selected >= 0 and slots.selected == _junk_index() else Step.SELL_SELECT)
		return
	var ok := slots.selected >= 0 and RunState.find_merge_partner(slots.selected) != -1
	_enter(Step.MERGE if ok else Step.SELECT)


func _on_changed() -> void:
	if _step == Step.DONE:
		return
	if _step == Step.SELL_SELECT or _step == Step.SELL:
		if _junk_index() == -1:   # satıldı
			_enter(Step.DONE)
		return
	for w: Dictionary in RunState.weapons:   # birleşti mi: hediye çiftinden biri bir üst tier'e çıktı
		if String(w["family"]) == _family and int(w["tier"]) > _tier:
			_enter(Step.SELL_SELECT if _junk_index() != -1 else Step.DONE)
			return
	if RunState.weapons.size() < 2:   # kopya satıldı: ders biter
		queue_free()
		return
	_enter(Step.SELECT)


func _process(delta: float) -> void:
	_t += delta
	if not is_visible_in_tree():
		return
	var target := _target()
	var vp := get_viewport_rect().size
	var y := 150.0
	if target:
		var r := target.get_global_rect()
		y = r.position.y - _panel.size.y - 110.0   # okun ve hedefin üstünde
		if y < 20.0:
			y = r.end.y + 40.0
	_panel.position = Vector2((vp.x - _panel.size.x) * 0.5, y)
	queue_redraw()


func _target() -> Control:
	match _step:
		Step.SELECT:
			return slots.slot_control(0)
		Step.MERGE:
			return slots.merge_button()
		Step.SELL_SELECT:
			return slots.slot_control(_junk_index())
		Step.SELL:
			return slots.sell_button()
	return null


func _draw() -> void:
	var target := _target()
	if target == null or not target.is_visible_in_tree():
		return
	var r := target.get_global_rect()
	var tip := r.get_center() + Vector2(0, -r.size.y * 0.5 - 8 - 12 * absf(sin(_t * 5.0)))
	var pts := PackedVector2Array([tip, tip + Vector2(-26, -30), tip + Vector2(-10, -30), tip + Vector2(-10, -70),
		tip + Vector2(10, -70), tip + Vector2(10, -30), tip + Vector2(26, -30)])
	var outline := pts.duplicate()
	outline.append(pts[0])
	draw_colored_polygon(pts, Color("ffcf4a"))
	draw_polyline(outline, Color(0.1, 0.08, 0.12), 4.0, true)
	var pulse := 4.0 + 3.0 * sin(_t * 6.0)
	draw_rect(r.grow(pulse), Color(1, 0.85, 0.3, 0.85), false, 4.0)
