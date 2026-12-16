class_name EndlessPerks
extends RefCounted
## Sonsuz Perkleri: 20. dalgadan sonra her 5 dalgada bir (20, 25, 30...) 3 güçlü pasiften biri seçilir.
## Perkler BİRİKİR (aynısı tekrar seçilirse güçlenir) ve eşya/stat azalan getirisine takılmaz:
## sonsuzda katlanarak büyüyen zombilere karşı oyuncunun gücü de büyümeye devam eder.
## Ayrıca Sertleşme (mağaza, RunState.harden) ve boss sonrası kalkan burada hesaplanır.
## Hedef (docs/TASARIM.md): ortalama oyuncu 30-40, iyi 45-55, çok iyi + şanslı build 65-70.

const EVERY := 5
const CHOICES := 3

## id -> [ikon, en fazla yığın]
const PERKS := {
	"power": ["damage_pct", 99],       ## tüm hasar ×1,25
	"haste": ["attack_speed_pct", 99], ## saldırı hızı ×1,15
	"vitality": ["max_hp", 99],        ## maks can ×1,25
	"bone": ["armor", 8],              ## alınan hasar ×0,86
	"vampire": ["life_steal", 5],      ## öldürme başına maks canın %0,25'i iyileşme
	"last_breath": ["medal", 3],      ## ölümcül darbede (dalga başına) 1 canla kalk
	"shock": ["bolt", 5],             ## 5 sn'de bir şok dalgası: zombi canının %20'si (+%10/yığın)
	"reaper": ["skull", 5],           ## canı %12'nin (+%6/yığın) altına düşen zombi anında ölür
	"regen": ["hp_regen", 4],          ## saniyede maks canın %1'i iyileşme
	"greed": ["material", 4],          ## malzeme +%25
}

const DAMAGE := 1.25
const SPEED := 1.15
const HP := 1.25
const BONE := 0.86
const BONE_MIN := 0.30
const VAMP := 0.0025
const SHOCK_EVERY := 5.0
const SHOCK_RADIUS := 270.0
const REGEN := 0.01
const GREED := 0.25

## Sertleşme (mağaza): her seviye maks can +%8 ve alınan hasar ×0,96; fiyatı her alımda büyür
const HARDEN_HP := 0.08
const HARDEN_DR := 0.96
const HARDEN_DR_MIN := 0.40
## Boss sonrası: sonraki dalga maks canın %60'ı kadar kalkanla başlar (10 sn sürer)
const BOSS_SHIELD := 0.6
const BOSS_SHIELD_TIME := 10.0

static var _heal_acc: float = 0.0
static var _shock_t: float = 0.0
static var _breaths_used: int = 0


static func stacks(id: String) -> int:
	return int(RunState.perks.get(id, 0))


static func add(id: String) -> void:
	RunState.perks[id] = stacks(id) + 1
	print("[Vlys] Sonsuz perk: %s (%d)" % [id, stacks(id)])


## Bu dalganın sonunda perk seçimi var mı? (20, 25, 30... — Sonsuz Mod'a girişte de)
static func earned_at(finished_wave: int) -> bool:
	var total := RunState.get_config().total_waves
	return finished_wave >= total and (finished_wave - total) % EVERY == 0


## Seçenekler: en fazla yığına ulaşmamış perklerden rastgele 3 farklı
static func roll() -> Array[String]:
	var pool: Array[String] = []
	for id: String in PERKS:
		if stacks(id) < int(PERKS[id][1]):
			pool.append(id)
	var out: Array[String] = []
	while out.size() < CHOICES and not pool.is_empty():
		var i := RunState.rng.randi_range(0, pool.size() - 1)
		out.append(pool[i])
		pool.remove_at(i)
	return out


static func icon(id: String) -> String:
	return String(PERKS[id][0])


static func title(id: String) -> String:
	return TranslationServer.translate("PERK_" + id.to_upper())


## Kart açıklaması (mevcut -> sonraki)
static func describe(id: String) -> String:
	var n := stacks(id)
	var t := TranslationServer.translate("PERK_" + id.to_upper() + "_DESC")
	var vals := {
		"power": [_pct(pow(DAMAGE, n) - 1.0), _pct(pow(DAMAGE, n + 1) - 1.0)],
		"haste": [_pct(pow(SPEED, n) - 1.0), _pct(pow(SPEED, n + 1) - 1.0)],
		"vitality": [_pct(pow(HP, n) - 1.0), _pct(pow(HP, n + 1) - 1.0)],
		"bone": [_pct(1.0 - _bone(n)), _pct(1.0 - _bone(n + 1))],
		"vampire": ["%.2f%%" % (VAMP * 100.0 * n), "%.2f%%" % (VAMP * 100.0 * (n + 1))],
		"last_breath": [str(n), str(n + 1)],
		"shock": [_pct(shock_frac(n)), _pct(shock_frac(n + 1))],
		"reaper": [_pct(reaper_frac(n)), _pct(reaper_frac(n + 1))],
		"regen": ["%d%%" % int(REGEN * 100.0 * n), "%d%%" % int(REGEN * 100.0 * (n + 1))],
		"greed": [_pct(GREED * n), _pct(GREED * (n + 1))],
	}
	var v: Array = vals.get(id, ["", ""])
	return t + "\n" + TranslationServer.translate("PERK_NOW").format({"a": v[0], "b": v[1]})


