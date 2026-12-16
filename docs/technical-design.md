# 기술 설계 — 분수 젬 마스터 (Fraction Gems)

> 대상: Godot 4.8 stable (GL Compatibility) / PC 웹 + 태블릿 가로 / GDScript
> 기반 템플릿: Kenney **Starter Kit Match-3** (MIT, 아트 CC0) · 조합 아이디어: [교육용 웹 게임 아이디어 2](../../godot-asset-store/education-web-game-ideas-2026-12-15.md)
> 작성일: 2026-12-15 · 상태: 설계 완료, 구현 전

---

## 1. 기술 목표

| 항목 | 목표 |
| --- | --- |
| 엔진 | Godot 4.8 stable (`/Volumes/ External Drive 256G/Download-Ex/Godot.app/Contents/MacOS/Godot`) |
| 렌더러 | GL Compatibility (WebGL2, 스레드 없음) |
| 해상도 | 기준 1280×720, stretch `canvas_items` + `expand`. 가로 전용(세로는 회전 안내) |
| 프레임 | 태블릿 웹 60fps 목표, 최소 30fps |
| 빌드 크기 | 원본 PCK 10MB 이하 / gzip 8MB 이하 목표 |
| 입력 | 마우스(드래그·클릭), 터치(탭·드래그), 키보드(방향키·Enter·Esc·M) |
| 언어 | 한국어. 한글은 1차로 `SystemFont`(Apple SD Gothic Neo / Malgun Gothic / Noto Sans KR)로 시작, 필요 시 OFL 폰트 서브셋 |
| 저장 | `user://fraction_gems_save.json` + 설정(`user://settings.cfg` 또는 통합) |
| 네트워크 | 없음. 계정·광고·분석·외부 링크 없음 |
| 금지 기술 | C#/.NET, GDExtension(C++/Rust), Forward+ 전용 효과(Lit, 3D 컴포지터), 서버 |

확인된 환경(기존 프로젝트와 동일):

- Godot 실행 파일: `/Volumes/ External Drive 256G/Download-Ex/Godot.app/Contents/MacOS/Godot` (4.8.stable)
- 웹 익스포트 템플릿: `~/Library/Application Support/Godot/export_templates/4.8.stable/` (web_nothreads 포함)

---

## 2. 프로젝트 구조 (목표)

```
fraction-gems/
├─ project.godot
├─ export_presets.cfg            # Web (threads off)
├─ README.md · CHANGELOG.md
├─ docs/                         # 설계·계획·기록 (이 폴더)
├─ addons/
│  ├─ saltmire_juice/            # Juice (게임 필)
│  ├─ saltmire_spark/            # Spark (파티클)
│  ├─ saltmire_trail/            # Trail (선택, 잔상)
│  ├─ godotx_label_up/           # GodotxLabelUp (플로팅 텍스트)
│  ├─ pulselite_ui_sounds/       # PulseLiteUI (UI 사운드)
│  ├─ (Phase 4~5) universal_transition_shader / scene transition / settings_menu_lite / dialogue_manager / typewriter...
├─ scenes/
│  ├─ title.tscn                 # 타이틀 (시작·등불 지도·설정·크레딧)
│  ├─ lantern_map.tscn           # 등불 지도(6개 등불, 별·해금 표시)
│  ├─ game.tscn                  # 보드·HUD·루미·결과 오버레이 (템플릿 main.tscn 개조)
│  ├─ settings.tscn              # 설정 (Settings Menu Lite + 움직임 줄이기·글자 크기)
│  ├─ credits.tscn               # 크레딧·라이선스
│  └─ overlays/                  # pause_menu, result_panel, stage_banner
├─ scripts/
│  ├─ frac.gd                    # 순수 함수: 값 비교·약분·gcd (class_name Frac)
│  ├─ match_rules.gd             # 매치 탐지·그룹·에너지 계산 (보드 UI와 분리, 테스트 대상)
│  ├─ board.gd                   # 보드 생성·스왑·낙하·보충·셔플·힌트 찾기
│  ├─ tile.gd                    # 보석 타일(그리기·숫자·선택/무효 애니메이션)
│  ├─ game.gd                    # 게임 상태(이동·에너지·점수·승패)·HUD·연출 호출
│  ├─ stage_data.gd              # stages.json 로더 (class_name StageData)
│  ├─ save_game.gd               # user:// JSON 저장·불러오기
│  ├─ settings.gd                # 볼륨·움직임 줄이기·글자 크기
│  ├─ lumi.gd                    # 루미 아바타 반응(코드 벡터/Tween)
│  └─ feel.gd                    # Spark·LabelUp·Juice·PulseLite 호출을 한 곳에 감싼 래퍼
├─ data/
│  └─ stages.json                # 등불 6개 데이터
├─ art/                          # (최소) 배경·등대·루미·UI 아이콘. 보석은 코드 그리기
├─ audio/                        # 템플릿 SFX + gdfxr 생성음 (WAV는 OGG/짧은 파일만)
├─ tests/
│  └─ test_fraction.gd           # headless 테스트 (SceneTree)
└─ build/web/                    # 내보내기 결과 (git 제외 가능)
```

