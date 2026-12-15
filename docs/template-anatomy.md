# 템플릿 해부 노트 — Phase 2 Step 2.1

> 대상: `fraction-gems/scenes/main.tscn`, `scripts/main.gd`(231줄), `scripts/tile.gd`(58줄), `scripts/audio.gd`, `scripts/particles.gd`
> 목적: 분수 게임으로 개조하기 전에 Kenney Match-3 템플릿의 구조와 “어디를 고칠지”를 찾아 둔다. 이 단계에서는 게임 코드를 바꾸지 않는다.

## 한눈에 요약

1. 보드는 노드 트리가 아니라 **`Main.grid[x][y]` 2차원 배열**에 타일 노드 참조를 담아 관리한다. (`x` = 열, `y` = 행)
2. 타일 하나는 `scenes/tile.tscn` 인스턴스(`Area2D` + `Sprite2D` + `CollisionShape2D`)이고, 현재 값 구분은 **`type: String`** 하나뿐이다. → 분수 게임에서는 `num`, `den`으로 바꿔야 한다.
3. 개조 지점은 `scripts/main.gd`의 **타일 생성(`setup_grid_array`·`spawn_at`)**, **매치 탐지(`find_matches`)**, **제거·연쇄(`process_board_state`)**, **스왑(`handle_swap_logic`·`swap_pieces`)**이다. 낙하(`collapse_columns`)와 보충(`refill_board`) 뼈대는 그대로 재사용할 수 있다.

---

## 1. 장면 구조 (`scenes/main.tscn`)

| 노드 | 타입 | 스크립트/리소스 | 역할 |
| --- | --- | --- | --- |
| `Main` | `Node2D` | `scripts/main.gd` | 게임 전체 조율. `width=8`, `height=8`, `offset=68`, `tile_scene`, `sparkles_scene`, `textures` 5종, 커서 2종을 export |
| └ `Background` | `TextureRect` | `sprites/backgrounds/background.png` | 1280×720 배경 |
| └ `Board` | `Node2D` | 없음 | 타일·스파클 인스턴스가 붙는 그릇. `@onready var container = $Board` |

### 런타임 상태 변수 (`main.gd` 21~26줄)

| 변수 | 의미 |
| --- | --- |
| `grid` | `grid[x][y]` = 타일 노드 또는 `null`. **세로가 아니라 `[열][행]` 순서** |
| `first_touch` | 첫 번째로 누른 타일 좌표 (`Vector2i(-1,-1)`이면 없음) |
| `is_swapping` | 스왑·해소 애니메이션 중이면 `true` → 입력 잠금 |
| `combo_count` | 현재 해소 물결(연쇄) 횟수. 점수 계산에는 아직 쓰이지 않음 |

### 타일 장면 (`scenes/tile.tscn`)

- 루트 `Area2D` (`scale = 0.5`) + `tile.gd`
- 자식 `Sprite2D` (기본 `tile-godot.png`)
- 자식 `CollisionShape2D` — `RectangleShape2D(128×128)` → 0.5배 스케일이라 실제 클릭 영역 약 64px
- 시그널 연결: `mouse_entered → _on_mouse_entered`, `mouse_exited → _on_mouse_exited`
- 보드 간격 `offset = 68px`라 타일이 64px + 여백 4px로 촘촘히 배치됨

### 그 밖의 장면·자동 로드

- `scenes/sparkles.tscn` — `GPUParticles2D` 원샷. `particles.gd`가 `_ready`에서 `emitting = true`, 수명이 끝나면 `queue_free()`
- `scripts/audio.gd` — 템플릿 기본 자동 로드 `Audio`. 12개 `AudioStreamPlayer` 풀, `Audio.play(path, allow_overlap, pitch, volume)`
- 템플릿에는 **점수 변수·점수 함수·HUD·버튼·카메라가 없다.** 모두 이번 프로젝트에서 새로 만든다.

---

## 2. 타일 표현 (`scripts/tile.gd`, 58줄)

| 함수 | 줄 | 하는 일 |
| --- | ---: | --- |
| `_on_mouse_entered` / `_on_mouse_exited` | 10 / 18 | 마우스를 올리면 Sprite2D를 1.1배·밝게, 벗어나면 원래대로 |
| `set_tile_type(id: String, texture: Texture2D)` | 26 | `type = id`, `$Sprite2D.texture = texture` — 현재 타일의 유일한 값 식별자 |
| `_input_event` | 33 | 왼쪽 마우스 **누름** 이벤트가 오면 `tile_pressed.emit(grid_position)` |
| `move_to(target_position, play_sound = true)` | 41 | 0.3초 동안 위치를 옮기는 Tween + Sprite2D 스쿼시·스트레치, 도착 시 착지음 |
| `_on_move_finished` | 55 | `Audio.play(tile-land.ogg, ...)` |

### 개조 지점 (2.2)

