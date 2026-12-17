class_name SpawnMarker
extends Node2D
## Düşmanın doğacağı yeri önceden gösteren kırmızı X (havuzlu).

var _t: float = 0.0


func on_spawn() -> void:
	_t = 0.0
	z_index = 0   # zeminin (Arena, z=0) üstünde; sahne sırası aktörlerin altında tutar


func _process(delta: float) -> void:
	_t += delta


func _draw() -> void:
	pass   # X işareti kaldırıldı (kullanıcı isteği); işaretçi yalnızca doğma yerini tutar