---

## 3. 화면 흐름

```
title.tscn ──(시작/계속)──▶ lantern_map.tscn ──(등불 선택)──▶ game.tscn
   │                              │                              │
   ├─ 설정 ─▶ settings.tscn       └─(뒤로) title.tscn            ├─ 승리/실패 ─▶ 결과 오버레이
   └─ 크레딧 ─▶ credits.tscn                                      │      ├─ 다시 하기(2초) ─▶ game.tscn 리로드
                                                                  │      └─ 다음 등불 ─▶ lantern_map 또는 다음 game
                                                                  └─ 일시정지 오버레이(계속·다시 하기·설정·나가기)
```

- 화면 전환은 `main` 루트(또는 `SceneTree.change_scene_to_file`) + 연출(Universal Transition Shader의 ColorRect 와이프 또는 Scene Change Transition Effects 템플릿 이식). **처음에는 단순 `change_scene_to_file`로 시작**하고 Phase 4에서 연출을 입힌다.
- `game.tscn`은 템플릿 `main.tscn`을 복사해 개조한다. 결과·일시정지·배너는 같은 씬의 CanvasLayer 오버레이로 두어 재시작이 2초 안에 끝나게 한다.

---

## 4. 데이터 모델

### 4.1 분수 (`scripts/frac.gd`, class_name `Frac`)

```gdscript
class_name Frac

static func gcd(a: int, b: int) -> int:
    a = abs(a); b = abs(b)
    while b != 0:
        var t := b
        b = a % b
        a = t
    return a if a != 0 else 1

# 값이 같은가? (부동소수 금지, 정수 교차곱)
static func eq(a_num: int, a_den: int, b_num: int, b_den: int) -> bool:
    return a_num * b_den == b_num * a_den

# 기약분수 키 ("1/2", "3/4") — 등치 가족 ID
static func family_key(num: int, den: int) -> String:
    var g := gcd(num, den)
    return "%d/%d" % [num / g, den / g]

static func label(num: int, den: int) -> String:
    return "%d/%d" % [num, den]
```

### 4.2 보석 타일

| 필드 | 타입 | 설명 |
| --- | --- | --- |
| `num`, `den` | int | 분수 값. `den`은 색·모양 결정 |
| `value_key` | String | 기약분수 키(디버그·도감·힌트용) |
| `special` | enum {NONE, STAR, WILD} | Phase 4. STAR=십자 제거, WILD=만능 |
| `grid_pos` | Vector2i | 보드 좌표(열, 행) |

- 분모 → 색·모양 매핑은 `tile.gd`의 상수 표 하나로 관리(2=파랑 다이아, 3=초록 삼각, 4=빨강 사각, 5=청록 오각, 6=보라 육각, 8=주황 별, 10=분홍 원, 12=금갈색 마름모).
- **그리기:** `draw_colored_polygon`(보석 몸체) + `draw_polyline`(테두리) + `draw_string`(분수 숫자와 가로선). 글자는 `SystemFont`(한글은 숫자/기호만 필요하지만 「분수」 표기와 한국어 UI를 위해 공용 폰트 리소스 사용).
- 권장 타일 크기: 7×7 보드에서 약 84px, 8×8에서 약 76px (1280×720 기준). 최소 64px.

