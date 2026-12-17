class_name WebTextInput
extends RefCounted
## Telefon tarayıcısında (web + dokunmatik) Godot'un LineEdit'i ekran klavyesini açamıyor (iPhone Safari vb.).
## Orada alana dokununca tarayıcının kendi yazı penceresi (window.prompt) açılır; yazılan metin alana konur.
## Masaüstü web ve APK'da hiçbir şey değişmez.


static func active() -> bool:
	return OS.has_feature("web") and DisplayServer.is_touchscreen_available()


static func attach(edit: LineEdit, title: String) -> void:
	if not active():
		return
	edit.virtual_keyboard_enabled = false
	edit.gui_input.connect(func(ev: InputEvent) -> void:
		var tap := false
		if ev is InputEventScreenTouch:
			tap = not (ev as InputEventScreenTouch).pressed
		elif ev is InputEventMouseButton:
			var mb := ev as InputEventMouseButton
			tap = not mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT
		if not tap:
			return
		edit.accept_event()
		var js := "(function(){var r=window.prompt(%s,%s);return r===null?'\\u0001':r;})()" \
				% [JSON.stringify(title), JSON.stringify(edit.text)]
		var res = JavaScriptBridge.eval(js, true)
		if res == null or String(res) == "\u0001":
			return
		var t := String(res).substr(0, edit.max_length) if edit.max_length > 0 else String(res)
		edit.text = t
		edit.caret_column = t.length()
		edit.text_changed.emit(t))
