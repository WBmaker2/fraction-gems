# 구현 계획 & 단계별 수업 — 분수 젬 마스터

> **이 문서는 "새 프로젝트 세션"에서 선생님처럼 한 단계씩 진행하기 위한 교재이자 계획표입니다.**
> 작성일: 2026-12-15 · 상태: **Phase 0/1 설계 완료, 구현 전** · 기준: Godot 4.8 / GDScript / GL Compatibility 웹

---

## 0. 새 세션에서 이 문서를 쓰는 방법

### 0.1 새 세션 시작 프롬프트 (복사해서 붙여넣기)

```
/Volumes/ External Drive 256G/Dev2/godot/fraction-gems 프로젝트를 시작하자.
README.md와 docs/의 문서들(intake, design-brief, learning-loop-contract, level-plan,
technical-design, asset-guide, implementation-plan)을 먼저 읽어 줘.

이번 세션에서는 Phase 0부터 시작해서 한 번에 한 Step씩만 진행해 줘.
각 Step마다 ① 무엇을 왜 하는지 쉬운 설명 ② 내가 직접 할 일(클릭·명령·코드)과 복사용 코드
③ 실행해서 확인하는 방법 ④ 자주 막히는 곳을 알려 줘.
내가 "됐어"라고 확인하면 다음 Step으로 넘어가 줘. 건너뛰거나 여러 Step을 한꺼번에 하지 마.
```

- 특정 Phase부터 이어서 할 때는 첫 문장만 바꿉니다: "Phase 3 Step 3.4부터 이어서…".
- 한 Step이 끝날 때마다 **실행 결과(확인 방법 통과)**를 먼저 확인하고 다음으로 넘어갑니다.
- 진행 상황은 이 문서 §10의 체크리스트와 프로젝트 `docs/UPDATELOG.md`에 기록합니다.

### 0.2 이 프로젝트에서 배우는 것

| 구분 | 내용 |
| --- | --- |
| 게임 제작 과정 | 설계 → 규칙 테스트 → 그레이박스 → 학습 콘텐츠 → 게임 필/연출 → 프레임/접근성 → 웹 QA·배포 |
| 에셋 사용법 | 템플릿 개조, 플러그인 설치·오토로드, 한 줄 호출로 손맛 입히기, 전환·설정·대화·웹 최적화 도구 |
| 학습 게임 설계 | "학습이 결정을 바꾸게" 만드는 규칙(우회 불가), 실패 피드백, 전이 과제, 퀴즈 게이트 피하기 |

### 0.3 전체 로드맵

| Phase | 이름 | 핵심 산출물 | 예상 시간 | 완료 게이트(다음으로 넘어가는 조건) |
| ---: | --- | --- | ---: | --- |
| 0 | 워밍업: 템플릿에 기본 스택 얹기 | 연습 프로젝트 `match3-lab`(또는 이 프로젝트의 `warmup` 브랜치) | 반나절(2~3h) | Spark·Label Up·Juice·PulseLite가 템플릿 위에서 동작 |
| 1 | 규칙 준비: 분수 비교 + 자동 테스트 | `scripts/frac.gd`, `tests/test_fraction.gd` | 1~2h | 헤드리스 테스트 전부 통과, 프로젝트 4.8 실행 |
| 2 | 그레이박스: 코어 루프 | `board.gd`, `match_rules.gd`, `game.gd`(규칙) | 4~6h | 등치 매치·스왑·연쇄·이동·에너지·승패·2초 재시도가 실제 입력으로 동작 |
| 3 | 학습 규칙·등불 6개·세이브 | `stages.json`, 힌트, 결과, 등불 지도 | 4~6h | 등불 1~6 클리어 가능, Teach/Test/Twist/Transfer·우회 차단 확인 |
| 4 | 손맛·프레젠테이션(에셋 조합) | Spark·Label Up·Juice·전환·루미·타이틀·결과·(특수 보석) | 4~6h | 상업적 느낌 체크 통과, 대표 encounter에 임시 도형 없음 |
| 5 | 프레임·접근성·대화 | 설정, 대화, 크레딧, 접근성 | 3~4h | 키보드+터치, 움직임 줄이기, 한글 텍스트 핏, 크레딧 |
| 6 | 웹 빌드·QA·플레이테스트 | `build/web`, QA 기록, 플레이테스트 결과, (배포) | 3~4h | 웹에서 처음부터 끝까지 플레이, 6가지 테스트 증거 |

