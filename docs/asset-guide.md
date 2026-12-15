# 에셋 가이드 — 분수 젬 마스터에서 쓰는 에셋과 사용법

> 이 게임에서 쓰는 에셋 스토어 에셋의 **역할·설치·사용법·라이선스**를 한곳에 정리한 문서입니다.
> 스토어 정보는 2026-12-15 카탈로그 스냅샷 기준([카탈로그 README](../../godot-asset-store/README.md)). 정확한 함수 인자는 **설치 후 각 애드온의 README/스크립트에서 한 번 더 확인**합니다.
> 작성일: 2026-12-15

---

## 0. 공통 설치 절차 (모든 플러그인 공통)

1. 스토어 페이지에서 **Download** → zip 저장 → 풀기.
2. zip 안의 `addons/<플러그인>/` 폴더를 내 프로젝트 `res://addons/`에 복사한다.
   - 결과가 `res://addons/saltmire_spark/plugin.cfg` 구조여야 한다. `addons/addons/...`가 되면 한 겹 빼기.
3. Godot: `Project → Project Settings → Plugins` 탭에서 해당 플러그인 **On**.
4. `Project → Project Settings → Globals(Autoload)` 탭에서 오토로드 이름이 등록됐는지 확인한다.
5. 코드에서 호출 → **F5 실행**으로 눈으로 확인한다. **한 번에 하나씩.**
6. 크레딧 기록: `docs/ASSETS.md` 또는 `credits.tscn`에 에셋 이름·제작자·라이선스·URL을 적는다.

> **환경 주의:** 이 프로젝트는 GL Compatibility(웹)다. C# 전용, GDExtension(네이티브), Forward+ 전용(Lit, 3D 컴포지터)은 쓰지 않는다.

---

## 1. 에셋 한눈에 보기

