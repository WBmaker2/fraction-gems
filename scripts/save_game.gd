# scripts/save_game.gd — 등불 진행 상황 (자동 로드 SaveGame)
# Phase 3.4에서는 세션 메모리만 사용하고, Phase 3.7에서 user:// JSON 저장을 추가한다.
extends Node

var unlocked_lantern: int = 1
var lanterns: Dictionary = {}
var selected_lantern_id: String = ""
var discovered_families: Array = []

func reset_progress() -> void:
	unlocked_lantern = 1
	lanterns = {}
	selected_lantern_id = ""
	discovered_families = []

func get_record(id: String) -> Dictionary:
	if lanterns.has(id):
		return (lanterns[id] as Dictionary).duplicate()
	return {"cleared": false, "stars": 0, "best_score": 0, "best_moves_left": 0, "hints_used": 0}

func is_unlocked(index: int) -> bool:
	return index >= 1 and index <= unlocked_lantern

func record_hint(id: String) -> void:
	var rec := get_record(id)
	rec["hints_used"] = int(rec.get("hints_used", 0)) + 1
	lanterns[id] = rec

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
		unlocked_lantern = maxi(unlocked_lantern, mini(num + 1, 6))