**총 예상: 4~5일 (하루 4~6시간 집중 기준).** 각 Phase는 이전 Phase의 게이트를 통과해야 시작합니다.

---

## 1. Phase 0 — 워밍업: 템플릿에 기본 스택 얹어 보기 (반나절)

**목표:** 교육용 규칙을 건드리기 전에, Kenney Match-3 템플릿 위에 필 에셋을 **하나씩** 붙이는 감각을 익힙니다.
**자세한 따라 하기:** [`godot-asset-store/match3-starter-warmup-guide-2026-12-15.md`](../../godot-asset-store/match3-starter-warmup-guide-2026-12-15.md) 를 그대로 따릅니다.
**어디서 하나:** `/Volumes/ External Drive 256G/Dev2/godot/match3-lab/`(연습 전용) 에서 합니다. 이 프로젝트(`fraction-gems/`)는 Phase 1부터 건드립니다. (같은 폴더에서 하고 싶으면 git 브랜치 `warmup`을 쓰고 Phase 1 시작 시 `main`으로 돌아옵니다.)

| Step | 할 일 | 확인 | 배우는 것 |
| --- | --- | --- | --- |
| W0 | 새 폴더, 템플릿 다운로드·압축 해제·Godot 4.8로 열기 | F5로 매치-3가 돌아감 | 템플릿 구조, `project.godot` 유무에 따른 가져오기 |
| W1 | 메인 스크립트에서 매치·점수 처리 함수 찾고 `print("match!")` | 터질 때 콘솔 출력 | "어디에 한 줄을 넣을지" 찾는 법 |
| W2 | Saltmire Spark 설치·On → `Spark.at(타일, "explode")` | 터질 때 반짝 | 플러그인 설치·오토로드·한 줄 호출 |
| W3 | GodotX Label Up 설치 → `GodotxLabelUp.show(...)` | 터진 자리에 `+10` | 플로팅 텍스트·스타일 |
| W4 | Saltmire Juice 설치 → 큰 콤보에만 흔들림·히트스톱·플래시 | 4매치에 "쿵" | 약/강 구분, trauma 기반 연출 |
| W5 | (선택) Saltmire Trail | 날아가는 요소에 잔상 | 과하지 않게 쓰는 법 |
| W6 | PulseLite UI Sounds 설치 → `PulseLiteUI.wire_buttons(self)` / `play("coin_pickup")` | 버튼·보상 소리 | UI 사운드 자동 연결 |
| W7 | 웹 내보내기(스레드 끔) → 브라우저 실행 | 브라우저에서 동작 | 웹 빌드 기본 |
| W8 | before/after 3줄 메모, 크레딧 기록 | `CREDITS.md` | 라이선스·크레딧 |

**Phase 0 게이트:** 워밍업 가이드의 성공 기준 체크리스트 8개 통과. 하나라도 막히면 Phase 1로 넘어가지 않습니다.

---

## 2. Phase 1 — 규칙 준비: 프로젝트 만들기 + 분수 비교 함수 + 자동 테스트 (1~2h)

**배우는 것:** 프로젝트 초기화, 순수 함수(UI와 분리), 테스트 주도 구현, 헤드리스 실행.

### Step 1.1 프로젝트 폴더 준비
1. `fraction-gems/`를 새 Godot 프로젝트로 만듭니다(또는 템플릿 zip 내용을 복사). 렌더러 **Compatibility**, 기준 해상도 1280×720, stretch `canvas_items` + `expand`.
2. `git init` 후 첫 커밋(`docs: 설계 문서`).
3. **확인:** Godot 4.8에서 열리고 F5로 템플릿 보드가 보임. Autoload는 아직 없음.

> Phase 0에서 받은 addons는 아직 넣지 않아도 됩니다. Phase 2~4에서 하나씩 넣습니다.

### Step 1.2 분수 비교 순수 함수 (`scripts/frac.gd`)
왜: 매치 판정의 핵심은 "값이 같은가"입니다. 부동소수(0.3333…)는 오차가 생기므로 **정수 교차곱**을 씁니다. `MatchRules`(규칙)와 보드 UI를 분리하면 테스트가 쉬워집니다.