- `type: String` → **`num: int`, `den: int`** (그리고 `family_key`는 `Frac.family_key`로 계산)
- `set_tile_type` → `setup_fraction(num, den)` 같은 함수로 교체. 그림은 Phase 2.2에서는 임시로 숫자 라벨/도형, Phase 3.1에서 분모별 색·모양 + 큰 분수 숫자로 마무리
- `grid_position`, `move_to`, 호버·클릭 신호는 그대로 재사용 가능

---

## 3. 입력 → 스왑 흐름 (`scripts/main.gd`)

| 함수 | 줄 | 하는 일 |
| --- | ---: | --- |
| `_ready` | 30 | 커서 설정 → `randomize()` → `setup_grid_array()` → `process_board_state()` → `center_grid_on_screen()` → 창 크기 변경 감지 연결 |
| `center_grid_on_screen` | 45 | `Board`를 화면 중앙에 배치 |
| `setup_grid_array` | 51 | `grid[x][y]`를 `null`로 초기화한 뒤 모든 칸에 `spawn_at(x, y)` |
| `spawn_at(x, y)` | 67 | `tile_scene` 인스턴스 생성 → 랜덤 텍스처 선택 → `Board`에 추가 → `set_tile_type(str(랜덤), 텍스처)` → `tile_pressed` 연결 → `grid_position`·`position` 지정 → `grid[x][y]`에 저장 |
| `_on_tile_pressed(grid_position)` | 83 | `is_swapping`이 아니면 `first_touch`에 저장하고 닫힌 손 커서로 변경 |
| `_input(event)` | 89 | 왼쪽 마우스 **뗌** 이벤트가 오면 마우스의 보드 내부 좌표로 `calculate_swipe()` 호출 |
| `calculate_swipe(final_pos)` | 97 | `first_touch` 타일 중심에서 마우스까지의 벡터를 구해 길이 > 32px이면 가로/세로 중 큰 축으로 이웃 칸 결정 → 범위 안이면 `handle_swap_logic()` + 스왑음 → 커서·`first_touch` 초기화 |
| `handle_swap_logic(pos_a, pos_b)` | 117 | `is_swapping = true` → `swap_pieces()` → 0.3초 대기 → `find_matches().size() > 0`이면 `process_board_state()`, 아니면 `swap_pieces()`로 되돌리고 되돌림음 + 0.3초 대기 후 `is_swapping = false` |
| `swap_pieces(a, b)` | 132 | `grid[a.x][a.y]`와 `grid[b.x][b.y]`를 맞바꾸고 두 타일의 `grid_position` 갱신 + `move_to()` |

### 개조 지점 (2.4~2.5)

- `handle_swap_logic`의 매치 검사(`find_matches().size() > 0`)를 **새 순수 규칙 함수**(`MatchRules.find_match_groups` 등) 호출로 교체
- 유효 스왑일 때 이동 수 차감·점수·에너지 계산을 연결
- 템플릿은 마우스 전용이다. 터치·키보드 입력은 이후 단계에서 추가
- `process_board_state()`는 `await` 없이 호출되고 끝에서 `is_swapping = false`를 직접 관리하는 구조라, 비동기 흐름을 바꿀 때 입력 잠금이 풀리는 시점을 주의

---

## 4. 매치 탐지·제거·낙하·보충

| 역할 | 함수 | 줄 | 현재 구현 | 분수 게임 개조 |
| --- | --- | ---: | --- | --- |
| **매치 탐지** | `find_matches()` | 147~163 | 가로 3칸(`x..x+2`)과 세로 3칸(`y..y+2`) 창을 훑어 `p1.type == p2.type == p3.type`이면 세 타일을 `matched_dict`에 넣고 **중복 제거한 타일 배열**을 반환. 4연속 이상은 겹치는 3칸 창 덕분에 모두 포함됨 | **2.3**: `scripts/match_rules.gd`로 분리. `Frac.eq()`로 값 비교, 좌표 그룹(`Array[Array[Vector2i]]`) 반환. 같은 분모만인지/혼합 분모인지 그룹별 분모 집합으로 판정. 현재는 타일 객체 배열이라 그룹·분모 정보가 없음 |
| **제거·연쇄** | `process_board_state()` | 165~191 | `combo_count = 0`; `matches = find_matches()`; `while matches.size() > 0`: `combo_count += 1` → 매치음 → 각 타일 위치에 `sparkles_scene` 생성, `grid[pos] = null`, 0.2초 스케일 아웃 후 `queue_free` → 0.3초 대기 → `collapse_columns()` → `refill_board()` → `matches = find_matches()` 재검사. 루프 종료 후 `is_swapping = false` | **2.4~2.5**: 루프 뼈대 유지. 제거 직전에 그룹별 점수·에너지 계산 호출, `combo_count`를 연쇄 배율로 사용. Phase 3~4에서 `+10`, 에너지, Spark·Label Up·Juice 연결 |
| **낙하** | `collapse_columns()` | 193~205 | 각 열 `x`마다 아래(`height-1`)에서 위로 올라가며 빈칸이면 그 위에서 가장 가까운 타일을 끌어내림. `grid_position` 갱신 + `move_to()` → 0.3초 대기 | **그대로 재사용 가능** |
| **보충** | `refill_board()` | 207~215 | 모든 빈칸에 `spawn_at(x, y)` 후 `position.y -= offset * 2`로 위로 올려 두고 `move_to()` → 0.3초 대기 | **그대로 재사용하되**, `spawn_at`이 스테이지 타일 풀에서 분수 타일을 만들도록 바꿔야 함 |
| **초기 채우기** | `setup_grid_array()` / `spawn_at()` | 51~79 | 8×8 전체에 5종 텍스처를 균등 랜덤 배치. 초기 3연속 방지·유효 이동 보장·시드 고정 없음 | **2.2**: 임시 분수 4종으로 교체. **2.3~2.4**: `generate_board(cols, rows, tiles, seed)`로 3연속 없음 + 유효 이동 존재 보장 |
| **좌표 유틸** | `grid_to_pixel()` / `is_within_grid()` | 219~225 | `Vector2(offset * col, offset * row)`, 범위 검사 | 그대로 재사용 |

