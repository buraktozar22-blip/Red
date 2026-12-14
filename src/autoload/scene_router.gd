extends CanvasLayer
## Sahne geçişleri (kararma efektiyle). Tüm sahne değişimleri buradan yapılır:
##   SceneRouter.go_to(GameConst.SCENE_GAME)

const FADE_TIME := 0.2

var _fade: ColorRect
var _busy: bool = false


func _ready() -> void:
	layer = 128
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fade = ColorRect.new()
	_fade.color = Color("1b1426")
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.modulate.a = 0.0
	add_child(_fade)
	_build_rotate_hint()
	get_window().size_changed.connect(_update_rotate_hint)
	_update_rotate_hint()


## Oyun DİKEY ekran içindir (Android'de yön kilitli). Pencere yataysa (masaüstü tarayıcı,
## yan tutulmuş telefon) oyun ortada 9:16 dikey şerit olarak gösterilir (KEEP), dikeyde
## ekranın tamamı kullanılır (EXPAND).
func _build_rotate_hint() -> void:
	pass


func _update_rotate_hint() -> void:
	var win := get_window()
	var ws := Vector2(win.size)
	var want := Window.CONTENT_SCALE_ASPECT_KEEP if ws.x > ws.y * 0.75 else Window.CONTENT_SCALE_ASPECT_EXPAND
	if win.content_scale_aspect != want:
		win.content_scale_aspect = want


func go_to(scene_path: String) -> void:
	if _busy:
		return
	_busy = true
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP   # geçiş sırasında dokunmaları yut
	var tw := create_tween()
	tw.tween_property(_fade, "modulate:a", 1.0, FADE_TIME)
	await tw.finished

	get_tree().paused = false
	Pools.clear_all()
	var err := get_tree().change_scene_to_file(scene_path)
	if err != OK:
		push_error("Sahne yüklenemedi: %s (%s)" % [scene_path, error_string(err)])
	await get_tree().process_frame
	await get_tree().process_frame

	tw = create_tween()
	tw.tween_property(_fade, "modulate:a", 0.0, FADE_TIME)
	await tw.finished
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false