```gdscript
# scripts/frac.gd
class_name Frac

static func gcd(a: int, b: int) -> int:
    a = abs(a); b = abs(b)
    while b != 0:
        var t := b
        b = a % b
        a = t
    return a if a != 0 else 1

static func eq(a_num: int, a_den: int, b_num: int, b_den: int) -> bool:
    return a_num * b_den == b_num * a_den

static func family_key(num: int, den: int) -> String:
    var g := gcd(num, den)
    return "%d/%d" % [num / g, den / g]

static func label(num: int, den: int) -> String:
    return "%d/%d" % [num, den]
```

### Step 1.3 헤드리스 테스트 (`tests/test_fraction.gd`)
```gdscript
# tests/test_fraction.gd — SceneTree 스크립트
extends SceneTree

var passed := 0
var failed := 0

func check(cond: bool, msg: String) -> void:
    if cond: passed += 1
    else:
        failed += 1
        push_error("FAIL: " + msg)

func _init() -> void:
    check(Frac.eq(1, 2, 2, 4), "1/2 == 2/4")
    check(Frac.eq(3, 4, 9, 12), "3/4 == 9/12")
    check(not Frac.eq(2, 3, 3, 4), "2/3 != 3/4")
    check(Frac.family_key(6, 8) == "3/4", "6/8 simplifies to 3/4")
    check(Frac.gcd(12, 18) == 6, "gcd")
    print("passed=%d failed=%d" % [passed, failed])
    quit(1 if failed > 0 else 0)
```
실행:
```bash
cd "/Volumes/ External Drive 256G/Dev2/godot/fraction-gems"
"/Volumes/ External Drive 256G/Download-Ex/Godot.app/Contents/MacOS/Godot" --headless --path . -s res://tests/test_fraction.gd
```
- **확인:** `passed=5 failed=0` 출력, 종료 코드 0. 일부러 틀린 테스트를 하나 넣어 실패 출력도 봅니다(빨간 오류 확인 후 되돌리기).
- **배우는 것:** 테스트를 먼저 통과시켜 두면 UI를 바꿔도 규칙이 안전합니다.

### Step 1.4 스테이지 데이터 파일 뼈대 (`data/stages.json`)
- [level-plan.md](level-plan.md) §1·§9, [technical-design.md](technical-design.md) §4.3의 스키마로 등불 1 데이터를 먼저 만듭니다.
- **확인:** Godot가 JSON을 오류 없이 읽음(아직 로더 코드는 Phase 3에서).

**Phase 1 게이트:** 테스트 전부 통과 + 프로젝트 4.8 실행 + `data/stages.json` 존재.

---

## 3. Phase 2 — 그레이박스: 코어 루프 (4~6h)

**배우는 것:** 템플릿 해부, 규칙을 UI에서 분리, 보드 알고리즘(매치 탐지·낙하·보충·유효 수), 상태 기계(입력 대기 → 해소 중 → 결과).

> **원칙:** 이 단계에서는 예쁜 아트·파티클·사운드 연출을 넣지 않습니다. 숫자와 도형만으로 **끝까지 플레이 가능**해야 합니다.

| Step | 할 일 | 확인 |
| --- | --- | --- |
| 2.1 | 템플릿 씬·스크립트 읽기: `Main` 노드 구조, 타일 표현, 스왑 함수, 매치 탐지·제거·낙하 함수 위치를 표시 | 표시한 목록이 노트에 정리됨 |
| 2.2 | 보드 데이터를 `{num, den}` 타일로: 4종 더미 분수(`1/2, 2/4, 1/4, 3/4`)로 교체. 숫자 라벨은 Label 또는 `draw_string` | 보드에 분수 4종이 보임 |
| 2.3 | `match_rules.gd`에 순수 함수 `find_matches(board)` 작성: 가로·세로 3+ 연속, **모든 원소가 `Frac.eq`** | 테스트: `1/2,2/4,3/6` 가로 → 매치 / `1/2,1/3,1/4` → 없음 |
| 2.4 | 스왑 → 매치 없으면 원위치(흔들림), 있으면 제거 → 낙하 → 보충 → 연쇄 반복 | 3매치 후 보드가 다시 채워지고 연쇄가 돈다 |
| 2.5 | 이동 수(16), 점수, 에너지 규칙(`score_groups`) 연결, 목표 8 달성 시 승리 / 이동 0 시 패배, R 또는 버튼으로 2초 내 재시작 | 승리·패배·재시작이 실제 입력으로 동작 |
| 2.6 | 막힘 검사(`find_valid_moves`) + 자동 셔플 | 유효 수 없는 보드가 나오면 셔플 |
| 2.7 | 그레이박스 게이트 플레이(본인 3판) + 메모 | 30초 내 첫 결정, 재시도 2초 이내 |