### 4.3 스테이지 데이터 (`data/stages.json`)

```json
{
  "version": 1,
  "lanterns": [
    {
      "id": "lantern-1",
      "title": "첫 등불 — 반의 얼굴들",
      "teach": "1/2 = 2/4 = 3/6",
      "cols": 7, "rows": 7,
      "moves": 16,
      "goal_energy": 8,
      "seed": 101,
      "tiles": [
        {"num": 1, "den": 2, "weight": 4},
        {"num": 2, "den": 4, "weight": 4},
        {"num": 3, "den": 6, "weight": 4},
        {"num": 1, "den": 4, "weight": 3},
        {"num": 2, "den": 8, "weight": 2},
        {"num": 3, "den": 4, "weight": 3},
        {"num": 6, "den": 8, "weight": 2}
      ],
      "fail_hint": "3/4 = 6/8처럼 분모가 달라도 크기가 같은 분수를 이어 보세요."
    }
  ]
}
```

- 등불 1~6의 타일 풀·이동·목표는 [level-plan.md](level-plan.md) §1 표를 그대로 옮긴다.
- `weight`는 등장 가중치(초기 제안). 같은 가족의 표현이 보드에 골고루 나오도록 조정한다.
- 알 수 없는 id/필드가 있으면 로더가 기본값으로 보완하고 `push_warning`을 남긴다.

### 4.4 세이브 (`user://fraction_gems_save.json`)

```json
{
  "version": 1,
  "unlocked_lantern": 1,
  "lanterns": {
    "lantern-1": {"cleared": true, "stars": 3, "best_score": 1240, "best_moves_left": 5, "hints_used": 0}
  },
  "discovered_families": ["1/2", "1/4", "3/4"],
  "settings": {"music": 0.8, "sfx": 0.9, "reduced_motion": false, "text_scale": 1.0},
  "seed_override": null
}
```

- 저장 시점: 등불 클리어/실패 직후, 설정 변경 직후. 파일이 깨졌으면 기본값으로 복구하고 경고만 남긴다(게임 중단 금지).
- Phase 3에서는 순수 JSON(`FileAccess` + `JSON.parse_string`)으로 시작. 원하면 Phase 5에서 **ForgeJSONGD**(MIT, 4.8+)로 교체하는 것을 심화 학습으로 안내.

---

## 5. 핵심 알고리즘 (보드 UI와 분리 → `match_rules.gd`, 테스트 가능)

### 5.1 보드 표현

- `tiles[col][row]`: `Tile` 또는 `null`(낙하 중). 순수 규칙 함수들은 `num/den`만 담은 2차원 배열을 받는다.

### 5.2 매치 탐지 (스왑 후)

1. 가로: 각 행에서 연속 구간을 순회하며 **모든 원소가 값이 같은지**(`Frac.eq`) 확인, 길이 ≥ 3이면 수집.
2. 세로: 각 열에 대해 동일.
3. 수집한 줄들의 타일 좌표를 **중복 제거한 집합**으로 합친다(교차점 1회 제거).
4. 연결 요소(가로·세로로 인접한 제거 집합)로 그룹을 만든다.

```gdscript
# 개념 스케치 (실제 구현은 Phase 2에서)
# run: [{x:int, y:int, num:int, den:int}, ...]
# 1) 값 비교는 반드시 Frac.eq(a.num, a.den, b.num, b.den)
# 2) 그룹별 분모 집합: den_set = {} (Dictionary)
# 3) mixed = den_set.size() >= 2
# 4) energy += group.size() if mixed else 0
# 5) bonus = 2 if den_set.size() >= 3 else 0
```

### 5.3 등불 에너지 계산 (순수 함수)