### 데이터 흐름 한 줄 요약

```
마우스 누름(tile _input_event) → first_touch
  → 마우스 뗌(main _input) → calculate_swipe()
  → handle_swap_logic() → swap_pieces()
      → find_matches() [현재] / MatchRules [2.3 이후]
          ├─ 없음: 원위치 + is_swapping = false (이동 미차감)
          └─ 있음: process_board_state()
                    → 타일 제거 + sparkles
                    → collapse_columns() → refill_board()
                    → 다시 find_matches() … 연쇄 반복
                    → is_swapping = false
```

---

## 5. 헷갈리기 쉬운 점

- **`grid[x][y]` 순서**: `grid[열][행]`이다. `for x in width: for y in height` 순서로 도는 곳이 많으니 `Vector2i(x, y)`와 혼동하지 않는다.
- **`find_matches()`는 그룹을 주지 않는다**: 중복 제거된 타일 목록만 준다. 등치 에너지 규칙(분모 2종 이상 → 타일 수만큼 +1, 3종 이상 → +2)을 계산하려면 “줄/연결 요소별 그룹”이 필요하므로 2.3에서 새로 설계한다.
- **타일은 제거 즉시 `grid`에서 `null`이 된다**: 스케일 아웃 Tween이 끝나기 전에 이미 `grid[pos] = null`로 바뀐다. 낙하·보충은 0.3초 뒤에 시작한다.
- **시드 고정이 아직 없다**: `spawn_at`이 `randi_range()`로 매번 새 보드를 만든다. 데이터의 `seed`를 쓰려면 `RandomNumberGenerator`를 따로 만들어야 한다.
- **점수·이동 수·에너지·승패가 아직 없다**: `combo_count`만 있고 점수 변수는 없다. 2.5에서 추가한다.
- **입력 잠금은 `is_swapping` 하나뿐**: 해소·낙하·보충 중에는 새 스왑을 막는다. `process_board_state()`가 끝날 때 `is_swapping = false`를 확실히 실행하도록 유지해야 한다.
- **초기 보드도 `process_board_state()`를 호출한다**: `_ready`에서 초기 3연속이 있으면 자동으로 터진다. 2.3의 보드 생성기가 “초기 3연속 없음”을 보장하게 되면 이 호출은 사실상 아무 일도 하지 않게 된다.

---

## 6. Phase 2 개조 지도

| Step | 손댈 곳 | 할 일 |
| --- | --- | --- |
| 2.2 | `tile.gd`, `main.gd`의 `setup_grid_array`·`spawn_at` | 타일 데이터를 `{num, den}`으로 바꾸고, 임시 분수 4종(`1/2, 2/4, 1/4, 3/4`)을 보드에 표시 |
| 2.3 | 새 `scripts/match_rules.gd`, `tests/test_match_rules.gd` | 순수 함수 `find_match_groups`, `score_groups`, `find_valid_moves`, `generate_board` + 테스트 |
| 2.4 | `main.gd` `handle_swap_logic`·`process_board_state`·`spawn_at` | 새 규칙 연결, 유효 스왑만 이동 차감, 연쇄 루프 유지 |
| 2.5 | `main.gd` 상태 변수·HUD | 이동 16·점수·에너지·승리/패배·재시작 |
| 2.6 | `main.gd` / `match_rules.gd` | 막힌 보드 검사 `find_valid_moves` + 자동 셔플 |
| 2.7 | (직접 플레이) | 그레이박스 3판 플레이 후 메모 |