**핵심 함수 시그니처 제안 (`scripts/match_rules.gd`, class_name `MatchRules`):**

```gdscript
# board: Array[Array] — board[x][y] = {"num": int, "den": int} 또는 null
static func find_match_groups(board: Array) -> Array:
    # 반환: Array[Array[Vector2i]] — 제거할 좌표 그룹들 (가로/세로 연결 요소)
    ...

static func score_groups(groups: Array, board: Array, chain: int) -> Dictionary:
    # groups의 좌표에서 board[x][y]의 num/den을 읽어 dens 집합 계산
    # 반환: {"energy": int, "bonus": int, "score": int, "mixed_groups": int, "same_only_groups": int}
    ...

static func find_valid_moves(board: Array) -> Array:
    # 반환: Array of [Vector2i, Vector2i] — 스왑하면 매치가 생기는 인접 쌍
    ...

static func generate_board(cols: int, rows: int, tiles: Array, rng_seed: int) -> Array:
    # 초기 3연속 없음 + find_valid_moves 비어 있지 않음 보장
    ...
```

- **테스트 추가(`tests/test_match_rules.gd`):** 같은 분모 3개 → energy 0 / `1/2,2/4,3/6` → energy 3, mixed 1 / `1/2,2/4,3/6,4/8` → energy 4+2 / 교차(L자) 중복 제거 / 200개 시드 보드 생성 불변식.
- **입력:** 마우스 클릭 2회 + 드래그, 키보드 방향키·Enter. 터치도 같은 경로(InputEventScreenTouch/Drag 또는 마우스 에뮬레이션).
- **자주 막히는 곳:** 템플릿이 타일을 씬 노드로 관리하는지 2D 배열로 관리하는지에 따라 2.2~2.4 접근이 달라짐 → 2.1에서 먼저 확인. 애니메이션 중 입력이 겹치면 `is_resolving` 플래그로 잠금.

**Phase 2 게이트:** 그레이박스가 처음부터 끝까지 플레이 가능, 무효 스왑 미차감·원위치, 실패 시 즉시 재시도, 보드 막힘 자동 해결.

---

## 4. Phase 3 — 학습 규칙·등불 6개·세이브 (4~6h)

**배우는 것:** 데이터 주도 콘텐츠(JSON), 학습 규칙을 게임 규칙으로 구현, 힌트 사다리, 세이브, 등불 지도.

