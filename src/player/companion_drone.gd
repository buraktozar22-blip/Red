class_name CompanionDrone
extends Node2D
## Savaş Dronu (gerçek parayla, Play ürünü `companion_drone`, kalıcı): oyuncunun yanında uçar,
## en yakın zombiye lazer atar ve oyuncuya destek verir:
##   hasar ×1,25 ve alınan hasar ×0,80; Sonsuz Mod'da her dalga ~%3,5 büyür (tavan ×4 / ×0,25).
## Formülle (docs/TASARIM.md "Sonsuz Mod güç artışı") sahibine yaklaşık +8..+11 dalga kazandırır.

const DMG_BASE := 1.25
const DMG_GROWTH := 1.035
const DMG_MAX := 4.0
const TAKEN_BASE := 0.80
const TAKEN_GROWTH := 0.965
const TAKEN_MIN := 0.25
const FIRE_EVERY := 0.45
const RANGE := 430.0
const MAXHP_HIT := 0.04   ## lazer: normal zombinin en yüksek canının %4'ü (+ düz hasar)

static var active: bool = false

var player: Player
var _t: float = 0.0
var _fire_t: float = 0.0
var _beam_to := Vector2.ZERO
var _beam_t: float = 0.0


static func owned() -> bool:
	return bool(SaveManager.meta.get("drone", false)) or GameArgs.has("--drone")


static func _endless_waves() -> int:
	if not RunState.endless:
		return 0
	return maxi(RunState.wave - RunState.get_config().total_waves, 0)


## Oyuncu hasar çarpanı (EndlessPerks.damage_mult içinde)
static func damage_mult() -> float:
	if not active:
		return 1.0
	return minf(DMG_BASE * pow(DMG_GROWTH, _endless_waves()), DMG_MAX)


## Alınan hasar çarpanı (EndlessPerks.taken_mult içinde)
static func taken_mult() -> float:
	if not active:
		return 1.0
	return maxf(TAKEN_BASE * pow(TAKEN_GROWTH, _endless_waves()), TAKEN_MIN)


static func spawn(p: Player) -> CompanionDrone:
	var d := CompanionDrone.new()
	d.player = p
	d.z_index = 20
	p.get_parent().add_child(d)
	d.global_position = p.global_position + Vector2(-60, -70)
	active = true
	print("[Vlys] Savaş Dronu etkin")
	return d


func _exit_tree() -> void:
	active = false


func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	_t += delta
	# oyuncunun omzunun üstünde yavaş bir daire çizer
	var target := player.global_position + Vector2(cos(_t * 1.3) * 62.0, -78.0 + sin(_t * 2.6) * 12.0)
	global_position = global_position.lerp(target, minf(1.0, delta * 6.0))
	_beam_t = maxf(_beam_t - delta, 0.0)
	_fire_t -= delta
	if _fire_t <= 0.0 and not player.is_dead:
		_fire_t = FIRE_EVERY
		_fire()
	queue_redraw()


func _fire() -> void:
	var best: Enemy = null
	var best_d := RANGE * RANGE
	for e: Enemy in Enemy.active:
		if not is_instance_valid(e) or not e.is_alive or e.phased:
			continue
		var d := e.global_position.distance_squared_to(global_position)
		if d < best_d:
			best_d = d
			best = e
	if best == null:
		return
	var hit := HitInfo.new()
	var flat := (6.0 + 1.5 * RunState.wave) * (1.0 + player.stats.damage_pct / 100.0) * damage_mult()
	var pct := best.max_hp * (MAXHP_HIT * 0.15 if best.is_boss() else MAXHP_HIT)
	hit.amount = maxi(1, roundi(flat + pct))
	hit.direction = (best.global_position - global_position).normalized()
	hit.knockback = 20.0
	hit.source = &"turret"
	_beam_to = best.global_position
	_beam_t = 0.09
	best.take_hit(hit)


func _draw() -> void:
	if _beam_t > 0.0:
		var to := to_local(_beam_to)
		draw_line(Vector2(0, 6), to, Color(1.0, 0.25, 0.2, 0.35), 7.0, true)
		draw_line(Vector2(0, 6), to, Color(1.0, 0.85, 0.7, 0.95), 2.5, true)
	# gölge (yerde)
	draw_set_transform(Vector2(0, 74), 0.0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, 22.0, Color(0, 0, 0, 0.28))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var bob := sin(_t * 5.0) * 2.0
	var o := Vector2(0, bob)
	# kollar + pervaneler
	var arm := Color("2a2e35")
	for s in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var tip: Vector2 = o + Vector2(s.x * 24.0, s.y * 13.0)
		draw_line(o, tip, Color("111317"), 6.0, true)
		draw_line(o, tip, arm, 3.5, true)
		var spin: float = _t * 40.0 + s.x * 1.3
		draw_set_transform(tip + Vector2(0, -4), 0.0, Vector2(1.0, 0.32))
		draw_circle(Vector2.ZERO, 13.0, Color(0.75, 0.8, 0.85, 0.18))
		draw_line(Vector2(cos(spin), sin(spin)) * -13.0, Vector2(cos(spin), sin(spin)) * 13.0, Color(0.85, 0.9, 0.95, 0.55), 2.0, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_circle(tip + Vector2(0, -3), 3.5, Color("15171b"))
	# gövde
	draw_circle(o, 13.0, Color("101215"))
	draw_circle(o, 11.0, Color("3a4049"))
	draw_circle(o + Vector2(-3, -4), 5.0, Color("5b636e"))
	# göz / kamera (atış anında parlar)
	var glow := 1.0 if _beam_t > 0.0 else 0.6 + 0.3 * sin(_t * 6.0)
	draw_circle(o + Vector2(0, 4), 5.5, Color(0.08, 0.02, 0.02))
	draw_circle(o + Vector2(0, 4), 3.6, Color(1.0, 0.22, 0.15, glow))
	draw_circle(o + Vector2(-1, 3), 1.2, Color(1, 0.9, 0.8, glow))
	# yan ışıklar
	draw_circle(o + Vector2(-11, 0), 2.0, Color(0.3, 0.7, 1.0, 0.9) if int(_t * 3.0) % 2 == 0 else Color(0.2, 0.3, 0.4))
	draw_circle(o + Vector2(11, 0), 2.0, Color(1.0, 0.3, 0.25, 0.9) if int(_t * 3.0) % 2 == 1 else Color(0.4, 0.2, 0.2))