```gdscript
# groups: Array[Array[Dictionary]]  (각 그룹은 {x, y, num, den} 배열)
# energy_enabled=false(자동 연쇄 물결)이면 혼합 그룹 수만 세고 에너지·삼색 보너스는 0, 점수만 계산
# return: {energy:int, bonus:int, score:int, mixed_groups:int, same_only_groups:int}
static func score_groups(groups: Array, chain: int, energy_enabled: bool = true) -> Dictionary:
    var energy := 0
    var bonus := 0
    var score := 0
    var mixed := 0
    var same_only := 0
    for g in groups:
        var dens := {}
        for t in g:
            dens[t.den] = true
        var tiles_score := g.size() * 10 * chain
        if dens.size() >= 2:
            mixed += 1
            tiles_score += 20
            if energy_enabled:
                energy += g.size()
                if dens.size() >= 3:
                    bonus += 2
        else:
            same_only += 1
        score += tiles_score
    return {"energy": energy + bonus, "bonus": bonus, "score": score,
            "mixed_groups": mixed, "same_only_groups": same_only}
```

- `main.gd`는 `combo_count == 1`(스왑 직후 첫 물결)일 때만 `energy_enabled=true`로 호출한다. 자동 연쇄(`combo_count >= 2`)는 `energy_enabled=false`라서 점수만 오른다. 이로써 같은 분모만 잇는 우회 플레이가 연쇄 운으로 목표에 도달하는 일을 막는다.
- 자동 연쇄는 `MAX_CASCADE_WAVES = 3`물결(첫 물결 포함)까지 처리한다. 3물결 뒤 매치가 남으면 `_settle_cascade_board()`가 `generate_board`로 안정 보드를 만들어 점수·에너지 없이 정리한다. 피드백 문구는 `연쇄 ×N · 점수만`.

### 5.4 보드 생성·보충·막힘

- **초기 채우기:** 각 칸에 대해 왼쪽 2칸·위쪽 2칸과 값이 같은 3연속이 생기지 않도록 가중 랜덤 선택. `seed`가 있으면 `RandomNumberGenerator.seed` 고정(같은 보드 재현 → 테스트·"오늘의 보석판").
- **유효 이동 존재 보장:** `find_valid_moves(board)`가 빈 배열이면(보드 막힘) 보드 전체를 다시 섞거나(값 재배치) 새로 채운다. 이동 수는 차감하지 않는다.
- **find_valid_moves:** 모든 인접 쌍(가로·세로)에 대해 가상 스왑 → 매치 탐지(순수 함수) → 하나라도 있으면 그 쌍을 반환. 8×8에서 112쌍 × 탐지 O(n)로 충분히 빠름.
- **힌트:** `find_valid_moves()`의 첫 쌍(또는 가장 긴 등치 라인을 만드는 쌍)을 반환해 0.8초 반짝 하이라이트.

### 5.5 스왑·해소 루프

```
입력(탭/드래그/방향키) → 인접 확인 → 스왑 애니메이션
  → 매치 탐지(순수 함수)
     ├─ 없음: 무효 스왑(흔들림, 이동 차감 없음, 루미 worry, 2회 누적 시 힌트)
     └─ 있음: 이동 -1 → [제거 → 점수·에너지 계산 → LabelUp/Spark/Juice 호출 → 낙하 → 보충] 반복(연쇄 +1)
               → 등불 에너지 ≥ 목표면 승리 / 이동 0이면 패배 / 아니면 입력 대기 (+ 막힘 검사)
```

- 연쇄는 최대 `MAX_CASCADE_WAVES = 3`물결(첫 물결 포함)까지. 에너지는 첫 물결에서만 오르고, 연쇄 물결은 점수만 오른다. 3물결 뒤 남은 매치는 안정 보드로 정리한다.
- 애니메이션 중 입력 잠금(`is_resolving`), 속도는 Phase 4에서 튜닝(연쇄가 길 때 살짝 빨라지게).

### 5.6 별 계산

