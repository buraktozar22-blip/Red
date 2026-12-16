class_name Synergy
extends RefCounted
## Karakter kombinasyonları: her karakterin KENDİ kombinasyonu vardır, hepsi aynı düzende:
##   meslek (imza) silahı ★ + 1 silah + 1 eşya  ->  3/3 olunca özel güç (docs/TASARIM.md "Karakter kombinasyonları").
## Yalnızca seçili karakterin kombinasyonu sayılır. Parçalar: silah ailesi (herhangi tier) / eşya (en az 1 adet).
## Sayımlar silah/eşya listesinin özetiyle önbelleğe alınır (her mermide yeniden hesaplanmaz).

const NEED := 3
## id -> [karakter, [silah, silah], eşya, renk]
const COMBOS := {
	"butchery": ["butcher", ["cleaver", "machete"], "whetstone", Color("d83a3a")],
	"mechanic": ["engineer", ["drill", "nailgun"], "tool_kit", Color("4ab0d8")],
	"military": ["veteran", ["assault_rifle", "shotgun"], "weapon_belt", Color("8ab04a")],
	"arsonist": ["chemist", ["acid_sprayer", "molotov"], "gunpowder", Color("ff7a2a")],
	"express": ["courier", ["slingshot", "bat"], "running_shoes", Color("ffd84a")],
	"hospital": ["medic", ["syringe_gun", "dart"], "bandage", Color("6fe08a")],
	"riot": ["police", ["taser", "pistol"], "leather_vest", Color("5a8cff")],
	"rite": ["cultist", ["ritual_dagger", "whip"], "cursed_skull", Color("b05aff")],
	"harvest": ["farmer", ["pitchfork", "scythe"], "clover", Color("a8d84a")],
	"street": ["skater", ["skateboard", "spiked_bat"], "energy_drink", Color("ff5ab0")],
	"blasting": ["miner", ["pickaxe", "dynamite"], "gunpowder", Color("ffa83a")],
	"hunt": ["hunter", ["hunting_rifle", "crossbow"], "binoculars", Color("c8a46a")],
	"ring": ["boxer", ["brass_knuckles", "hammer"], "spiked_gloves", Color("ff4a4a")],
}
const HOSPITAL_EVERY := 8.0
const HOSPITAL_HEAL := 0.08
const RITE_KILLS := 25
const STREET_DASH_DAMAGE := 2.5   ## kaçış yolundaki zombilere: (8 + 2·dalga) × bu

static var _key: int = 0
static var _count: int = 0
static var _key_char: StringName = &""
static var shot_counter: int = 0
static var _hit_counter: int = 0
static var _melee_counter: int = 0
static var _kills: int = 0
static var _hosp_t: float = 0.0
static var _turrets: Array = []
static var _announced: bool = false   ## bu run'da tamamlanma duyurusu yapıldı
static var test_force: bool = false   ## CI: --synergy-test (kombinasyon etkin)


## Seçili karakterin kombinasyonu ("" = yok)
static func active_id() -> String:
	return id_for(String(RunState.character_id))


static func id_for(character_id: String) -> String:
	for id: String in COMBOS:
		if COMBOS[id][0] == character_id:
			return id
	return ""


static func weapons_of(id: String) -> Array:
	return COMBOS[id][1] if COMBOS.has(id) else []


static func item_of(id: String) -> String:
	return String(COMBOS[id][2]) if COMBOS.has(id) else ""


static func color(id: String) -> Color:
	return COMBOS[id][3] if COMBOS.has(id) else Color.WHITE


static func _has_weapon(fam: String) -> bool:
	for w in RunState.weapons:
		if String(w["family"]) == fam:
			return true
	return false


static func _has_item(id: String) -> bool:
	return int(RunState.items.get(id, 0)) > 0


## Parçalar: [[ad, var mı], ...] (silah, silah, eşya)
static func pieces(id: String) -> Array:
	var out := []
	for f: String in weapons_of(id):
		var d := WeaponDB.get_weapon(f, 1)
		out.append([TranslationServer.translate(d.name_key) if d else f, _has_weapon(f) or test_force, f, true])
	var it := ItemDB.get_item(item_of(id))
	out.append([TranslationServer.translate(it.name_key) if it else item_of(id), _has_item(item_of(id)) or test_force, item_of(id), false])
	return out


