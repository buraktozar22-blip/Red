extends Node
## Dokunmatik ekranda kaydırma: parmak bir butonun / kartın / seçeneğin ÜSTÜNDEN başlasa da
## dikey sürükleme en yakın ScrollContainer'ı kaydırır (Godot'ta bu olay butonda kalıyordu;
## yalnızca boş alandan kaydırılabiliyordu). Mağaza, ayarlar, sıralama, başarımlar... hepsinde ortak.
## Sürükleme başlayınca butona sahte "dışarıda bırakma" gönderilir: buton basılmış sayılmaz.

const START_DIST := 14.0      ## bu kadar dikey hareketten sonra kaydırma devralınır
const FRICTION := 5.0         ## bırakınca kayma yavaşlaması (1/sn)

var _down := false
var _start := Vector2.ZERO
var _scroll: ScrollContainer
var _active := false
var _vel := 0.0
var _glide: ScrollContainer
var _glide_pos := 0.0
var _faking := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(event: InputEvent) -> void:
	if _faking:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_down = true
			_active = false
			_scroll = null
			_start = event.position
			_glide = null
		else:
			_down = false
			if _active:
				get_viewport().set_input_as_handled()   # butona "bırakma" gitmesin
				_active = false
				if is_instance_valid(_scroll) and absf(_vel) > 60.0:
					_glide = _scroll
					_glide_pos = float(_scroll.scroll_vertical)
	elif event is InputEventMouseMotion and _down:
		if _active:
			get_viewport().set_input_as_handled()
			if not is_instance_valid(_scroll):
				_active = false
				return
			_scroll.scroll_vertical = int(round(_scroll.scroll_vertical - event.relative.y))
			var dt := maxf(get_process_delta_time(), 0.001)
			_vel = lerpf(_vel, -event.relative.y / dt, 0.35)
			return
		var d: Vector2 = event.position - _start
		if absf(d.y) < START_DIST or absf(d.y) < absf(d.x) * 1.2:
			return
		var sc := _find_scroll(get_viewport().gui_get_hovered_control())
		if sc == null:
			_down = false   # kaydırılacak bir şey yok (veya ScrollContainer zaten kendisi kaydırıyor)
			return
		_scroll = sc
		_active = true
		_vel = 0.0
		_cancel_press()
		get_viewport().set_input_as_handled()


## Basılan kontrolden yukarı çıkarak kaydırılabilir ScrollContainer'ı bul. Yol üstünde olayı
## yutan (STOP) bir kontrol yoksa ScrollContainer sürüklemeyi zaten kendisi yapar -> null.
func _find_scroll(c: Control) -> ScrollContainer:
	var blocked := false
	while c != null:
		if c is ScrollContainer:
			var sc := c as ScrollContainer
			if blocked and sc.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED \
					and sc.get_v_scroll_bar().max_value > sc.size.y + 2.0:
				return sc
			return null
		if c is Range or c is LineEdit or c is TextEdit:   # kaydırıcı/yazı alanı kendi sürüklemesini kullanır
			return null
		if c.mouse_filter == Control.MOUSE_FILTER_STOP:
			blocked = true
		c = c.get_parent() as Control
	return null


## Basılı butonu, imleç dışarıdaymış gibi bırak: "pressed" sinyali çıkmaz, görünüm normale döner.
func _cancel_press() -> void:
	var far := Vector2(-100000, -100000)
	var mv := InputEventMouseMotion.new()   # önce dışarı çık: buton "içeride basılı" durumunu bıraksın
	mv.position = far
	mv.global_position = far
	mv.button_mask = MOUSE_BUTTON_MASK_LEFT
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = false
	ev.position = far
	ev.global_position = far
	_faking = true
	get_viewport().push_input(mv, true)
	get_viewport().push_input(ev, true)
	_faking = false


func _process(delta: float) -> void:
	if _glide == null:
		return
	if not is_instance_valid(_glide) or not _glide.is_visible_in_tree() or absf(_vel) < 20.0:
		_glide = null
		return
	_glide_pos += _vel * delta
	_vel *= exp(-FRICTION * delta)
	_glide.scroll_vertical = int(round(_glide_pos))
	if _glide.scroll_vertical != int(round(_glide_pos)):   # uca dayandı
		_glide = null