static func _pct(x: float) -> String:
	return "%d%%" % int(round(x * 100.0))


static func _bone(n: int) -> float:
	return maxf(pow(BONE, n), BONE_MIN)


static func shock_frac(n: int) -> float:
	return 0.0 if n <= 0 else minf(0.20 + 0.10 * float(n - 1), 0.60)


static func reaper_frac(n: int) -> float:
	return 0.0 if n <= 0 else minf(0.12 + 0.06 * float(n - 1), 0.36)


# ---------------- Etkiler ----------------

static func damage_mult() -> float:
	return pow(DAMAGE, stacks("power")) * CompanionDrone.damage_mult()


static func speed_mult() -> float:
	return pow(SPEED, stacks("haste"))


static func hp_mult() -> float:
	return pow(HP, stacks("vitality")) * (1.0 + HARDEN_HP * RunState.harden)


## Alınan hasar çarpanı (zırhtan sonra): Kemik Zırh × Sertleşme
static func taken_mult() -> float:
	return _bone(stacks("bone")) * maxf(pow(HARDEN_DR, RunState.harden), HARDEN_DR_MIN) * CompanionDrone.taken_mult()


static func material_bonus() -> float:
	return GREED * stacks("greed")


## Sertleşme fiyatı: seviye ve sonsuz dalga sayısıyla büyür
static func harden_price() -> int:
	var e := maxi(RunState.wave - RunState.get_config().total_waves, 0)
	return int(round((70.0 + 10.0 * e) * pow(1.35, RunState.harden)))


static func on_wave_start(p: Player) -> void:
	_heal_acc = 0.0
	_shock_t = SHOCK_EVERY
	_breaths_used = 0
	if RunState.boss_shield_next:
		RunState.boss_shield_next = false
		p.set_shield(p.max_hp * BOSS_SHIELD)
		p.shield_timer = BOSS_SHIELD_TIME
		Fx.text(p.global_position + Vector2(0, -100), TranslationServer.translate("PERK_BOSS_SHIELD"), Color("8fd8ff"), true)


## Player._physics_process çağırır
static func tick(p: Player, delta: float) -> void:
	if RunState.perks.is_empty() or p.is_dead:
		return
	var r := stacks("regen")
	if r > 0 and not (p.character and p.character.no_regen):
		_heal_acc += p.max_hp * REGEN * r * delta
	if _heal_acc >= maxf(1.0, p.max_hp * 0.02):
		p.heal(_heal_acc)
		_heal_acc = 0.0
	var s := stacks("shock")
	if s > 0:
		_shock_t -= delta
		if _shock_t <= 0.0:
			_shock_t = SHOCK_EVERY
			_shock(p, shock_frac(s))


static func on_kill(p: Player) -> void:
	var v := stacks("vampire")
	if v > 0:
		_heal_acc += p.max_hp * VAMP * v


## Ölümcül darbe: Son Nefes yığını kadar (dalga başına) 1 canla kalk
static func try_last_breath(p: Player) -> bool:
	if _breaths_used >= stacks("last_breath"):
		return false
	_breaths_used += 1
	return true


## Vuruş sonrası: canı eşiğin altına düşen normal zombi anında ölür
static func reaper_check(e: Enemy) -> bool:
	var n := stacks("reaper")
	return n > 0 and not e.is_boss() and e.hp > 0.0 and e.hp < e.max_hp * reaper_frac(n)


static func _shock(p: Player, frac: float) -> void:
	var r2 := SHOCK_RADIUS * SHOCK_RADIUS
	for e: Enemy in Enemy.active.duplicate():
		if not is_instance_valid(e) or not e.is_alive:
			continue
		var d := e.global_position - p.global_position
		if d.length_squared() > r2:
			continue
		var hit := HitInfo.new()
		hit.amount = maxi(1, roundi(e.max_hp * (frac * 0.1 if e.is_boss() else frac)))
		hit.direction = d.normalized()
		hit.knockback = 60.0
		e.take_hit(hit, false)
		if e.is_alive and not e.is_boss():
			e.push(d.normalized() * 420.0)
	Fx.explosion(p.global_position, SHOCK_RADIUS * 0.6)
	Events.screen_shake_requested.emit(0.25, 0.2)