static func count(id: String = "") -> int:
	if id == "":
		id = active_id()
	if id == "" or id != active_id():
		return 0
	if test_force:
		return NEED
	var k := hash(RunState.weapons) ^ hash(RunState.items)
	if k == _key and _key_char == RunState.character_id:
		return _count
	_key = k
	_key_char = RunState.character_id
	var n := 0
	for f: String in weapons_of(id):
		n += int(_has_weapon(f))
	n += int(_has_item(item_of(id)))
	_count = n
	return n


static func is_active(id: String) -> bool:
	return id == active_id() and count(id) >= NEED


static func name_key(id: String) -> String:
	return "SYN_" + id.to_upper()


static func desc_key(id: String) -> String:
	return "SYN_" + id.to_upper() + "_DESC"


## "Satır + Pala + Bileği Taşı"
static func recipe_text(id: String) -> String:
	var names: PackedStringArray = []
	for p in pieces(id):
		names.append(String(p[0]))
	return " + ".join(names)


## Silah ailesi seçili karakterin kombinasyon parçası mı (mağaza kartı / silah yerleri)
static func sets_for_weapon(family: String) -> Array[String]:
	var out: Array[String] = []
	var id := active_id()
	if id != "" and family in weapons_of(id):
		out.append(id)
	return out


static func sets_for_item(item_id: String) -> Array[String]:
	var out: Array[String] = []
	var id := active_id()
	if id != "" and item_id == item_of(id):
		out.append(id)
	return out


## Kombinasyon bu çağrıda ilk kez tamamlandı mı (bir run'da bir kez duyurulur)
static func just_completed() -> bool:
	var id := active_id()
	if _announced or id == "" or count(id) < NEED:
		return false
	_announced = true
	print("[Vlys] Kombinasyon tamam: %s" % id)
	return true


static func reset_run() -> void:
	_announced = count() >= NEED   # kayıttan dönüşte tekrar duyurma
	_kills = 0
	shot_counter = 0
	_hit_counter = 0
	_melee_counter = 0


# ---------------- Etkiler ----------------

## KUNDAKÇI: yanan zombi ölünce patlar · KASAPHANE: kanayan zombi ölünce kanama bulaşır · KARANLIK AYİN: ruh sayacı
static func on_enemy_died(e: Enemy, burning: bool) -> void:
	if Game.current == null:
		return
	var p := Game.get_player()
	if burning and is_active("arsonist"):
		var dmg := (8.0 + RunState.wave * 2.0) * (1.0 + (p.stats.damage_pct / 100.0 if p else 0.0))
		_explode_later.call_deferred(e.global_position, dmg, 85.0)
		DangerLog.once("syn_arsonist", "[Vlys] Kombinasyon: kundakçı patlaması")
	if is_active("butchery") and e.is_bleeding():
		for o in Combat.enemies_in_circle(e.global_position, 95.0):
			if o != e and o.is_alive:
				o.add_bleed(3.0 + RunState.wave * 0.8, 3.0)
				DangerLog.once("syn_bleed", "[Vlys] Kombinasyon: kanama bulaştı")
	if is_active("rite") and p:
		_kills += 1
		if _kills >= RITE_KILLS:
			_kills = 0
			var dmg2 := (20.0 + RunState.wave * 5.0) * (1.0 + p.stats.damage_pct / 100.0)
			_explode_later.call_deferred(p.global_position, dmg2, 210.0)
			Fx.text(p.global_position + Vector2(0, -90), TranslationServer.translate("SYN_RITE_PROC"), Color("c890ff"), true)
			DangerLog.once("syn_rite", "[Vlys] Kombinasyon: ruh patlaması")


static func _explode_later(at: Vector2, dmg: float, radius: float) -> void:
	if Game.current == null:
		return
	Combat.explode(at, radius, dmg, 0.05, 1.5, 4.0, 0.0, [], &"ranged")


## KASAPHANE: kanama çarpanı
static func bleed_multiplier() -> float:
	return 2.0 if is_active("butchery") else 1.0


## ASKERİ TEÇHİZAT: her 10. mermi delici
static func empower_shot(p: Projectile) -> void:
	if not is_active("military"):
		return
	shot_counter += 1
	if shot_counter % 10 == 0:
		p.empower(3)
		DangerLog.once("syn_military", "[Vlys] Kombinasyon: delici mermi")


## Saldırı hızı çarpanı (Weapon.effective_cooldown): ASKERİ ateşli +%15, EKSPRES hareket ederken +%25
static func attack_speed_mult(melee: bool, player: Player) -> float:
	var id := active_id()
	if id == "military" and not melee and is_active(id):
		return 1.15
	if id == "express" and is_active(id) and player.velocity.length() > 30.0:
		return 1.25
	return 1.0


