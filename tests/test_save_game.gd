# tests/test_save_game.gd — SaveGame JSON 저장·복원·손상 복구 헤드리스 테스트
extends SceneTree

const SAVE_GAME_SCRIPT := preload("res://scripts/save_game.gd")
const TEST_PATH := "user://test_fraction_gems_save.json"

var passed := 0
var failed := 0

func check(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		push_error("FAIL: " + msg)

func new_save():
	var save = SAVE_GAME_SCRIPT.new()
	save.save_path = TEST_PATH
	return save

func write_text(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()

func _init() -> void:
	var abs_path := ProjectSettings.globalize_path(TEST_PATH)
	if FileAccess.file_exists(TEST_PATH):
		DirAccess.remove_absolute(abs_path)

	# 1) 파일 없음 → 기본값
	var save1 = new_save()
	check(save1.load_progress() == false, "세이브 파일이 없으면 load_progress는 false")
	check(save1.unlocked_lantern == 1 and save1.lanterns.is_empty() and save1.get_record("lantern-1")["hints_used"] == 0, "파일 없음 → 기본값(등불 1, 빈 기록)")

	# 2) 힌트 즉시 저장, 클리어 저장, 새 인스턴스로 복원
	save1.record_hint("lantern-1")
	check(FileAccess.file_exists(TEST_PATH), "힌트 기록 직후 파일 저장")
	save1.record_clear("lantern-1", 3, 930, 15)
	check(save1.last_save_ok, "클리어 기록 저장 성공")
	var raw1 = JSON.parse_string(FileAccess.get_file_as_string(TEST_PATH))
	check(typeof(raw1) == TYPE_DICTIONARY and int(raw1.get("version", 0)) == 1, "저장 JSON version=1")
	check(int(raw1.get("unlocked_lantern", 0)) == 2 and raw1.get("lanterns", {}).has("lantern-1"), "저장 JSON에 해금 2·등불 1 기록")
	check(raw1.has("discovered_families"), "저장 JSON에 discovered_families 포함")

	var save2 = new_save()
	check(save2.load_progress() == true, "저장 파일 load 성공")
	var rec1: Dictionary = save2.get_record("lantern-1")
	check(bool(rec1.get("cleared", false)) and int(rec1.get("stars", 0)) == 3, "복원: cleared·stars 3")
	check(int(rec1.get("best_score", 0)) == 930 and int(rec1.get("best_moves_left", 0)) == 15 and int(rec1.get("hints_used", 0)) == 1, "복원: best_score 930·best_moves_left 15·hints_used 1")
	check(save2.unlocked_lantern == 2 and save2.is_unlocked(2) and not save2.is_unlocked(3), "복원: 등불 2까지 해금")
	check(save2.lanterns.has("lantern-1") and not save2.lanterns.has("lantern-2"), "복원: 등불별 기록 분리")

	# 2b) 도감 가족 발견: 처음만 추가·즉시 저장, 중복·빈 키 무시
	check(save2.discover_family("1/2") == true, "도감 가족 첫 발견 → true")
	check(save2.discover_family("1/2") == false, "도감 가족 중복 발견 → false")
	check(save2.discover_family("  ") == false, "빈 가족 키는 추가하지 않음")
	check(save2.discovered_families == ["1/2"], "도감 가족 목록에 1/2 한 번")
	var raw_fam = JSON.parse_string(FileAccess.get_file_as_string(TEST_PATH))
	check(raw_fam.get("discovered_families", []) == ["1/2"], "도감 발견 즉시 JSON 저장")
	var save2b = new_save()
	save2b.load_progress()
	check(save2b.discovered_families == ["1/2"], "도감 가족 재로드 유지")

	# 3) 낮은 기록은 최고 기록을 덮지 않고, 다음 등불 클리어 시 해금 증가
	save2.record_clear("lantern-1", 1, 100, 2)
	rec1 = save2.get_record("lantern-1")
	check(int(rec1.get("stars", 0)) == 3 and int(rec1.get("best_score", 0)) == 930 and int(rec1.get("best_moves_left", 0)) == 15, "낮은 클리어는 최고 기록 유지")
	save2.record_clear("lantern-2", 2, 500, 3)
	check(save2.unlocked_lantern == 3 and save2.is_unlocked(3), "등불 2 클리어 → 등불 3 해금")

	# 4) 깨진 JSON 문법 → 기본값 복구 후 다시 저장·복원 가능
	write_text(TEST_PATH, "{ broken json")
	var save3 = new_save()
	check(save3.load_progress() == false, "깨진 JSON 문법 → false")
	check(save3.unlocked_lantern == 1 and save3.lanterns.is_empty(), "깨진 JSON 문법 → 기본값")
	save3.selected_lantern_id = "lantern-1"
	write_text(TEST_PATH, "{\"version\": 1, \"unlocked_lantern\": 3, \"lanterns\": {}, \"discovered_families\": []}")
	save3.load_progress()
	check(save3.selected_lantern_id == "", "load 시 이전 선택 초기화")
	check(save2.save_progress() and save3.load_progress(), "손상 후 정상 세이브로 다시 복원")

	# 5) 문법은 맞지만 필드가 잘못된 경우 → 필드별 복구·경고
	write_text(TEST_PATH, JSON.stringify({
		"version": 1,
		"unlocked_lantern": 99,
		"lanterns": {
			"lantern-1": {"cleared": "yes", "stars": 9, "best_score": -50, "best_moves_left": "abc", "hints_used": 2.0},
			"lantern-2": "not a dict",
		},
		"discovered_families": ["1/2", "1/2", 5, "", "1/4"],
	}))
	var save4 = new_save()
	check(save4.load_progress() == true, "잘못된 필드는 경고 후 복구하며 load 성공")
	var rec4: Dictionary = save4.get_record("lantern-1")
	check(save4.unlocked_lantern == 6, "unlocked_lantern 99 → 6으로 보정")
	check(not bool(rec4.get("cleared", true)) and int(rec4.get("stars", 0)) == 3, "cleared 문자열 → false, stars 9 → 3")
	check(int(rec4.get("best_score", -1)) == 0 and int(rec4.get("best_moves_left", -1)) == 0 and int(rec4.get("hints_used", 0)) == 2, "음수·문자열 → 0, hints 2.0 → 2")
	check(not save4.lanterns.has("lantern-2"), "기록이 객체가 아닌 등불은 건너뜀")
	check(save4.discovered_families == ["1/2", "1/4"], "도감 가족: 문자열만 중복 제거")

	# 6) 지원하지 않는 버전 → 기본값
	write_text(TEST_PATH, JSON.stringify({"version": 999, "unlocked_lantern": 5, "lanterns": {}}))
	var save5 = new_save()
	check(save5.load_progress() == false and save5.unlocked_lantern == 1, "지원하지 않는 버전 → 기본값")

	# 7) reset_progress(save_now=false) → 메모리만 초기화, 파일 유지
	save2.reset_progress(false)
	check(save2.unlocked_lantern == 1 and save2.lanterns.is_empty() and FileAccess.file_exists(TEST_PATH), "reset_progress(false)는 메모리만 초기화")
	save2.reset_progress(true)
	var raw_reset = JSON.parse_string(FileAccess.get_file_as_string(TEST_PATH))
	check(int(raw_reset.get("unlocked_lantern", 0)) == 1 and raw_reset.get("lanterns", {}).is_empty(), "reset_progress(true)는 빈 세이브 저장")

	if FileAccess.file_exists(TEST_PATH):
		DirAccess.remove_absolute(abs_path)
	for s in [save1, save2, save2b, save3, save4, save5]:
		s.free()
	print("passed=%d failed=%d" % [passed, failed])
	quit(1 if failed > 0 else 0)
