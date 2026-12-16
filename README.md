# 분수 젬 마스터 (Fraction Gems)

> 별빛 등대를 되살리는 **등치분수 매치-3 퍼즐** — Godot 4.8 · GDScript · 웹(Compatibility) · 한국어
> **웹에서 바로 플레이:** https://wbmaker2.github.io/fraction-gems/ · **소스:** https://github.com/WBmaker2/fraction-gems
> **현재 상태 (2026-12-17):** Phase 0~5 완료 + Phase 6 웹 빌드·자동 QA·증거·**GitHub Pages 공개 배포 완료**. 사람 대상 플레이테스트(3~5명)는 아직 하지 않았습니다.

---

## 한 줄 소개

보드에 흩어진 **분수 보석**을 바꿔(스왑), **크기가 같은 분수(등치분수)**를 한 줄로 이어 터뜨리며, 제한된 이동 안에 **등불 에너지**를 모아 등불을 하나씩 밝히는 매치-3 퍼즐입니다.

- **핵심 규칙:** 보석의 색·모양 = 분모, 숫자 = 분수 값. **분모가 다른 등치분수**를 이어야 에너지가 오릅니다(같은 분수만 이으면 점수만).
- **교과:** 초4~초6 수학 — 등치분수, 약분, 분수 크기 비교
- **분량:** 등불 6개 캠페인 · 등불 1개 2~4분 목표
- **기기:** PC 웹(키보드·마우스) + 태블릿 가로(터치)
- **기반:** Kenney **Starter Kit Match-3** (MIT / 아트 CC0) + 게임 필·UI 에셋

---

## 실행 방법

### Godot 에디터에서 실행

Godot 4.8에서 이 폴더의 `project.godot`을 열고 **F5**를 누릅니다. 메인 장면은 `scenes/title.tscn`입니다.

```bash
"/Volumes/ External Drive 256G/Download-Ex/Godot.app/Contents/MacOS/Godot" --editor --path "/Volumes/ External Drive 256G/Dev2/godot/fraction-gems"
```

### 웹 빌드 만들기

```bash
cd "/Volumes/ External Drive 256G/Dev2/godot/fraction-gems"
python3 tools/build_web.py
```

- 결과: `build/web/` (스레드 없는 WebGL2, `index.pck` 약 **1.13MB**, `index.wasm` 포함 전체 약 **31.99MB** / gzip 약 **10.13MB**)
- 글꼴은 Noto Sans KR에서 게임에 쓰인 글자만 추려 넣습니다. 문서·테스트·개발용 애드온은 빌드에서 제외합니다.
- 로컬 실행:

```bash
cd build/web
python3 -m http.server 8765 --bind 127.0.0.1
# 브라우저에서 http://127.0.0.1:8765/index.html 열기
```

### GitHub Pages 배포

```bash
bash tools/deploy_pages.sh
```

`build/web` 결과를 `gh-pages` 브랜치로 푸시합니다. 공개 주소: https://wbmaker2.github.io/fraction-gems/

---

## 조작

| 입력 | 동작 |
| --- | --- |
| 마우스 클릭 2회(인접한 두 보석) 또는 드래그 | 보석 스왑 |
| 터치 탭 2회 또는 드래그 | 보석 스왑 (태블릿 가로) |
| 방향키 → Enter | 파란 커서 이동 → 보석 선택 → 이웃 칸 선택으로 스왑 |
| `H` / `힌트` 버튼 | 유효한 혼합 등치 스왑 쌍 반짝 힌트 (10초 idle 자동 힌트도 있음) |
| `R` / `다시 시작` 버튼 | 현재 등불 다시 시작 |
| `Esc` / `일시정지` 버튼 | 일시정지 메뉴(계속하기·다시 하기·설정·등불 지도·타이틀) |
| `M` | 음소거 켜기/끄기 |

---

## 핵심 규칙 요약

