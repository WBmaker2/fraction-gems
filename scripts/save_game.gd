# scripts/save_game.gd — 진행 상황 로컬 JSON 저장·복원 (자동 로드 SaveGame)
# 파일: user://fraction_gems_save.json — 서버·계정 없음, 기기 로컬에만 저장
extends Node

const SAVE_PATH := "user://fraction_gems_save.json"
const SAVE_VERSION := 1
const MAX_LANTERNS := 6
const MAX_COUNT := 1_000_000_000_000

var unlocked_lantern: int = 1
var lanterns: Dictionary = {}
var selected_lantern_id: String = ""
var discovered_families: Array = []
var last_save_ok: bool = true
var save_path: String = SAVE_PATH

func _ready() -> void:
	load_progress()

func _reset_progress_fields() -> void:
	unlocked_lantern = 1
	lanterns = {}
	selected_lantern_id = ""
	discovered_families = []

func _is_number(value: Variant) -> bool:
	return typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT

func _read_int(value: Variant, fallback: int, lo: int, hi: int, label: String) -> int:
	if not _is_number(value):
		push_warning("SaveGame: %s 값이 올바르지 않아 %d로 복구합니다." % [label, fallback])
		return fallback
	if typeof(value) == TYPE_FLOAT:
		var f: float = value
		if is_nan(f) or is_inf(f):
			push_warning("SaveGame: %s 값이 올바르지 않아 %d로 복구합니다." % [label, fallback])
			return fallback
		if f < float(lo):
			return lo
		if f > float(hi):
			return hi
		return int(f)
	return clampi(int(value), lo, hi)

func _read_bool(value: Variant, label: String) -> bool:
	if typeof(value) == TYPE_BOOL:
		return bool(value)
	push_warning("SaveGame: %s 값이 올바르지 않아 false로 복구합니다." % label)
	return false

func _read_record(raw_rec: Dictionary, id: String) -> Dictionary:
	return {
		"cleared": _read_bool(raw_rec.get("cleared", false), "등불 '%s' cleared" % id),
		"stars": _read_int(raw_rec.get("stars", 0), 0, 0, 3, "등불 '%s' stars" % id),
		"best_score": _read_int(raw_rec.get("best_score", 0), 0, 0, MAX_COUNT, "등불 '%s' best_score" % id),
		"best_moves_left": _read_int(raw_rec.get("best_moves_left", 0), 0, 0, MAX_COUNT, "등불 '%s' best_moves_left" % id),
		"hints_used": _read_int(raw_rec.get("hints_used", 0), 0, 0, MAX_COUNT, "등불 '%s' hints_used" % id),
	}

func load_progress(path: String = "") -> bool:
	var target := save_path if path.is_empty() else path
	_reset_progress_fields()
	if not FileAccess.file_exists(target):
		return false
	var file := FileAccess.open(target, FileAccess.READ)
	if file == null:
		push_warning("SaveGame: 세이브 파일을 열 수 없습니다 (오류 %d). 기본값으로 시작합니다." % FileAccess.get_open_error())
		return false
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK:
		push_warning("SaveGame: 세이브 파일이 손상되었습니다 (%s, %d행). 기본값으로 복구합니다." % [json.get_error_message(), json.get_error_line()])
		return false
	var parsed = json.data
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("SaveGame: 세이브 파일이 손상되었습니다 (최상위가 객체가 아님). 기본값으로 복구합니다.")
		return false
	var raw_version = parsed.get("version", SAVE_VERSION)
	if not _is_number(raw_version) or int(raw_version) != SAVE_VERSION:
		push_warning("SaveGame: 지원하지 않는 세이브 버전 '%s'입니다. 기본값으로 복구합니다." % str(raw_version))
		return false
	unlocked_lantern = _read_int(parsed.get("unlocked_lantern", 1), 1, 1, MAX_LANTERNS, "unlocked_lantern")
	var raw_lanterns = parsed.get("lanterns", {})
	if typeof(raw_lanterns) == TYPE_DICTIONARY:
		for raw_key in raw_lanterns.keys():
			var id := str(raw_key).strip_edges()
			var raw_rec = raw_lanterns[raw_key]
			if id.is_empty() or typeof(raw_rec) != TYPE_DICTIONARY:
				push_warning("SaveGame: 등불 '%s' 기록이 손상되어 건너뜁니다." % str(raw_key))
				continue
			lanterns[id] = _read_record(raw_rec, id)
	else:
		push_warning("SaveGame: lanterns 항목이 손상되어 빈 기록으로 복구합니다.")
	var raw_families = parsed.get("discovered_families", [])
	if typeof(raw_families) == TYPE_ARRAY:
		for fam in raw_families:
			if typeof(fam) != TYPE_STRING:
				push_warning("SaveGame: discovered_families의 잘못된 항목을 건너뜁니다.")
				continue
			var key := str(fam).strip_edges()
			if not key.is_empty() and not discovered_families.has(key):
				discovered_families.append(key)
	else:
		push_warning("SaveGame: discovered_families 항목이 손상되어 빈 목록으로 복구합니다.")
	return true

func save_progress(path: String = "") -> bool:
	var target := save_path if path.is_empty() else path
	var data := {
		"version": SAVE_VERSION,
		"unlocked_lantern": clampi(unlocked_lantern, 1, MAX_LANTERNS),
		"lanterns": lanterns,
		"discovered_families": discovered_families,
	}
	var file := FileAccess.open(target, FileAccess.WRITE)
	if file == null:
		last_save_ok = false
		push_warning("SaveGame: 세이브 파일을 저장할 수 없습니다 (오류 %d)." % FileAccess.get_open_error())
		return false
	file.store_string(JSON.stringify(data, "\t") + "\n")
	file.close()
	last_save_ok = true
	return true

func reset_progress(save_now: bool = true) -> void:
	_reset_progress_fields()
	if save_now:
		save_progress()

func get_record(id: String) -> Dictionary:
	if lanterns.has(id):
		return (lanterns[id] as Dictionary).duplicate()
	return {"cleared": false, "stars": 0, "best_score": 0, "best_moves_left": 0, "hints_used": 0}

func is_unlocked(index: int) -> bool:
	return index >= 1 and index <= unlocked_lantern

func discover_family(key: String) -> bool:
	var clean := key.strip_edges()
	if clean.is_empty() or discovered_families.has(clean):
		return false
	discovered_families.append(clean)
	save_progress()
	return true

func record_hint(id: String) -> void:
	var rec := get_record(id)
	rec["hints_used"] = int(rec.get("hints_used", 0)) + 1
	lanterns[id] = rec
	save_progress()

func record_clear(id: String, stars: int, score: int, moves_left: int) -> void:
	var rec := get_record(id)
	rec["cleared"] = true
	rec["stars"] = maxi(int(rec.get("stars", 0)), stars)
	rec["best_score"] = maxi(int(rec.get("best_score", 0)), score)
	rec["best_moves_left"] = maxi(int(rec.get("best_moves_left", 0)), moves_left)
	lanterns[id] = rec
	var num := 0
	if id.begins_with("lantern-"):
		num = int(id.trim_prefix("lantern-"))
	if num > 0:
		unlocked_lantern = maxi(unlocked_lantern, mini(num + 1, MAX_LANTERNS))
	save_progress()