| 단계 | 에셋 | 역할 | 라이선스 | Godot | 크기 | AI 고지 |
| --- | --- | --- | --- | --- | ---: | :---: |
| Phase 0 (기반) | [Starter Kit Match-3](https://store.godotengine.org/asset/kenney/starter-kit-match-3/) | 매치-3 템플릿(보드·스왑·애니·사운드) | MIT (아트 CC0) | 4.6+ | 948KB | — |
| Phase 0 (필) | [Saltmire Spark](https://store.godotengine.org/asset/saltmire/saltmire-spark/) | 한 줄 2D 파티클 버스트 | MIT | 4.6+ | 소형 | 예 |
| Phase 0 (필) | [GodotX Label Up](https://store.godotengine.org/asset/paulo/godotx-label-up/) | 점수·콤보 플로팅 텍스트 | MIT | 4.5+ | 18KB | 예 |
| Phase 0 (필) | [Saltmire Juice](https://store.godotengine.org/asset/saltmire/saltmire-juice/) | 화면 흔들림·히트스톱·플래시·스케일 팝 | MIT | 4.6+ | 소형 | 예 |
| Phase 0 (선택) | [Saltmire Trail](https://store.godotengine.org/asset/saltmire/saltmire-trail/) | 스프라이트 잔상 | MIT | 4.6+ | 소형 | 예 |
| Phase 0·4 (UI) | [PulseLite UI Sounds](https://store.godotengine.org/asset/bigshadex/pulselite-ui-sounds-free-button-menu-sfx-autoload/) | 버튼·토글·보상 UI 사운드 14종 | 스크립트 MIT + 소리 **CC BY 4.0** | 4.7+ | 584KB | 예 |
| Phase 4 (전환) | [Universal Transition Shader](https://store.godotengine.org/asset/cashew-olddew/universal-transition-shader/) | 2D 화면 전환 셰이더(와이프·아이리스·디졸브) | CC0 | 4.4+ | 2KB | — |
| Phase 4 (전환, 택1) | [Scene Change Transition Effects](https://store.godotengine.org/asset/profesor-shader/scene-change-transition-effects/) | 페르소나 5풍 전환 템플릿(나가는/들어오는 전환 + 4.7 텍스트 애니) | MIT | 4.7+ | 소형 | — |
| Phase 4 (오디오) | [ChiptunePlayer](https://store.godotengine.org/asset/kx-studios/chiptune-player/) | 파일 없는 8비트 BGM·효과음 합성 | MIT | 4.0–4.x | 41KB | 예 |
| Phase 4 (오디오) | [gdfxr](https://store.godotengine.org/asset/timothyqiu/gdfxr/) | sfxr식 레트로 효과음 생성(편집기 하단 패널) | MIT | 4.2+ | 소형 | — |
| Phase 5 (설정) | [Settings Menu Lite](https://store.godotengine.org/asset/exiforever/settings-menu-lite/) | 볼륨·화면 설정 메뉴 + `user://settings.cfg` 저장 | MIT | 4.2+ | 26KB | 예 |
| Phase 5 (대화, 권장) | [Dialogue Manager](https://store.godotengine.org/asset/nathanhoad/dialogue-manager/) | 스테이지 시작·성공·실패 대사 | MIT | 4.6+ | 중형 | — |
| Phase 5 (대화, 권장) | [Typewriter Dialogue Blips](https://store.godotengine.org/asset/yetiancai/typewriter-dialogue-blips/) | 타자기 대화 블립 소리(OGG, CC0) | MIT | 4.3+ | 18KB | 예 |
| Phase 5 (UI) | [@icons — Custom node icons](https://store.godotengine.org/asset/voxy/at-icons/) | 700+ SVG 아이콘(힌트·설정·별 등) | MIT | 4.6+ | 중형 | — |
| Phase 5 (UI) | [Fancy StyleBoxes](https://store.godotengine.org/asset/mellowdye/fancy-styleboxes/) | 텍스처 없는 라운드 패널·테두리 StyleBox | MIT | 4.4+ | 소형 | — |
| Phase 6 (웹) | [Greenlight – Export Toolkit for Godot](https://store.godotengine.org/asset/impact-cores/greenlight-web-export-toolkit/) | 웹 프리셋 점검(스레드 끔·index.html·zip) | MIT | 4.5.1+ | 78KB | 예 |
| Phase 6 (웹) | [Minimize Web Build](https://store.godotengine.org/asset/aturbidflow/minimize-web-build/) | 웹 빌드 PCK 압축 | MIT | 4.3+ | 15MB | — |
| Phase 6 (웹) | [Web Export Optimizer](https://store.godotengine.org/asset/imori-studio/web-export-optimizer/) | 내보내기 용량 분석·미사용 자산 표시 | MIT | 4.7+ | 38KB | 예 |
| Phase 6 (웹) | [Web Export Doctor](https://store.godotengine.org/asset/milos-njezic/web-export-doctor/) | itch.io 200/500MB 제한 검사 | MIT | 4.7+ | 94KB | 예 |
| Phase 5 (선택) | [ForgeJSONGD](https://store.godotengine.org/asset/eitanbariboa/jsonclassconverter/) | 클래스↔JSON 저장 한 줄(세이브 교체 심화) | MIT | 4.8+ | 소형 | 예 |
| 테스트(선택) | [GUT](https://store.godotengine.org/asset/bitwes/gut/) | GDScript 유닛 테스트(4.8은 v9.7.1) | MIT | 4.6~4.7/4.8 | 중형 | — |

> **Phase 0 필수 5종**만 먼저 익히고, 나머지는 해당 Phase에서 하나씩 추가합니다.

---

## 2. Phase 0 — 필수 5종 상세

### 2.1 Starter Kit Match-3 (기반 템플릿)
- **무엇:** Kenney의 매치-3 기본 템플릿. 보드(가로·세로 크기 조절), 타일 교체, 애니메이션·사운드·파티클, 커스텀 커서, CC0 2D 스프라이트 포함. MIT, Godot 4.6+.
- **이 게임에서:** `game.tscn`의 출발점. 보드·스왑·낙하·애니메이션 코드를 재사용하고 **매치 규칙(같은 그림 → 같은 분수 값)** 과 타일 그림, HUD를 개조한다.
- **사용법 메모:** Main 노드 인스펙터의 `width`/`height`로 보드 크기, `tiles`로 타일 비주얼 조절. 조작은 왼쪽 클릭·드래그로 타일 스왑.
- **라이선스:** 코드·패키지 MIT / 스프라이트·사운드 CC0. 크레딧: `Kenney Starter Kit Match-3 (MIT, art CC0)`.

### 2.2 Saltmire Spark — 파티클
- **무엇:** 한 줄로 2D 파티클 버스트. 텍스처 없이 코드로 그림. 프리셋: `spark`, `hit`, `explode`, `pickup`, `dust`, `confetti`. dict로 양·색·속도·수명·중력·확산 등 덮어쓰기.
- **오토로드:** `Spark`
- **사용법:**
  ```gdscript
  Spark.at(터진_타일_노드, "explode")      # 노드 위치에서
  Spark.burst(보드_월드_좌표)              # 좌표에서 (프리셋 인자는 설치 후 Spark 스크립트에서 확인)
  ```
- **이 게임에서:** 등치 라인이 터질 때 그룹 중심/타일마다, 등불 점화 순간 `confetti`, 특수 보석 생성 `pickup`.
- **라이선스:** MIT · **AI 고지**(AI 보조로 제작, 수작업 검토·테스트). Phase 0 실습 Step W2.

### 2.3 GodotX Label Up — 플로팅 텍스트
- **무엇:** 2D 데미지·점수·콤보용 풀링 플로팅 텍스트. 10,000개 이상 동시 라벨도 끊김 없이 처리. `GodotxLabelUpStyle` 리소스로 스타일 지정, 내장 스타일 `Damage`, `Critical`, `Heal`, `XP`, `Gold`, `Fire`, `Ice`, `Poison` 등, 13방향 이동, Straight/Arc/Wiggle/Shake/Scale 모션.
- **오토로드:** `GodotxLabelUp`
- **사용법:**
  ```gdscript
  GodotxLabelUp.show(월드좌표, "+10", 스타일)
  GodotxLabelUp.show_xy(x, y, "등치 +3", 스타일)
  ```
  (스타일 인자 생략 가능 여부·정확한 순서는 설치 후 README 확인. 보드가 CanvasLayer/카메라 변환을 쓰면 화면 좌표 계산에 주의.)
- **이 게임에서:** `+10`, `등치 +3`, `삼색 등치 +2!`, `연쇄 ×2`, `같은 값이 아니야`, `등불 에너지 2 남음`.
- **라이선스:** MIT · **AI 고지**. Phase 0 실습 Step W3.

### 2.4 Saltmire Juice — 게임 필
- **무엇:** 트라우마 기반 화면 흔들림(작은 충격은 약하게, 큰 충격은 묵직하게), 히트스톱(순간 정지), 스프라이트 플래시·페이드, 풀링 플로팅 숫자, 탄성 스케일 팝. 의존성 없음.
- **오토로드:** `Juice` (플러그인을 켜면 등록)
- **사용법:** 설치 후 `res://addons/saltmire_juice/`의 `Juice` 스크립트에서 `func ` 목록을 확인해 `feel.gd` 래퍼에 감싼다. **작은 매치는 약하게, 큰 콤보에만 강하게.**
- **이 게임에서:** 4개 이상 혼합 등치·연쇄 2 이상·등불 점화·이동 3 이하 경고.
- **라이선스:** MIT · **AI 고지**. Phase 0 실습 Step W4.

### 2.5 Saltmire Trail — 잔상(선택)
- **무엇:** Sprite2D·AnimatedSprite2D·TextureRect 뒤에 페이드되는 잔상 고스트를 한 줄로 붙임. 전역은 `Trail.cfg`, 호출별 color·interval·lifetime·min distance·shrink 조절.
- **오토로드:** `Trail`
- **이 게임에서:** 날아가는 에너지 구슬·특수 보석에만 소량. 모든 타일에 쓰면 정신없으니 선택.
- **라이선스:** MIT · **AI 고지**. Phase 0 실습 Step W5.

### 2.6 PulseLite UI Sounds — UI 사운드
- **무엇:** 14개 이벤트(`button_click`, `button_hover`, `toggle_on`, `toggle_off`, `menu_confirm`, `menu_back`, `error`, `notification`, `panel_open`, `panel_close`, `transition`, `coin_pickup`, `reward`, `level_up`) UI 사운드 오토로드. 버튼 호버·클릭·토글을 자동 연결. 8보이스 겹침, 일시정지 중 동작.
- **오토로드:** `PulseLiteUI`
- **사용법:**
  ```gdscript
  func _ready() -> void:
      PulseLiteUI.wire_buttons(self)     # 이 씬 아래 버튼에 자동 연결
  PulseLiteUI.play("coin_pickup")        # 코드에서 직접 재생
  ```
  노드 메타데이터 `pulselite_event`, `pulselite_ignore`로 버튼별 이벤트 변경/무시, `enable_auto_wire()`로 나중에 만든 버튼 자동 연결.
- **라이선스:** 스크립트 MIT / **소리 CC BY 4.0**(출처 표시 필수) · **AI 고지**.
  크레딧 문구(크레딧 화면·README에 포함):
  `PulseLite UI SFX by Bigshadex (https://bigshadex.itch.io/pulselite-ui-sfx-free), CC BY 4.0`
- Phase 0 실습 Step W6.

---

## 3. Phase 4 — 손맛·프레젠테이션 에셋

### 3.1 Universal Transition Shader (CC0, 4.4+, 2KB) — 전환(권장: 간단)
- 2D 셰이더 하나로 방향성 와이프, 시계형(라디얼) 와이프, 다각형 아이리스, 디졸브, 페이드, 슬라이드.
- 사용: 최상위 CanvasLayer(layer=100)에 ColorRect(전체 화면) + 셰이더 머티리얼. `progress` 유니폼을 Tween으로 0→1. 전환 중 입력 차단.
- 웹(Compatibility)에서 안전한 2D 방식.

### 3.2 Scene Change Transition Effects (MIT, 4.7+) — 전환(화려함, 택1)
- 페르소나 5풍 전환 템플릿. **나가는 전환**(씬 이탈)과 **들어오는 전환**(씬 진입)이 분리된 두 시퀀스 + Godot 4.7 텍스트 애니메이션 예제.
- 이식 방법: 템플릿 프로젝트의 전환 씬·스크립트를 내 프로젝트로 복사하고, 씬 이동을 `change_scene_to_file` 대신 "나가는 전환 → 씬 교체 → 들어오는 전환" 순서로 감싼다.
- Universal Transition Shader와 **둘 중 하나만** 골라 쓴다(둘 다 넣지 않기).

### 3.3 ChiptunePlayer (MIT, 4.0–4.x, 41KB, AI 고지) — BGM
- 100% GDScript 절차적 8비트 음악·효과음 합성. `.wav`/`.ogg` 파일 없이 악보를 만들어 재생, 편집기 관리 패널 제공. Web/Mobile에서는 오디오를 미리 베이크해 재생.
- 이 게임에서: 타이틀·등불 플레이·결과용 짧은 루프 2~3곡. 용량 부담 거의 0.
- 주의: 4.0–4.x 표기 → 4.8에서 동작 확인. 문제가 있으면 짧은 OGG 루프 1곡으로 대체.

### 3.4 gdfxr (MIT, 4.2+) — 효과음 생성
- sfxr을 Godot 플러그인으로 포팅. 하단 패널 `gdfxr`에서 7개 생성기·변형(mutate)·랜덤으로 레트로 효과음 생성, 리소스로 저장해 일반 오디오처럼 사용.
- 이 게임에서: 보석 선택 `틱`, 무효 `삐`, 등불 점화 `띠링`, 등치 보너스 `코인`. (템플릿 기본 효과음과 겹치면 볼륨·종류 조정)

---

## 4. Phase 5 — 프레임·접근성·대화 에셋

### 4.1 Settings Menu Lite (MIT, 4.2+, 26KB, AI 고지)
- 드롭인 설정 메뉴: 오디오 버스별 볼륨 슬라이더(Master·Music·SFX…), 화면(해상도·전체화면·V-Sync), `user://settings.cfg` 자동 저장·복원, 마우스·키보드·게임패드 탐색, 5가지 색 테마.
- 이 게임에서: 설정 화면의 볼륨·화면 파트. **"움직임 줄이기"와 "글자 크기"는 이 플러그인에 없으므로** `settings.gd`에서 따로 구현해 같은 설정 씬에 섹션으로 붙인다(또는 `settings.cfg`와 별도 JSON으로 저장).

### 4.2 Dialogue Manager (MIT, 4.6+, GDScript/C#)
- 에디터에서 편집하는 분기 대화 애드온. 스크립트처럼 대화 작성, 번역 지원, 문법 검사, 상태 비저장 런타임, `DialogueLabel`(타이핑·일시정지·속도), `DialogueResponsesMenu`.
- 이 게임에서: 등불 시작 시 루미의 한 줄 안내, 승리/실패 대사, 첫 힌트 대사. 대사 파일은 `res://dialogues/*.dialogue`.
- 사용 순서: 애드온 설치 → `Project Settings → Plugins`에서 On → `DialogueManager` 오토로드·`DialogueResource` 생성 → `DialogueLabel` 노드에 대화 연결.
- **대안(더 단순):** v1은 대사 문구를 `stages.json`에 두고 Label/Tween으로 표시해도 된다. Dialogue Manager는 Phase 5에서 "대화 에셋 사용법"을 배우는 심화 단계로 도입.

### 4.3 Typewriter Dialogue Blips (MIT, 4.3+, AI 고지)
- 타자기 대화 상자에 스피커별 블립 소리(CC0 OGG 3개)를 재생하는 최소 예제(씬 1개 + GDScript 1개, Compatibility 렌더러, 플러그인 불필요). Dialogue Manager의 타이핑 효과에 블립 사운드를 붙일 때 참고/복사.

### 4.4 Fancy StyleBoxes (MIT, 4.4+) & @icons (MIT, 4.6+)
- Fancy StyleBoxes: StyleBoxFlat·StyleBoxTexture 장점을 합친 확장 StyleBox — 배경 텍스처 둥근 패널, 테두리 텍스처, 다중 테두리, 스쿼클·베벨·스쿱·노치 코너, 머티리얼(실험적). 플러그인 활성화 필요.
- @icons: 에디터 아이콘과 어울리는 700+ SVG 아이콘(16×16 그리드, 노드 타입별 색 변형). 프로젝트 루트/addons에 복사해 `TextureRect`·버튼 아이콘으로. 힌트(전구), 설정(톱니), 별, 잠금 아이콘 등에 사용.
- 라이선스: 둘 다 MIT.

### 4.5 ForgeJSONGD (MIT, 4.8+, AI 고지) — 선택 심화
- GDScript/C# 클래스를 한 줄로 JSON 사전·파일로 저장·복원. 중첩 객체·배열·딕셔너리·enum·상속·Vector2·Color·Transform3D 처리, JSON 스키마 검증·비교·패치, 선택적 암호화.
- 이 게임에서: Phase 3의 순수 JSON 세이브를 클래스 기반(`SaveData`)으로 리팩터링하고 싶을 때 교체. 글로벌 클래스로 등록되어 플러그인 활성화 불필요.

---

## 5. Phase 6 — 웹 내보내기 에셋

| 에셋 | 역할 | 사용 메모 |
| --- | --- | --- |
| **Greenlight – Export Toolkit for Godot** (MIT, 4.5.1+) | 웹 프리셋 자동 점검: 프리셋 생성·스레드 끔·`index.html` 이름·export templates 설치 확인·메인 씬·stretch·실행 테스트·zip | Phase 6에서 내보내기 전에 한 번 실행 |
| **Minimize Web Build** (MIT, 4.3+) | 내보낸 웹 빌드 파일 자동 최소화·압축 | 플러그인 활성화 후 Web 내보내기. 서버 gzip 미지원이어도 로딩 개선(평균 10~100%) |
| **Web Export Optimizer** (MIT, 4.7+) | 마지막 웹 내보내기를 범주별(텍스처·오디오·씬·폰트·3D)로 분석, 미압축 텍스처·의존성 없는 미사용 파일 표시, 안전 압축 원클릭 수정 | 내보내기 후 도크에서 확인 |
| **Web Export Doctor** (MIT, 4.7+) | Itch.io HTML5 제한(파일당 200MB·전체 500MB) 통과 여부 검사 | 수정은 하지 않고 보고만 함 |

> **용량 원칙:** 등불 6개 캠페인은 텍스트·코드·작은 벡터/픽셀 아트 중심이라 원본 PCK 10MB 이하가 충분히 가능하다. WAV 음악 번들(`Music Loops Mini Set` 422MB, `Sound FX Starter Pack` 187MB)은 통째로 넣지 않는다.

---

## 6. 라이선스·크레딧 정리 (크레딧 화면에 넣을 문구)

```
분수 젬 마스터 (Fraction Gems)
- 기반 템플릿: Starter Kit Match-3 by Kenney — MIT License (2D sprites & sound effects CC0)
- Saltmire Spark / Juice / Trail by saltmire — MIT License
- GodotX Label Up by Paulo Coutinho — MIT License
- PulseLite UI SFX by Bigshadex (https://bigshadex.itch.io/pulselite-ui-sfx-free), CC BY 4.0 (scripts MIT)
- Universal Transition Shader by Cashew OldDew — CC0 1.0
- Settings Menu Lite / Game Menu Kit Lite by eXiForever — MIT License
- Dialogue Manager by Nathan Hoad — MIT License
- Typewriter Dialogue Blips by yetiancai — MIT License (blip sounds CC0)
- Fancy StyleBoxes by MellowDye — MIT License
- @icons by Voxy — MIT License
- ChiptunePlayer by Kx Studios — MIT License
- gdfxr by Haoyu Qiu — MIT License
- Greenlight / Web Export Doctor / Web Export Optimizer / Minimize Web Build — MIT License
- Godot Engine © Juan Linietsky, Ariel Manzur and contributors — MIT License
```

- **AI 사용 고지 에셋**(Saltmire 3종, Label Up, PulseLite, Settings Menu Lite, Typewriter blips, ChiptunePlayer, Greenlight, Web Export Optimizer, Web Export Doctor, ForgeJSONGD): 제작자가 AI 활용을 고지한 에셋입니다. 학교·팀 정책에 따라 `docs/ASSETS.md`에 기록해 두면 됩니다.
- **CC BY 4.0**(PulseLite 소리): 출처 표시 필수 — 위 문구를 크레딧 화면과 README에 포함.
- **CC0 / MIT**: 자유 사용·수정·상업 이용 가능, 라이선스·저작권 표시 유지.
- **커스텀 라이선스 주의:** 이 게임의 계획에는 없지만, 나중에 Honeycrumb 같은 RAW Asset Store 픽셀 UI를 추가하면 원문 확인 필요.