- **값 비교:** `a.num * b.den == b.num * a.den` (정수 교차곱, 부동소수 금지)
- **매치:** 스왑 후 가로·세로 3개 이상 연속 + 모든 값이 같음. 매치 없으면 원위치(이동 미차감)
- **등치 에너지:** 제거 그룹에 **분모가 2종 이상**이면 제거 타일 수만큼 +1. 분모 1종뿐이면 0(점수만). 분모 3종 이상이면 +2 보너스. **에너지·삼색 보너스는 스왑 직후 첫 물결에서만** 오르고, 자동 연쇄는 점수만 오르며 최대 3물결까지 처리
- **승리:** 이동을 다 쓰기 전 등불 에너지 ≥ 목표. **패배:** 이동 0 & 에너지 < 목표 → 부족분·등치 예시 표시 → 2초 내 다시 하기
- **별:** 목표 달성 1★ / 남은 이동 2+ 또는 에너지 목표+4 2★ / 남은 이동 4+ 또는 에너지 목표+8 3★
- **세이브:** `user://fraction_gems_save.json` (등불별 기록·해금·도감), 손상 시 경고 후 기본값 복구
- **접근성:** 설정에서 움직임 줄이기(파티클·흔들림·히트스톱·플로팅 숫자 끔), 글자 크기 3단계(작게·보통·크게), 음소거, 볼륨·전체 화면·VSync
- 자세한 내용: [docs/learning-loop-contract.md](docs/learning-loop-contract.md), [docs/level-plan.md](docs/level-plan.md), [docs/phase3-gate.md](docs/phase3-gate.md)

---

## 문서 지도 (`docs/`)

| 문서 | 내용 |
| --- | --- |
| [intake.md](docs/intake.md) | 사용자 결정·기본값·학습 목표·제약·적합성 검사 |
| [design-brief.md](docs/design-brief.md) | 한 문장 요약, 동사, 루프 계약, 실패·보상, 공간, 아트 방향 |
| [learning-loop-contract.md](docs/learning-loop-contract.md) | 학습 루프 계약, 등치 에너지·점수·별, 우회·제거 검사, 전이 과제, 6가지 테스트 |
| [level-plan.md](docs/level-plan.md) | 등불 6개 데이터, 분모 색·모양 표, Teach-Test-Twist, 실패·힌트, 전이 |
| [technical-design.md](docs/technical-design.md) | 구조, 화면 흐름, 데이터 모델, 알고리즘, 연출·접근성, 웹 빌드, 테스트 |
| [asset-guide.md](docs/asset-guide.md) | 검토한 에셋의 역할·설치·사용법·라이선스 |
| [implementation-plan.md](docs/implementation-plan.md) | Phase 0~6 단계별 교재·게이트·진행 현황 |
| [phase3-gate.md](docs/phase3-gate.md) | Phase 3 게이트 실측 기록(등불 1~6 클리어, 우회 차단, 패배·힌트·세이브) |
| [playtest-script.md](docs/playtest-script.md) | 사람 대상 플레이테스트 관찰표·질문·6가지 테스트 증거표 |
| [PLAYTEST_RESULTS.md](docs/PLAYTEST_RESULTS.md) | 플레이테스트 현황(사람 테스트 미실시)과 내부 자동 QA 관찰 |
| [final-evidence.md](docs/final-evidence.md) | 최종 빌드·테스트·브라우저 QA·스크린샷 증거와 남은 위험 |
| [UPDATELOG.md](docs/UPDATELOG.md) | 날짜별 업데이트 내역 |
| [CHANGELOG.md](CHANGELOG.md) | 버전별 변경 이력 |

---

## 실제 사용한 에셋과 라이선스