## EKSPRES: toplama mesafesi
static func pickup_mult() -> float:
	return 1.6 if is_active("express") else 1.0


## HASAT ZAMANI: malzeme +%5
static func material_bonus() -> float:
	return 0.05 if is_active("harvest") else 0.0


## PATLATMA: patlama yarıçapı / hasar (yalnızca oyuncu silahları)
static func explosion_mults(source: StringName) -> Vector2:
	if is_active("blasting") and (source == &"ranged" or source == &"melee"):
		return Vector2(1.4, 1.3)
	return Vector2.ONE


## ÇEVİK KUVVET: önden gelen hasar ek -%15
static func front_guard_mult() -> float:
	return 0.85 if is_active("riot") else 1.0


## Vuruş hasarı düzeltmesi (Enemy.take_hit, hasar düşülmeden önce)
static func modify_hit(e: Enemy, info: HitInfo) -> void:
	var id := active_id()
	if id == "" or not is_active(id) or info.source == &"":
		return
	match id:
		"harvest":
			if info.source == &"melee" and RunState.rng.randf() < 0.15:
				info.amount *= 2
				info.is_crit = true
		"hunt":
			var p := Game.get_player()
			var m := 1.0
			if p and e.global_position.distance_squared_to(p.global_position) > 300.0 * 300.0:
				m *= 1.35
			if e.is_elite() or e.is_boss():
				m *= 1.2
			info.amount = maxi(1, roundi(info.amount * m))
		"ring":
			if info.source == &"melee":
				info.amount = maxi(1, roundi(info.amount * 1.2))
				_melee_counter += 1
				if _melee_counter % 3 == 0 and not e.is_boss():
					info.knockback += 70.0
					e.add_slow(0.85, 1.0)
		"riot":
			_hit_counter += 1
			if _hit_counter % 5 == 0 and not e.is_boss():
				e.add_slow(0.9, 1.0)
				DangerLog.once("syn_riot", "[Vlys] Kombinasyon: sersemletme")


## SOKAK STİLİ: 2 kaçış hakkı
static func dash_charges() -> int:
	return 2 if is_active("street") else 1


## SOKAK STİLİ: kaçış yolundaki zombilere hasar (PlayerActions her fizik adımında, atılma sürerken)
static func dash_hit(p: Player, hit_ids: Dictionary) -> void:
	if not is_active("street"):
		return
	for e in Combat.enemies_in_circle(p.global_position, 60.0):
		var k := e.get_instance_id()
		if hit_ids.has(k):
			continue
		hit_ids[k] = true
		DangerLog.once("syn_street", "[Vlys] Kombinasyon: kaçış vuruşu")
		var info := HitInfo.new()
		info.amount = maxi(1, roundi((8.0 + 2.0 * RunState.wave) * STREET_DASH_DAMAGE * (1.0 + p.stats.damage_pct / 100.0)))
		info.knockback = 30.0
		info.direction = (e.global_position - p.global_position).normalized()
		info.source = &"melee"
		e.take_hit(info)


## SAHRA HASTANESİ: 8 sn'de bir maks canın %8'i; can doluysa fazlası kalkana (en fazla maks canın %30'u)
static func tick(p: Player, delta: float) -> void:
	if not is_active("hospital") or p.is_dead:
		return
	_hosp_t += delta
	if _hosp_t < HOSPITAL_EVERY:
		return
	_hosp_t = 0.0
	var amount := p.max_hp * HOSPITAL_HEAL
	var missing := p.max_hp - p.hp
	if missing > 0.0:
		p.heal(minf(amount, missing))
	DangerLog.once("syn_hosp", "[Vlys] Kombinasyon: sahra iyileştirmesi")
	var over := amount - maxf(missing, 0.0)
	if over > 0.0:
		p.set_shield(minf(p.shield + over, p.max_hp * 0.3))


## TAMİRCİ: her dalga başında +1 taret (%50 güçlü)
static func on_wave_start(player: Player) -> void:
	on_wave_end()
	_hosp_t = 0.0
	if not is_active("mechanic"):
		return
	var t := Turret.new()
	t.player = player
	t.base_damage = 12.0
	t.ranged_scaling = 1.35
	player.get_parent().add_child(t)
	t.global_position = Game.get_arena().clamp_inside(player.global_position + Vector2(-60, 40), 30.0)
	t.reset_physics_interpolation()
	_turrets.append(t)
	print("[Vlys] Kombinasyon: Tamirci tareti")


static func on_wave_end() -> void:
	for t in _turrets:
		if is_instance_valid(t):
			t.queue_free()
	_turrets.clear()