| Step | 할 일 | 확인 |
| --- | --- | --- |
| 3.1 | 보석 그리기 마무리: **분모별 색·모양**(2 파랑 다이아, 3 초록 삼각, 4 빨강 사각, 5 청록 오각, 6 보라 육각, 8 주황 별, 10 분홍 원, 12 금갈색 마름모) + 큰 분수 숫자·가로선. 선택 시 테두리 펄스, 무효 시 흔들림 | 색만 보고 같은 값을 찾을 수 없음(다른 분모 = 다른 모양·색) |
| 3.2 | `score_groups` 확정: 혼합 분모(2종+) 그룹만 에너지, 같은 분모만이면 energy 0·`same_only_groups` 증가, 3종+ 보너스 +2. Label Up 없이도 콘솔·HUD에 `에너지 0 · 점수만` 표시 | 등불 1에서 같은 분수만 이으려 하면 게이지가 안 오름 |
| 3.3 | `stage_data.gd` + `stages.json`에 등불 1~6 입력([level-plan.md](level-plan.md) §1). 보드 크기·이동·목표·타일 가중치·`fail_hint` 로드 | 등불 1~6이 각각 다른 보드·목표로 시작 |
| 3.4 | 등불 지도(`lantern_map.tscn`): 6개 등불 카드(해금·잠금, 별 1~3, 최고 점수). 클리어 시 다음 등불 해금 | 등불 1 클리어 후 등불 2가 열림 |
| 3.5 | 힌트: 6~8초 입력 없음 → `find_valid_moves()` 중 혼합 등치 쌍 1개를 0.8초 반짝. 무효 스왑 2회 연속 또는 2연속 실패 → 가족 힌트 문구. 힌트 사용 횟수 기록 | 손대지 않고 기다리면 반짝 힌트가 뜸 |
| 3.6 | 결과 오버레이: 승리(별 계산 `stars_for`, 점수, 남은 이동) / 패배("등불 에너지 N 부족" + `fail_hint` + 같은 분수만 이은 라인 횟수) + "다시 하기"(기본 포커스)·"등불 지도" | 일부러 지면 원인 문구가 보이고 2초 안에 재시작 |
| 3.7 | 세이브(`save_game.gd`): 등불별 cleared·stars·best_score·best_moves_left·hints_used, unlocked_lantern, discovered_families. 클리어·실패 직후 저장, 재실행 시 복원 | 앱을 껐다 켜도 별·해금이 유지됨 |
| 3.8 | 도감(선택): 등치 가족을 처음 터뜨리면 `discovered_families`에 추가, 등불 지도에 표시 | 처음 만든 가족이 도감에 생김 |

**힌트 사다리(반드시 지킬 것):** ① 첫 시도에는 힌트를 먼저 주지 않는다(10~15초 첫 추천 반짝은 등불 1에서 1회만). ② idle 6~8초 → 유효 스왑 쌍 반짝. ③ 반복 실패 → 등치 가족 이름과 함께 강조. ④ 바텀아웃은 경로를 보여 줄 뿐 자동으로 두지 않는다.

**Phase 3 게이트:** 등불 1~6을 실제로 클리어할 수 있고, 등불 1~2에서 "같은 분수만 매치"로는 절대 목표에 도달하지 못하며, 패배 원인 문구·힌트·세이브가 동작.

---

## 5. Phase 4 — 손맛·프레젠테이션: 에셋 조합 본편 (4~6h)

**배우는 것:** Phase 0에서 익힌 한 줄 호출을 **실제 게임 이벤트에 정확히 연결**하기, 래퍼(`feel.gd`)로 에셋을 한곳에서 관리하기, 타이틀·결과 프레임 만들기.

| Step | 할 일 | 확인 |
| --- | --- | --- |
| 4.1 | addons에 Spark·Label Up·Juice·PulseLite 설치·On. `scripts/feel.gd` 래퍼 작성(게임 코드에서는 `Feel.burst_at(...)`만 호출) | Autoload 목록에 Spark·GodotxLabelUp·Juice·PulseLiteUI |
| 4.2 | Spark 연결: 등치 그룹이 터질 때 타일 위치에 `explode`/`pickup`, 등불 점화 때 `confetti` | 터질 때 반짝, 등불 켤 때 축하 파티클 |
| 4.3 | Label Up 연결: 타일 위 `+10`, 그룹 위 `등치 +3`, 삼색 `삼색 등치 +2!`, 연쇄 `연쇄 ×2`, 무효 `같은 값이 아니야` | 숫자·문구가 터진 자리 위에 뜸 |
| 4.4 | Juice 연결: 4+ 혼합 등치·연쇄 2+·등불 점화에만 흔들림+히트스톱, 작은 매치는 약하게. `reduced_motion`이면 전부 끔 | 4매치에서 "쿵", 일반 매치는 잔잔 |
| 4.5 | 루미 아바타(`lumi.gd`): 보드 옆 캐릭터 — idle(둥둥), think(같이 반짝임/갸웃), cheer(점프+Spark), worry(이동 3 이하). 코드 벡터(폴리곤) 또는 32~48px 스프라이트 | 상태마다 표정·모션이 바뀜 |
| 4.6 | 타이틀(`title.tscn`)·등불 지도·결과 프레임: 제목, "시작" 버튼(펄스, Enter/탭), 등불 지도·설정·크레딧 버튼. `PulseLiteUI.wire_buttons(self)` | 타이틀→지도→게임→결과→다음 등불 흐름이 끊김 없음 |
| 4.7 | 오디오: 템플릿 기본 효과음 위에 gdfxr로 만든 선택·무효·등불 점화음, PulseLite `coin_pickup`/`reward`/`level_up`. (선택) ChiptunePlayer로 BGM 1~2곡 | 소리가 겹치지 않고 음량 균형이 맞음 |
| 4.8 | 전환: `Universal Transition Shader`(ColorRect + 최상위 CanvasLayer, progress Tween) 또는 `Scene Change Transition Effects` 중 **하나만** 골라 지도↔게임 재시작에 적용 | 화면 전환이 부드럽고 전환 중 입력이 막힘 |
| 4.9 | (스트레치) 특수 보석: 4+ 혼합 → 등치 별(십자 제거), 5+ 혼합 → 만능 보석. Trail을 특수 보석에만 | 4혼합에서 별 보석이 생기고 스왑 시 십자 제거 |
| 4.10 | **상업적 느낌 점검**(아래 7가지) + 대표 encounter(등불 1)를 처음부터 끝까지 플레이 | 체크리스트 통과 |