| 에셋 | 쓰임 | 라이선스 |
| --- | --- | --- |
| **Starter Kit Match-3** by Kenney | 보드·스왑·낙하·기본 효과음·배경 | MIT (아트 CC0) |
| **Saltmire Spark** by saltmire | 타일 파열·등불 점화 파티클 (`feel.gd` 래퍼) | MIT |
| **GodotX Label Up** by Paulo Coutinho | 점수·등치 에너지·삼색 보너스·연쇄·무효 플로팅 텍스트 | MIT |
| **Saltmire Juice** by saltmire | 화면 흔들림·히트스톱·타일 플래시 (`feel.gd` 래퍼) | MIT |
| **PulseLite UI SFX** by Bigshadex | 버튼·보상·전환 UI 사운드 | 스크립트 MIT / 소리 CC BY 4.0 |
| **Universal Transition Shader** by Cashew OldDew | 타이틀·지도·게임 전환 | CC0 1.0 |
| **Settings Menu Lite** by eXiForever | `SettingsManager` (볼륨·전체 화면·VSync 저장) | MIT |
| **Typewriter Dialogue Blips** by yetiancai | 루미 타자기 대사 블립 소리 1개 | MIT (소리 CC0) |
| **@icons** by Voxy | UI 아이콘 SVG 13종 | MIT |
| **Noto Sans KR** by Google | 한글 UI 글꼴 (웹 빌드에서 서브셋) | SIL OFL 1.1 |
| 직접 합성한 배경 음악 | 별빛 등대 앰비언트 루프(`sounds/lighthouse_theme.mp3`) | 이 프로젝트 오리지널 |

- **PulseLite UI SFX by Bigshadex** (https://bigshadex.itch.io/pulselite-ui-sfx-free) — **CC BY 4.0**. 크레딧 화면과 `CREDITS.md`에 출처를 표시했습니다.
- AI 활용 고지 에셋: Saltmire Spark·Juice, GodotX Label Up, PulseLite UI SFX, Settings Menu Lite, Typewriter Dialogue Blips.
- 계획에 있었지만 채택하지 않은 것: Dialogue Manager(대안 5.3: 루미 Label+타자기+블립), Fancy StyleBoxes(공통 `UiKit` StyleBoxFlat), Saltmire Trail, gdfxr/ChiptunePlayer(직접 합성 BGM), Greenlight/Web Export Optimizer/Doctor/Minimize Web Build(전용 `tools/build_web.py`로 클린 복사·글꼴 서브셋·크기 점검), 특수 보석(4.9 스트레치). 자세한 라이선스 원문은 각 `addons/<이름>/` 폴더에 있습니다.

---

## 폴더 구조

```
fraction-gems/
├─ project.godot · export_presets.cfg
├─ scenes/      title.tscn · lantern_map.tscn · main.tscn · settings.tscn · credits.tscn · tile.tscn
├─ scripts/     main.gd · title.gd · lantern_map.gd · match_rules.gd · frac.gd · save_game.gd
│               stage_data.gd · feel.gd · lumi.gd · user_settings.gd · scene_transition.gd · audio.gd …
├─ data/        stages.json (등불 6개) · updates.json (업데이트 내역)
├─ addons/      saltmire_spark · saltmire_juice · godotx_label_up · pulselite_ui · settings_menu · godot_ai(개발용)
├─ shaders/     universal_transition.gdshader
├─ art/icons/   @icons SVG 13종
├─ assets/fonts/ NotoSansKR-Regular.ttf (+ OFL)
├─ sounds/      템플릿 효과음 · dialogue_blip.ogg · lighthouse_theme.mp3
├─ tests/       test_fraction.gd (5) · test_match_rules.gd (35) · test_save_game.gd (33)
├─ tools/       build_web.py · deploy_pages.sh
├─ docs/        설계·게이트·QA 문서와 screenshots/
└─ build/web/   웹 빌드 결과 (git 제외)
```

---

## 테스트

```bash
for t in test_fraction.gd test_match_rules.gd test_save_game.gd; do
  "/Volumes/ External Drive 256G/Download-Ex/Godot.app/Contents/MacOS/Godot" --headless \
    --path "/Volumes/ External Drive 256G/Dev2/godot/fraction-gems" -s "res://tests/$t"
done
```

- 현재 결과: `test_fraction` 5/5 · `test_match_rules` 35/35 · `test_save_game` 33/33
- 브라우저 QA·스크린샷·남은 위험: [docs/final-evidence.md](docs/final-evidence.md)

---

## 라이선스와 크레딧

- 기반 템플릿: **Starter Kit Match-3** by Kenney — MIT License (2D sprites & sound effects CC0)
- 전체 사용 에셋·라이선스·AI 고지: [CREDITS.md](CREDITS.md) 및 게임 안 `크레딧` 화면
- 업데이트 내역: [docs/UPDATELOG.md](docs/UPDATELOG.md) · 게임 안 `업데이트 내역` 화면