```gdscript
static func stars_for(energy: int, goal: int, moves_left: int) -> int:
    if energy < goal: return 0
    if moves_left >= 4 or energy >= goal + 8: return 3
    if moves_left >= 2 or energy >= goal + 4: return 2
    return 1
```

---

## 6. 에셋 연결 지점 (상세 사용법은 [asset-guide.md](asset-guide.md))

| 시점 | 호출(예) | 에셋 |
| --- | --- | --- |
| 타일 제거(그룹마다) | `Spark.at(타일, "explode")` 또는 `Spark.burst(중심좌표)` | Saltmire Spark |
| 점수·에너지 문구 | `GodotxLabelUp.show(좌표, "+10", 스타일)`, `show_xy(x, y, "등치 +3", 스타일)` | GodotX Label Up |
| 4+ 혼합 등치 / 연쇄 2+ / 패배 직전 | Juice의 흔들림·히트스톱·플래시 함수(설치 후 실제 함수명 확인) | Saltmire Juice |
| 특수 보석·날아가는 에너지(선택) | Trail 함수(설치 후 확인) | Saltmire Trail |
| 버튼·코인·보상 | `PulseLiteUI.wire_buttons(self)`, `PulseLiteUI.play("coin_pickup")` | PulseLite UI Sounds |
| 등불 시작·재시작·지도 이동 | ColorRect 전환 셰이더 또는 Scene Change 템플릿 | Universal Transition Shader / Scene Change Transition Effects |
| 설정(볼륨·화면) | 설정 씬 인스턴스 | Settings Menu Lite |
| 스테이지 시작/성공/실패 한 줄 대화(Phase 5) | Dialogue Manager 대화 파일 + Typewriter blip | Dialogue Manager, Typewriter Dialogue Blips |
| 내보내기 점검 | Greenlight, Minimize Web Build, Web Export Optimizer, Web Export Doctor | 웹 최적화 4종 |

> **원칙:** 게임 코드(`game.gd`, `board.gd`)에서 플러그인 API를 직접 흩뿌리지 말고 `scripts/feel.gd` 래퍼에 모은다. 나중에 에셋을 바꾸거나 "움직임 줄이기"로 끌 때 한 곳만 고치면 된다.

```gdscript
# scripts/feel.gd (스케치)
extends Node

func burst_at(node: Node2D, preset: String = "explode") -> void:
    if Settings.reduced_motion: return
    Spark.at(node, preset)

func pop_text(world_pos: Vector2, text: String, style = null) -> void:
    GodotxLabelUp.show(world_pos, text, style)

func punch_big() -> void:
    if Settings.reduced_motion: return
    # Juice의 실제 함수명은 설치 후 확인해 이 래퍼 안에서만 호출
    pass
```

---

## 7. 접근성·입력·설정

| 항목 | 구현 |
| --- | --- |
| 키보드 | 방향키: 선택 이동, Enter/Space: 선택·스왑, Esc: 일시정지, M: 음소거, H: 힌트 |
| 마우스/터치 | 보석 탭 → 옆 보석 탭 또는 드래그(문턱 24px)로 스왑. 버튼 최소 44~48px |
| 색각 | 모든 보석에 분수 숫자 + 분모별 모양 차이. 에너지 게이지는 색+숫자(`3 / 8`) |
| 움직임 줄이기 | 화면 흔들림·파티클·바운스 최소화(즉시 페이드). 설정에 저장 |
| 글자 크기 | UI 배율 3단계(100/115/130%). 분수 숫자는 최소 28px 유지 |
| 소리 | Master/Music/SFX 볼륨, 음소거 토글, 설정 저장 |
| 일시정지 | 언제든 Esc/버튼. 일시정지 중에도 UI 사운드 동작(PulseLite) |
| 한글 텍스트 | 기준 해상도에서 가장 긴 문구 테스트, 버튼 폭 자동/고정 확인 |

---

## 8. 웹 빌드 설정