**상업적 느낌 7가지 체크(스크린샷 + 60초 플레이 기준):**
1. 장르를 5초 안에 알아보는가(매치-3 보드·보석·스왑). 2. 아바타(루미)와 세계(등대 작업실)가 화면에 있는가. 3. 타이틀·시작·결과·한 판 더가 있는가. 4. 보석·루미에 idle/선택/스왑/터짐/승리·패배 모션이 있는가. 5. 손맛(파티클·숫자·흔들림·소리)이 같은 순간에 터지는가. 6. 대표 encounter에 임시 사각형·회색 상자가 남아 있지 않은가. 7. 읽기 쉬운가(숫자·글자 크기, 모바일 크기에서도).

**Phase 4 게이트:** 위 7가지 통과 + `feel.gd` 밖에서 플러그인 API를 직접 부르는 곳이 없음.

---

## 6. Phase 5 — 프레임·접근성·대화 (3~4h)

| Step | 할 일 | 확인 |
| --- | --- | --- |
| 5.1 | 설정(`settings.tscn`): Settings Menu Lite로 볼륨·화면 설정. 추가로 **움직임 줄이기** 토글, **글자 크기 3단계**, 음소거 버튼. 저장·복원 | 재실행 후에도 설정 유지, reduced motion에서 흔들림·파티클 꺼짐 |
| 5.2 | 대화(권장): Dialogue Manager 설치·On. 등불 시작(1줄 안내), 승리, 패배, 첫 힌트 대사를 `.dialogue` 파일로. Typewriter Dialogue Blips의 OGG 블립을 타이핑 사운드로 | 등불 시작·승리·패배 때 루미 대사가 타자기처럼 나옴 |
| 5.3 | 대안(대화를 안 쓸 경우): 대사 문구를 `stages.json`에 두고 Label + Tween으로 표시. Dialogue Manager는 나중에 심화로 | — |
| 5.4 | UI 다듬기: Fancy StyleBoxes로 패널, @icons로 힌트(전구)·설정(톱니)·별·잠금 아이콘 | HUD·결과·설정이 한 스타일로 통일 |
| 5.5 | 크레딧(`credits.tscn`): [asset-guide.md](asset-guide.md) §6 문구 전체(특히 PulseLite CC BY 4.0) + 업데이트 내역 버튼(기존 앱 규칙) | 크레딧 화면에서 모든 에셋·라이선스 확인 가능 |
| 5.6 | 접근성·입력 점검: 방향키+Enter 조작, Esc 일시정지, M 음소거, H 힌트, 터치 44px↑, 색+숫자 병기, 가장 긴 한국어 문구가 안 잘림 | 태블릿 크기·1280×720에서 캡처 확인 |
| 5.7 | 일시정지 오버레이(계속·다시 하기·설정·나가기), 세로 화면 회전 안내(선택) | 어디서든 Esc로 멈추고 이어서 가능 |

