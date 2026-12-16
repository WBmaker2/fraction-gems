# scripts/match_rules.gd — 매치 탐지·등치 에너지·유효 이동·보드 생성 순수 함수 (보드 UI와 분리)
class_name MatchRules

const MIN_MATCH := 3
const MAX_GENERATE_ATTEMPTS := 500

# board: Array of columns — board[x][y] = {"num": int, "den": int} 또는 null
# 반환: Array[Array[Vector2i]] — 제거할 좌표 그룹들 (가로·세로 연결 요소, 중복 제거)

static func find_match_groups(board: Array) -> Array:
	var cols := board.size()
	var rows := 0 if cols == 0 else (board[0] as Array).size()
	if cols == 0 or rows == 0:
		return []
	var matched := {}
	# 가로 연속 구간 (3개 이상, 모든 원소가 Frac.eq)
	for y in rows:
		var x := 0
		while x < cols:
			var first = board[x][y]
			if first == null:
				x += 1
				continue
			var run_end := x + 1
			while run_end < cols:
				var nxt = board[run_end][y]
				if nxt == null or not Frac.eq(first.num, first.den, nxt.num, nxt.den):
					break
				run_end += 1
			if run_end - x >= MIN_MATCH:
				for rx in range(x, run_end):
					matched[Vector2i(rx, y)] = true
			x = run_end
	# 세로 연속 구간 (3개 이상, 모든 원소가 Frac.eq)
	for x in cols:
		var y := 0
		while y < rows:
			var first = board[x][y]
			if first == null:
				y += 1
				continue
			var run_end := y + 1
			while run_end < rows:
				var nxt = board[x][run_end]
				if nxt == null or not Frac.eq(first.num, first.den, nxt.num, nxt.den):
					break
				run_end += 1
			if run_end - y >= MIN_MATCH:
				for ry in range(y, run_end):
					matched[Vector2i(x, ry)] = true
			y = run_end
	if matched.is_empty():
		return []
	return _connected_groups(matched, cols, rows)

static func _connected_groups(matched: Dictionary, cols: int, rows: int) -> Array:
	var visited := {}
	var groups: Array = []
	var dirs := [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]
	for y in rows:
		for x in cols:
			var start := Vector2i(x, y)
			if not matched.has(start) or visited.has(start):
				continue
			var queue: Array = [start]
			visited[start] = true
			var cells: Array = []
			var head := 0
			while head < queue.size():
				var cur: Vector2i = queue[head]
				head += 1
				cells.append(cur)
				for d in dirs:
					var nb: Vector2i = cur + d
					if nb.x < 0 or nb.x >= cols or nb.y < 0 or nb.y >= rows:
						continue
					if matched.has(nb) and not visited.has(nb):
						visited[nb] = true
						queue.append(nb)
			cells.sort_custom(func(a, b):
				if a.y == b.y:
					return a.x < b.x
				return a.y < b.y
			)
			groups.append(cells)
	return groups

# groups: Array[Array[Vector2i]], board: Array of columns, chain: 1부터 시작하는 연쇄 배율
# energy_enabled=false(자동 연쇄 물결)이면 혼합 그룹 수만 세고 에너지·삼색 보너스는 0, 점수만 계산한다.
# 반환: {"energy": int, "bonus": int, "score": int, "mixed_groups": int, "same_only_groups": int}
static func score_groups(groups: Array, board: Array, chain: int = 1, energy_enabled: bool = true) -> Dictionary:
	var energy := 0
	var bonus := 0
	var score := 0
	var mixed := 0
	var same_only := 0
	var safe_chain := maxi(chain, 1)
	for group in groups:
		var dens := {}
		var seen := {}
		var count := 0
		for pos in group:
			var p: Vector2i = pos
			if seen.has(p):
				continue
			if p.x < 0 or p.x >= board.size() or p.y < 0 or p.y >= (board[p.x] as Array).size():
				continue
			var tile = board[p.x][p.y]
			if tile == null:
				continue
			seen[p] = true
			count += 1
			dens[int(tile.den)] = true
		if count == 0:
			continue
		var tiles_score: int = count * 10 * safe_chain
		if dens.size() >= 2:
			mixed += 1
			tiles_score += 20
			if energy_enabled:
				energy += count
				if dens.size() >= 3:
					bonus += 2
		else:
			same_only += 1
		score += tiles_score
	return {
		"energy": energy + bonus,
		"bonus": bonus,
		"score": score,
		"mixed_groups": mixed,
		"same_only_groups": same_only,
	}

# 그룹들 중 분모가 2종 이상 섞인 등치 그룹의 기약분수 가족 키(중복 제거, 등장 순).
# 같은 분모만 이은 그룹은 등치 가족 발견으로 세지 않는다.
static func families_in_groups(groups: Array, board: Array) -> Array:
	var found: Array = []
	for group in groups:
		var by_family := {}
		for pos in group:
			var p: Vector2i = pos
			if p.x < 0 or p.x >= board.size() or p.y < 0 or p.y >= (board[p.x] as Array).size():
				continue
			var tile = board[p.x][p.y]
			if tile == null:
				continue
			var key := Frac.family_key(int(tile.num), int(tile.den))
			if not by_family.has(key):
				by_family[key] = {}
			by_family[key][int(tile.den)] = true
		for key in by_family.keys():
			if (by_family[key] as Dictionary).size() >= 2 and not found.has(key):
				found.append(key)
	return found

