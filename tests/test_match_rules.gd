# tests/test_match_rules.gd — MatchRules 순수 함수 헤드리스 테스트 (SceneTree 스크립트)
extends SceneTree

var passed := 0
var failed := 0

func check(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		push_error("FAIL: " + msg)

func tile(num: int, den: int) -> Dictionary:
	return {"num": num, "den": den}

# rows[y][x] 형태의 2차원 배열을 board[x][y] 형태로 변환 (null 허용)
func board_from_rows(rows: Array) -> Array:
	var board: Array = []
	if rows.is_empty():
		return board
	var cols: int = (rows[0] as Array).size()
	for x in cols:
		var col: Array = []
		for y in rows.size():
			col.append(rows[y][x])
		board.append(col)
	return board

func row(values: Array) -> Array:
	return board_from_rows([values])

func has_move(moves: Array, a: Vector2i, b: Vector2i) -> bool:
	for m in moves:
		if (m[0] == a and m[1] == b) or (m[0] == b and m[1] == a):
			return true
	return false

func _init() -> void:
	# 1) 매치 탐지
	var g_h = MatchRules.find_match_groups(row([tile(1, 2), tile(2, 4), tile(3, 6)]))
	check(g_h.size() == 1 and g_h[0].size() == 3, "가로 3: 1/2, 2/4, 3/6 은 한 그룹 3칸")
	var g_bad = MatchRules.find_match_groups(row([tile(1, 2), tile(1, 3), tile(1, 4)]))
	check(g_bad.is_empty(), "비동치 가로 3: 1/2, 1/3, 1/4 은 매치 없음")
	var g_v = MatchRules.find_match_groups(board_from_rows([[tile(1, 2)], [tile(2, 4)], [tile(3, 6)]]))
	check(g_v.size() == 1 and g_v[0].size() == 3, "세로 3: 1/2, 2/4, 3/6 은 한 그룹 3칸")
	var g_4 = MatchRules.find_match_groups(row([tile(1, 2), tile(2, 4), tile(3, 6), tile(4, 8)]))
	check(g_4.size() == 1 and g_4[0].size() == 4, "가로 4연속: 한 그룹 4칸")

	# L자 교차: 가로 3 + 세로 3, 중심 1칸 공유 → 중복 제거 후 5칸 한 그룹
	var y_tile := tile(1, 4)
	var cross := board_from_rows([
		[y_tile, tile(1, 2), y_tile],
		[tile(2, 4), tile(3, 6), tile(4, 8)],
		[y_tile, tile(1, 2), y_tile],
	])
	var g_cross = MatchRules.find_match_groups(cross)
	check(g_cross.size() == 1 and g_cross[0].size() == 5, "L자 교차: 중복 제거 후 한 그룹 5칸")

	# 서로 떨어진 두 줄은 두 그룹 (중간 행이 연결을 끊음)
	var two := board_from_rows([
		[tile(1, 2), tile(2, 4), tile(3, 6), tile(1, 4)],
		[tile(1, 4), tile(3, 4), tile(1, 4), tile(3, 4)],
		[tile(1, 4), tile(1, 4), tile(1, 4), tile(3, 4)],
		[tile(3, 4), tile(1, 2), tile(3, 4), tile(1, 2)],
	])
	var g_two = MatchRules.find_match_groups(two)
	check(g_two.size() == 2, "떨어진 두 매치 줄은 두 그룹")

	# 2) score_groups
	var b_same := row([tile(1, 2), tile(1, 2), tile(1, 2)])
	var s_same = MatchRules.score_groups(MatchRules.find_match_groups(b_same), b_same, 1)
	check(s_same.energy == 0 and s_same.bonus == 0 and s_same.mixed_groups == 0 and s_same.same_only_groups == 1, "같은 분모 3개 → energy 0, same_only 1")
	check(s_same.score == 30, "같은 분모 3개 → 점수 30")

	# 두 분모 혼합 3개: 1/2(분모 2), 2/4(분모 4), 1/2(분모 2) → 보너스 없음
	var b_mix := row([tile(1, 2), tile(2, 4), tile(1, 2)])
	var s_mix = MatchRules.score_groups(MatchRules.find_match_groups(b_mix), b_mix, 1)
	check(s_mix.energy == 3 and s_mix.bonus == 0 and s_mix.mixed_groups == 1 and s_mix.same_only_groups == 0, "두 분모 혼합 3개(1/2,2/4,1/2) → energy 3, bonus 0, mixed 1")
	check(s_mix.score == 50, "두 분모 혼합 3개 → 점수 50 (30 + 20)")

	# 세 분모 혼합 3개: 1/2, 2/4, 3/6 → 삼색 등치 보너스 +2
	var b_three := row([tile(1, 2), tile(2, 4), tile(3, 6)])
	var s_three = MatchRules.score_groups(MatchRules.find_match_groups(b_three), b_three, 1)
	check(s_three.energy == 5 and s_three.bonus == 2 and s_three.mixed_groups == 1, "삼색 3개(1/2,2/4,3/6) → energy 3+2=5, bonus 2")
	check(s_three.score == 50, "삼색 3개 → 점수 50 (30 + 20)")

	var b_tri := row([tile(1, 2), tile(2, 4), tile(3, 6), tile(4, 8)])
	var s_tri = MatchRules.score_groups(MatchRules.find_match_groups(b_tri), b_tri, 1)
	check(s_tri.energy == 6 and s_tri.bonus == 2 and s_tri.mixed_groups == 1, "삼색 4개 → energy 4+2=6, bonus 2")
	check(s_tri.score == 60, "삼색 4개 → 점수 60")

	var s_chain = MatchRules.score_groups(MatchRules.find_match_groups(b_mix), b_mix, 2, false)
	check(s_chain.energy == 0 and s_chain.bonus == 0 and s_chain.mixed_groups == 1 and s_chain.score == 80, "자동 연쇄(2물결) → 에너지 0·보너스 0, 점수만 80")
	var s_chain_tri = MatchRules.score_groups(MatchRules.find_match_groups(b_three), b_three, 2, false)
	check(s_chain_tri.energy == 0 and s_chain_tri.bonus == 0 and s_chain_tri.mixed_groups == 1 and s_chain_tri.score == 80, "자동 연쇄 삼색 그룹 → 삼색 보너스 에너지도 0, 점수만 80")
	var s_first = MatchRules.score_groups(MatchRules.find_match_groups(b_three), b_three, 1, true)
	check(s_first.energy == 5 and s_first.bonus == 2, "첫 물결 삼색 3개 → 에너지 5(3+2), 보너스 2")

	# 한 물결에 같은 분모 그룹 + 혼합 그룹이 함께 있을 때
	var b_both := board_from_rows([
		[tile(1, 4), tile(1, 4), tile(1, 4), tile(3, 4)],
		[tile(3, 4), tile(1, 4), tile(3, 4), tile(1, 4)],
		[tile(3, 4), tile(1, 2), tile(2, 4), tile(1, 2)],
	])
	var s_both = MatchRules.score_groups(MatchRules.find_match_groups(b_both), b_both, 1)
	check(s_both.energy == 3 and s_both.mixed_groups == 1 and s_both.same_only_groups == 1 and s_both.score == 80, "같은 분모 + 혼합 그룹 동시 → energy 3, mixed 1, same_only 1, score 80")

	# 2b) families_in_groups: 분모가 2종 이상 섞인 등치 그룹만 가족 키로
	check(MatchRules.families_in_groups(MatchRules.find_match_groups(b_mix), b_mix) == ["1/2"], "families_in_groups: 1/2,2/4,1/2 → 1/2 가족")
	check(MatchRules.families_in_groups(MatchRules.find_match_groups(b_same), b_same).is_empty(), "families_in_groups: 같은 분모 1/4만 → 발견 없음")
	var b_four := row([tile(1, 2), tile(2, 4), tile(3, 6), tile(4, 8)])
	check(MatchRules.families_in_groups(MatchRules.find_match_groups(b_four), b_four) == ["1/2"], "families_in_groups: 1/2 네 표현 → 한 가족")
	var b_keys := board_from_rows([
		[tile(1, 2), tile(2, 4), tile(1, 2)],
		[tile(1, 4), tile(1, 4), tile(1, 4)],
		[tile(3, 4), tile(6, 8), tile(9, 12)],
		[tile(3, 6), tile(4, 8), tile(2, 4)],
	])
	var key_groups := [
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)],
		[Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
		[Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2)],
		[Vector2i(0, 3), Vector2i(1, 3), Vector2i(2, 3)],
	]
	check(MatchRules.families_in_groups(key_groups, b_keys) == ["1/2", "3/4"], "families_in_groups: 여러 가족은 등장 순 중복 제거, 같은 분모 그룹 제외")
	var merged_board := board_from_rows([
		[tile(1, 2), tile(2, 4), tile(1, 2)],
		[tile(3, 4), tile(6, 8), tile(3, 4)],
	])
	var merged_groups = MatchRules.find_match_groups(merged_board)
	check(merged_groups.size() == 1 and MatchRules.families_in_groups(merged_groups, merged_board) == ["1/2", "3/4"], "families_in_groups: 인접해 합쳐진 그룹도 가족별로 판정")

	# 3) find_valid_moves: 스왑해야만 매치가 생기는 보드
	var x2 := tile(1, 2)
	var w := tile(1, 3)
	var z := tile(1, 4)
	var v := tile(3, 4)
	var move_board := board_from_rows([
		[x2, x2, w, v],
		[w, z, x2, w],
		[z, w, w, x2],
		[x2, z, z, w],
	])
	check(MatchRules.find_match_groups(move_board).is_empty(), "유효 이동 테스트 보드: 초기 매치 없음")
	var moves = MatchRules.find_valid_moves(move_board)
	check(not moves.is_empty(), "유효 이동 테스트 보드: 유효 이동이 하나 이상 있음")
	check(has_move(moves, Vector2i(2, 0), Vector2i(2, 1)), "유효 이동 테스트 보드: (2,0)↔(2,1) 스왑이 포함됨")

	# 4) generate_board: 200개 시드 불변식 (7×7, 더미 4종)
	var pool := [
		{"num": 1, "den": 2, "weight": 1},
		{"num": 2, "den": 4, "weight": 1},
		{"num": 1, "den": 4, "weight": 1},
		{"num": 3, "den": 4, "weight": 1},
	]
	var seeds_ok := 0
	var no_initial_match := 0
	var has_valid := 0
	for s in 200:
		var b = MatchRules.generate_board(7, 7, pool, 1000 + s)
		if b.size() == 7 and (b[0] as Array).size() == 7:
			seeds_ok += 1
		if MatchRules.find_match_groups(b).is_empty():
			no_initial_match += 1
		if not MatchRules.find_valid_moves(b).is_empty():
			has_valid += 1
	check(seeds_ok == 200, "generate_board 200시드: 모두 7×7")
	check(no_initial_match == 200, "generate_board 200시드: 초기 3연속 없음")
	check(has_valid == 200, "generate_board 200시드: find_valid_moves 비어 있지 않음")

	# 5) stars_for 경계값
	check(MatchRules.stars_for(7, 8, 10) == 0, "stars_for: 목표 미달 → 0★")
	check(MatchRules.stars_for(8, 8, 1) == 1, "stars_for: 막 달성, 남은 이동 1 → 1★")
	check(MatchRules.stars_for(8, 8, 2) == 2, "stars_for: 남은 이동 2 → 2★")
	check(MatchRules.stars_for(12, 8, 1) == 2, "stars_for: 목표+4, 남은 이동 1 → 2★")
	check(MatchRules.stars_for(8, 8, 4) == 3, "stars_for: 남은 이동 4 → 3★")
	check(MatchRules.stars_for(16, 8, 1) == 3, "stars_for: 목표+8, 남은 이동 1 → 3★")

	print("passed=%d failed=%d" % [passed, failed])
	quit(1 if failed > 0 else 0)