**Phase 5 게이트:** 설정·대화·크레딧·접근성이 모두 동작하고, 키보드만으로·터치만으로 각각 등불 1을 클리어할 수 있음.

---

## 7. Phase 6 — 웹 빌드·QA·플레이테스트 (3~4h)

| Step | 할 일 | 확인 |
| --- | --- | --- |
| 6.1 | Web 프리셋 추가(스레드 끔), `build/web/` 내보내기, `python3 -m http.server 8000`으로 브라우저 실행 | 브라우저에서 처음→등불 1 클리어까지 |
| 6.2 | 웹 도구: Greenlight로 프리셋 점검 → Web Export Optimizer로 용량 분석 → Minimize Web Build 적용 → Web Export Doctor로 제한 검사. 빌드 크기 기록 | 원본 PCK 10MB 이하, gzip 8MB 이하 목표 확인 |
| 6.3 | 실제 입력 QA: 시작→첫 결정→무효 스왑→혼합 등치→패배→재시도→승리→일시정지→음소거→reduced motion→새로고침 후 세이브 유지 | [playtest-script.md](playtest-script.md) 체크 |
| 6.4 | 플레이테스트(최소 3명, 가능하면 5명): 조용히 관찰, 첫 혼동·첫 성공·첫 실패·다시 하고 싶은지 기록 | `docs/PLAYTEST_RESULTS.md` 작성 |
| 6.5 | 증거 정리: `docs/final-evidence.md`(명령·캡처·발견·남은 위험), `docs/screenshots/`(타이틀·등불 1 플레이·결과·모바일) | 6가지 통합 테스트 증거 확보 |
| 6.6 | (선택) GitHub Pages 배포: 기존 `one-drop-lab` 배포 스크립트 방식 참고. 배포 후 실제 URL로 재확인 | 공개 URL에서 동작, README에 링크 |

**6가지 통합 테스트(최종 확인):** ① 자발적 플레이 ② 첫 30초 ③ 학습 제거 ④ 우회 불가 ⑤ 공정성 ⑥ 교실 적합 — [learning-loop-contract.md](learning-loop-contract.md) §7의 실측 버전.

**Phase 6 게이트:** 웹에서 전체 캠페인 플레이 가능 + QA·플레이테스트·증거 문서 작성 + `UPDATELOG.md`·`CHANGELOG.md` 갱신.

---

## 8. Phase별 새 세션 프롬프트 예시

| 상황 | 프롬프트 |
| --- | --- |
| Phase 0 시작 | `fraction-gems 프로젝트 시작. README와 docs를 읽고, Phase 0 워밍업을 한 Step씩 설명하며 같이 진행해 줘.` |
| Phase 1 시작 | `Phase 0 끝났어. Phase 1 Step 1.1부터 한 단계씩 설명하며 진행해 줘.` |
| Phase 2 중간 | `Phase 2 Step 2.4까지 했어. 매치 후 낙하·보충에서 막혔어. 원인을 같이 찾아보고 2.4를 마무리하자.` |
| Phase 4 시작 | `Phase 3 게이트 통과했어. Phase 4 Step 4.1부터 에셋(Spark·Label Up·Juice·PulseLite)을 연결하는 방법을 설명하며 진행해 줘.` |
| Phase 6 시작 | `Phase 5 끝. Phase 6 웹 빌드와 QA를 한 단계씩 진행해 줘.` |

---

## 9. 자주 막히는 지점과 해결 팁

