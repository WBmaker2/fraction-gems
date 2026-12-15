# scripts/stage_data.gd — stages.json 로더 (UI와 분리, 기본값 보완 + 경고)
class_name StageData

const DEFAULT_PATH := "res://data/stages.json"
const DEFAULT_COLS := 7
const DEFAULT_ROWS := 7
const DEFAULT_MOVES := 16
const DEFAULT_GOAL := 8
const DEFAULT_SEED := 101
const DEFAULT_FAIL_HINT := "분모가 달라도 크기가 같은 분수를 이어 보세요."
const KNOWN_FIELDS := ["id", "title", "teach", "cols", "rows", "moves", "goal_energy", "seed", "tiles", "fail_hint"]

static func load_all(path: String = DEFAULT_PATH) -> Array:
	var lanterns: Array = []
	if not FileAccess.file_exists(path):
		push_warning("StageData: 파일을 찾을 수 없습니다: %s" % path)
		return lanterns
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_warning("StageData: 파일을 열 수 없습니다: %s (오류 %d)" % [path, FileAccess.get_open_error()])
		return lanterns
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY or typeof(parsed.get("lanterns")) != TYPE_ARRAY:
		push_warning("StageData: JSON 형식이 올바르지 않습니다: %s" % path)
		return lanterns
	for entry in parsed["lanterns"]:
		if typeof(entry) != TYPE_DICTIONARY:
			push_warning("StageData: 등불 항목이 딕셔너리가 아니어서 건너뜁니다.")
			continue
		lanterns.append(_normalize_lantern(entry))
	return lanterns

static func load_lantern(id: String, path: String = DEFAULT_PATH) -> Dictionary:
	for lantern in load_all(path):
		if str(lantern.get("id", "")) == id:
			return lantern
	push_warning("StageData: 등불 '%s'을(를) 찾을 수 없어 기본 등불을 사용합니다." % id)
	return default_lantern()

static func default_lantern() -> Dictionary:
	return {
		"id": "lantern-1",
		"title": "첫 등불",
		"teach": "",
		"cols": DEFAULT_COLS,
		"rows": DEFAULT_ROWS,
		"moves": DEFAULT_MOVES,
		"goal_energy": DEFAULT_GOAL,
		"seed": DEFAULT_SEED,
		"tiles": [],
		"fail_hint": DEFAULT_FAIL_HINT,
	}

static func _normalize_lantern(raw: Dictionary) -> Dictionary:
	for key in raw.keys():
		if not (str(key) in KNOWN_FIELDS):
			push_warning("StageData: 알 수 없는 필드 '%s'를 무시합니다." % str(key))
	var id := str(raw.get("id", "")).strip_edges()
	if id.is_empty():
		id = "lantern-unknown"
		push_warning("StageData: id가 비어 있어 '%s'로 보완합니다." % id)
	elif not id.begins_with("lantern-"):
		push_warning("StageData: 알 수 없는 id 형식 '%s'입니다. 그대로 사용합니다." % id)
	var cols := _positive_int(raw.get("cols", DEFAULT_COLS), DEFAULT_COLS, "cols", id)
	var rows := _positive_int(raw.get("rows", DEFAULT_ROWS), DEFAULT_ROWS, "rows", id)
	var moves := _positive_int(raw.get("moves", DEFAULT_MOVES), DEFAULT_MOVES, "moves", id)
	var goal := _positive_int(raw.get("goal_energy", DEFAULT_GOAL), DEFAULT_GOAL, "goal_energy", id)
	var seed_value := int(raw.get("seed", DEFAULT_SEED))
	var tiles: Array = []
	var raw_tiles = raw.get("tiles", [])
	if typeof(raw_tiles) != TYPE_ARRAY:
		push_warning("StageData: '%s'의 tiles가 배열이 아니어서 빈 타일 풀을 사용합니다." % id)
	else:
		for t in raw_tiles:
			if typeof(t) != TYPE_DICTIONARY:
				push_warning("StageData: '%s'의 타일 항목이 딕셔너리가 아니어서 건너뜁니다." % id)
				continue
			if not (t.has("num") and t.has("den")):
				push_warning("StageData: '%s'의 타일에 num/den이 없어 건너뜁니다." % id)
				continue
			var n := int(t.get("num", 0))
			var d := int(t.get("den", 0))
			var w := float(t.get("weight", 1))
			if n <= 0 or d <= 0 or n >= d or w <= 0.0:
				push_warning("StageData: '%s'의 타일 %d/%d(weight %.2f)가 올바르지 않아 건너뜁니다." % [id, n, d, w])
				continue
			tiles.append({"num": n, "den": d, "weight": w})
	return {
		"id": id,
		"title": str(raw.get("title", id)),
		"teach": str(raw.get("teach", "")),
		"cols": cols,
		"rows": rows,
		"moves": moves,
		"goal_energy": goal,
		"seed": seed_value,
		"tiles": tiles,
		"fail_hint": str(raw.get("fail_hint", DEFAULT_FAIL_HINT)),
	}

static func _positive_int(value: Variant, fallback: int, field_name: String, id: String) -> int:
	var v := int(value)
	if v <= 0:
		push_warning("StageData: '%s'의 %s 값이 올바르지 않아 기본값 %d을 사용합니다." % [id, field_name, fallback])
		return fallback
	return v