# 스왑하면 매치가 생기는 인접 쌍 목록. 입력 board는 변경하지 않음.
# 반환: Array of [Vector2i, Vector2i] — [왼쪽/위, 오른쪽/아래]
static func find_valid_moves(board: Array) -> Array:
	var cols := board.size()
	var rows := 0 if cols == 0 else (board[0] as Array).size()
	var moves: Array = []
	if cols == 0 or rows == 0:
		return moves
	for x in cols:
		for y in rows:
			var a := Vector2i(x, y)
			var tile_a = board[x][y]
			if tile_a == null:
				continue
			for d in [Vector2i(1, 0), Vector2i(0, 1)]:
				var b: Vector2i = a + d
				if b.x >= cols or b.y >= rows:
					continue
				var tile_b = board[b.x][b.y]
				if tile_b == null:
					continue
				# 같은 값끼리 바꾸면 보드가 그대로이므로 새 매치가 생길 수 없다
				if Frac.eq(tile_a.num, tile_a.den, tile_b.num, tile_b.den):
					continue
				var trial := _copy_board(board)
				trial[x][y] = tile_b
				trial[b.x][b.y] = tile_a
				if not find_match_groups(trial).is_empty():
					moves.append([a, b])
	return moves

static func _copy_board(board: Array) -> Array:
	var out: Array = []
	for col in board:
		out.append((col as Array).duplicate())
	return out

# tiles: Array of {"num": int, "den": int, "weight": number(선택)}
# 초기 3연속 없음 + find_valid_moves(board) 비어 있지 않음을 보장. 같은 seed → 같은 보드.
static func generate_board(cols: int, rows: int, tiles: Array, rng_seed: int) -> Array:
	if cols <= 0 or rows <= 0:
		return []
	var pool: Array = []
	var total_weight := 0.0
	for t in tiles:
		var w := float(t.get("weight", 1))
		if w <= 0.0:
			continue
		pool.append({"num": int(t.num), "den": int(t.den), "weight": w})
		total_weight += w
	if pool.is_empty():
		for t in tiles:
			pool.append({"num": int(t.num), "den": int(t.den), "weight": 1.0})
			total_weight += 1.0
	if pool.is_empty():
		return []
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed
	for _attempt in MAX_GENERATE_ATTEMPTS:
		var board := _fill_board(cols, rows, pool, total_weight, rng)
		if board.is_empty():
			continue
		if find_match_groups(board).is_empty() and not find_valid_moves(board).is_empty():
			return board
	return []

static func _fill_board(cols: int, rows: int, pool: Array, total_weight: float, rng: RandomNumberGenerator) -> Array:
	var board: Array = []
	for x in cols:
		var col: Array = []
		col.resize(rows)
		board.append(col)
	for x in cols:
		for y in rows:
			if not _place_cell(board, x, y, pool, total_weight, rng):
				return []
	return board

static func _place_cell(board: Array, x: int, y: int, pool: Array, total_weight: float, rng: RandomNumberGenerator) -> bool:
	for _try in 80:
		var cand := _weighted_pick(pool, total_weight, rng)
		if not _creates_initial_match(board, x, y, cand):
			board[x][y] = {"num": int(cand.num), "den": int(cand.den)}
			return true
	# 후보가 계속 막히면 허용되는 값만 모아 가중 선택
	var allowed: Array = []
	var allowed_weight := 0.0
	for entry in pool:
		if not _creates_initial_match(board, x, y, entry):
			allowed.append(entry)
			allowed_weight += float(entry.weight)
	if allowed.is_empty():
		return false
	var pick := _weighted_pick(allowed, allowed_weight, rng)
	board[x][y] = {"num": int(pick.num), "den": int(pick.den)}
	return true

static func _creates_initial_match(board: Array, x: int, y: int, cand: Dictionary) -> bool:
	if x >= 2:
		var l1 = board[x - 1][y]
		var l2 = board[x - 2][y]
		if l1 != null and l2 != null \
				and Frac.eq(cand.num, cand.den, l1.num, l1.den) \
				and Frac.eq(cand.num, cand.den, l2.num, l2.den):
			return true
	if y >= 2:
		var u1 = board[x][y - 1]
		var u2 = board[x][y - 2]
		if u1 != null and u2 != null \
				and Frac.eq(cand.num, cand.den, u1.num, u1.den) \
				and Frac.eq(cand.num, cand.den, u2.num, u2.den):
			return true
	return false

# 별 1~3개: 목표 달성 1★ / 남은 이동 2+ 또는 목표+4 2★ / 남은 이동 4+ 또는 목표+8 3★
static func stars_for(energy: int, goal: int, moves_left: int) -> int:
	if energy < goal:
		return 0
	if moves_left >= 4 or energy >= goal + 8:
		return 3
	if moves_left >= 2 or energy >= goal + 4:
		return 2
	return 1

static func _weighted_pick(pool: Array, total_weight: float, rng: RandomNumberGenerator) -> Dictionary:
	var r := rng.randf() * total_weight
	var acc := 0.0
	for entry in pool:
		acc += float(entry.weight)
		if r <= acc:
			return entry
	return pool[pool.size() - 1]