| 증상 | 원인 | 해결 |
| --- | --- | --- |
| `Spark`/`Juice`/`GodotxLabelUp` 이름을 못 찾음 | 플러그인 Off 또는 이중 `addons/addons` 폴더 | Plugins 탭 On, `res://addons/<이름>/plugin.cfg` 구조 확인, Autoload 목록 확인 |
| 플러그인 함수 이름이 문서와 다름 | 스토어 설명은 요약만 제공 | `res://addons/<플러그인>/` 스크립트에서 `func ` 검색, README·데모 확인 후 `feel.gd`에 래핑 |
| 매치가 안 되거나 엉뚱하게 됨 | 부동소수 비교(`==`) 또는 색만 비교 | 반드시 `Frac.eq`(정수 교차곱) 사용. 분모 색과 값 무관 확인 |
| 등치 라인인데 에너지가 안 오름 | 같은 분모(같은 색)만 이음 | 그룹의 분모 종류 ≥ 2인지 확인. Label Up 문구로 "에너지 0" 안내 |
| 스왑 후 입력이 씹힘 | 해소 애니메이션 중 입력 | `is_resolving` 플래그로 잠금, 해소 끝나면 해제 |
| 보드가 막힘 | 유효 스왑 없음 | `find_valid_moves()` 비면 자동 셔플(이동 미차감) |
| 웹에서 소리가 안 남 | 브라우저 자동재생 정책 | "시작" 버튼 입력 뒤 오디오 재생. 첫 사용자 입력에서 언락 |
| 웹 빌드가 큼 | WAV·고해상도 이미지·미사용 파일 | OGG 변환, 텍스처 최소화, Web Export Optimizer로 미사용 자산 확인 |
| 한글이 깨지거나 넘침 | 폰트/글자 크기 | `SystemFont` 폴백 확인, 가장 긴 문구로 줄바꿈 테스트, 글자 크기 단계별 확인 |
| 4.8에서 에셋이 안 돌아감 | 4.7 이하 전용 등 | 카탈로그의 4.8 상태 확인, 문제 시 대체 에셋(예: 전환은 Universal Transition Shader) |

---

## 10. 진행 현황 체크리스트

| 항목 | 상태 |
| --- | --- |
| Phase 0/1 설계 문서 (intake·design-brief·learning-loop-contract·level-plan·technical-design·asset-guide) | ☑ 완료 (2026-12-15) |
| 구현 계획·플레이테스트 스크립트 문서 | ☑ 완료 (2026-12-15) |
| Phase 0 워밍업 | ☑ 완료 (2026-12-15 · 연습 프로젝트 `match3-lab`, 웹 빌드까지 확인) |
| Phase 1 규칙·테스트 | ☑ 완료 (2026-12-15 · Godot 4.8 프로젝트 초기화, `scripts/frac.gd`, 헤드리스 테스트 `passed=5 failed=0`, `data/stages.json` 등불 1 데이터 Godot 파싱 확인) |
| Phase 2 그레이박스 | ☑ 완료 (2026-12-16 · 그레이박스 3판 플레이 메모 `docs/graybox-playtest.md`, 기능 게이트 통과. 연쇄 폭주·낮은 목표 에너지 난이도 조정은 Phase 3에서 최우선 반영) |
| Phase 3 학습 규칙·등불 6개·세이브 | ☑ 완료 — 게이트 통과 (2026-12-16 · Step 3.1~3.8, 등불 1~6 실제 규칙 클리어, 같은 분모 우회 0에너지 차단, 패배 원인·힌트·세이브, 로컬 JSON·도감 11종, 증거 `docs/phase3-gate.md`) |
| Phase 4 손맛·프레젠테이션 | ☑ 완료 (2026-12-16 · Feel 래퍼로 Spark·Label Up·Juice·PulseLite 연결, 루미 아바타·타이틀·결과 카드·다음 등불, Universal Transition Shader, @icons, 직접 합성 BGM, HUD 바. 스트레치 특수 보석은 미채택) |
| Phase 5 프레임·접근성·대화 | ☑ 완료 (2026-12-16 · 설정 오버레이[볼륨·음소거·전체 화면·VSync·움직임 줄이기·글자 크기 3단계], 루미 타자기 대화+블립[대안 5.3], 크레딧·업데이트 내역, 방향키+Enter·탭·드래그·일시정지, 4:3 태블릿 배치. 키보드만·터치만 등불 1 클리어 확인) |
| Phase 6 웹 빌드·QA·플레이테스트 | ◐ 진행 — 웹 빌드·자동 QA·증거·공개 배포 완료 (2026-12-16~17 · `build/web` PCK 1.13MB, 브라우저 데스크톱·태블릿 QA, https://wbmaker2.github.io/fraction-gems/ 공개, `docs/final-evidence.md`·`docs/PLAYTEST_RESULTS.md` / **사람 플레이테스트 3~5명은 미실시**) |

> 각 Phase를 마칠 때마다 이 표를 갱신하고 `docs/UPDATELOG.md`·`CHANGELOG.md`에 기록합니다.