- Export Preset: **Web** · Variant: `web_nothreads`(Thread support 끔) · Export Path `build/web/index.html`.
- `variant/extensions_support=false`, `variant/thread_support=false`, `vram_texture_compression`은 Compatibility에 맞게 기본값.
- 확인: `cd build/web && python3 -m http.server 8000` → 브라우저 접속. GitHub Pages 배포 시 저장소 루트(또는 `/docs`)에 올리는 방식은 기존 `one-drop-lab` 배포 스크립트 참고.
- 크기 점검 순서: 내보내기 → **Web Export Optimizer**(용량 분석) → **Minimize Web Build**(PCK 압축) → **Web Export Doctor**(itch.io 200/500MB 제한) → **Greenlight**(스레드 끔·index.html·zip 점검). 4종 모두 MIT, 4.3~4.7+.

---

## 9. 테스트 전략

- **규칙 단위 테스트 (`tests/test_fraction.gd`, headless):**
  - `Frac.eq`: 동치 쌍(1/2,2/4)·비동치(2/3,3/4)·경계(9/12,3/4).
  - `Frac.family_key`: 약분 결과.
  - `score_groups`: 같은 분모만 3개 → energy 0 / 혼합 3개 → energy 3 / 삼색 4개 → energy 4+2 / 연쇄 물결(`energy_enabled=false`)은 에너지 0·삼색 보너스 0, 점수 배율만.
  - 매치 탐지: 가로 3, 세로 3, L자 교차(중복 제거), 4연속, 비동치 섞임(무효).
  - 보드 생성기: 200개 시드에 대해 (a) 초기 3연속 없음 (b) `find_valid_moves()` 비어 있지 않음.
  - `stars_for`: 경계값.
- 실행 예:
  ```bash
  "/Volumes/ External Drive 256G/Download-Ex/Godot.app/Contents/MacOS/Godot" --headless --path . -s res://tests/test_fraction.gd
  ```
- **선택:** GUT(MIT)로 확장 — 4.8에서는 v9.7.1(4.7+, unstable 표기)을 선택. v1은 외부 의존 없는 headless 스크립트로 충분.
- **수동 QA:** [playtest-script.md](playtest-script.md) — 시작→첫 결정→무효 스왑→혼합 등치→실패→재시도→승리→일시정지→음소거→reduced motion.

---

## 10. 알려진 위험과 확인 필요 항목

| 위험/미확인 | 대응 |
| --- | --- |
| Starter Kit Match-3의 실제 씬·스크립트 구조(다운로드 전) | Phase 0 Step W0에서 먼저 열어 보고 `game.tscn` 개조 지점을 메모. 템플릿 코드를 통째로 버리지 말고 보드·스왑·애니메이션을 재사용 |
| Saltmire Juice / Trail, GodotX Label Up의 정확한 함수 인자 | 각 애드온 설치 직후 `addons/...` 스크립트의 `func` 목록과 README를 확인해 `feel.gd`에 래핑. 이 문서의 호출 예시는 스토어 설명 기준 |
| ColorRect 전환 셰이더와 CanvasLayer 순서 | 전환 레이어는 최상위 CanvasLayer(layer=100), 입력은 전환 중 차단 |
| 한글 글자 깨짐/폰트 크기 | `SystemFont`로 시작, 웹 브라우저·태블릿에서 실제 캡처 확인. 필요 시 OFL 폰트 서브셋(용량 주의) |
| 무효 스왑 미차감으로 인한 늘어짐 | 무효 스왑 시 짧은 쿨다운(0.25초)과 루미 반응. 플레이테스트에서 "이동 차감" 여부 재검토 |
| 웹 오디오 자동재생 정책 | "시작" 버튼 입력 후 오디오 재생 시작(첫 사용자 제스처에서 AudioServer 언락) |
| 에셋 충돌(오토로드 이름) | Autoload 목록을 프로젝트 시작 시 확인: Spark, Juice, Trail, GodotxLabelUp, PulseLiteUI |
| 생성형/AI 고지 에셋 사용 | `docs/ASSETS.md`(또는 credits.tscn)에 라이선스·출처·AI 고지 여부 기록. PulseLite 소리는 CC BY 4.0 크레딧 필수 |
