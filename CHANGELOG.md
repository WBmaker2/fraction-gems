# 변경 이력 (CHANGELOG)

## v0.3.3 — 2026-12-17 (GitHub 공개 배포)

### 추가·변경
- GitHub 공개 저장소 `WBmaker2/fraction-gems` 생성·`main` 푸시
- `tools/deploy_pages.sh`: 웹 빌드 후 `gh-pages` 브랜치로 배포하는 스크립트 추가
- GitHub Pages를 `gh-pages` 루트로 설정, 공개 주소 **https://wbmaker2.github.io/fraction-gems/**
- `data/updates.json`에 v0.3.3 배포 소식 추가, `README.md`·`docs/final-evidence.md`·`docs/implementation-plan.md`의 배포 상태 갱신

### 확인
- `https://github.com/WBmaker2/fraction-gems` 공개 저장소·`main` 브랜치 확인
- `gh-pages` 배포 후 https://wbmaker2.github.io/fraction-gems/ 에서 `index.html`·`index.pck`·`index.wasm` HTTP 200 및 타이틀·한글 글꼴 로드 확인
- 사람 대상 플레이테스트(3~5명)는 미실시

## v0.3.2 — 2026-12-16 (Phase 6 — 웹 빌드·QA·증거)

### 추가·변경
- `export_presets.cfg`: Web 프리셋(스레드 없음, HTML5 캔버스 포커스, 데모 제외)
- `tools/build_web.py`: 런타임만 클린 복사, 에디터 전용 설정 제거, Noto Sans KR 글리프 서브셋(9.9MB→143KB), Web 내보내기, `lang="ko"`, 크기·gzip 리포트
- `docs/final-evidence.md`: 빌드 크기·테스트·Godot 런타임 QA·브라우저/태블릿 QA·6.3 체크리스트·남은 위험
- `docs/PLAYTEST_RESULTS.md`: 사람 플레이테스트 미실시 상태와 내부 QA 관찰, 플레이어 기록표 템플릿
- `docs/screenshots/`: `title.png`, `gameplay-lantern1.png`, `result-win.png`, `tablet-1024x768.png`
- `CREDITS.md`, `README.md`, `data/updates.json`, `docs/implementation-plan.md` 갱신

### 확인
- 웹 빌드: `index.pck` **1133.8KB**(gzip 0.99MB), 전체 **31.99MB**(gzip 10.13MB), `wasm` 31.26MB(gzip 9.08MB)
- 브라우저(ego-browser, 로컬 `http.server`):
  - 1280×720 데스크톱: 타이틀→시작→등불 1→키보드만으로 클리어(8/8, ★★★, 710점)→다음 등불 2→Esc 일시정지→등불 지도→새로고침 후 세이브 유지
  - 1024×768 태블릿 터치: 지도→등불 1 다시 도전→탭 두 번으로 클리어(8/8, ★★★, 890점), 4:3 배치 겹침 없음
- `test_fraction` 5/5 · `test_match_rules` 35/35 · `test_save_game` 33/33
- **미실시:** 사람 대상 플레이테스트(3~5명), 공개 배포

## v0.3.1 — 2026-12-16 (Phase 5 — 설정·접근성·대화·크레딧)

### 추가·변경
- `scripts/user_settings.gd`(`SettingsData` 자동 로드): `움직임 줄이기`·`글자 크기 3단계(작게 0.9·보통 1.0·크게 1.15)`·`음소거`를 `user://fraction_gems_prefs.cfg`에 저장, 전역 `M` 키 음소거, 글자 크기 일괄 적용
- `scripts/settings_panel.gd` + `scenes/settings.tscn`: SettingsManager 기반 전체·배경 음악·효과음 볼륨, 전체 화면, VSync + 음소거·움직임 줄이기·글자 크기, 기본값 복원·저장하고 닫기
- `scripts/credits_panel.gd` + `scenes/credits.tscn`: 사용 에셋·라이선스(PulseLite CC BY 4.0 포함)와 `data/updates.json` 기반 업데이트 내역 탭, `Esc`/닫기
- `scripts/main.gd`:
  - 루미 타자기 대사(시작 안내·무효 스왑·승리·패배) + `sounds/dialogue_blip.ogg` 블립(대안 5.3, Dialogue Manager 미사용)
  - 일시정지 오버레이(`Esc`/`일시정지` 버튼): 계속하기·다시 하기·설정·등불 지도·타이틀
  - 마우스 클릭 2회 스왑·드래그 스왑·드래그와 클릭 구분, 방향키+Enter 보드 조작(파란 커서 링), 탭/터치 스왑
  - `Feel` 사운드·파티클·플로팅 텍스트·흔들림·히트스톱 연결, HUD 바, 결과 카드, `다음 등불` 버튼
  - `Camera2D` 기준점·보드 세로 중심을 1280×720 기준으로 고정해 4:3 태블릿에서 HUD·보드·버튼 정렬
- `scripts/lantern_map.gd`: 타이틀·설정·크레딧 버튼, 전환·Feel 연결, 카드 행 간격 보정, 도감 아이콘
- `scripts/tile.gd`: 키보드 커서 링
- `art/icons/` @icons SVG 13종, `sounds/dialogue_blip.ogg`

### 확인
- 설정: Master 70%·Music 40%·SFX 80%·음소거·움직임 줄이기·글자 크기 2 저장 → `fraction_gems_prefs.cfg` 확인, 타이틀 글자 68→78, `Feel.effects_on()=false`; 기본값 복원 후 복귀
- `M` 키 Master 버스 음소거 on/off
- 일시정지 오버레이·설정 열기/닫기 포커스 복귀·계속하기 확인
- 키보드만으로 등불 1 클리어(방향키 6회+Enter 2회), 브라우저 1024×768 터치로 등불 1 클리어
- `docs/final-evidence.md`·`CREDITS.md`·README 갱신

## v0.3.0 — 2026-12-16 (Phase 4 — 손맛·프레젠테이션)

### 추가·변경
- 애드온 설치·자동 로드: Saltmire Spark, GodotX Label Up, Saltmire Juice, PulseLite UI Sounds, Settings Menu Lite(SettingsManager)
- `scripts/feel.gd`(`Feel` 자동 로드): Spark·GodotxLabelUp·Juice·PulseLiteUI API를 감싸는 유일한 래퍼. `움직임 줄이기`면 파티클·흔들림·히트스톱·플래시·플로팅 텍스트 끔
- `scripts/lumi.gd`(`Lumi`): 코드 벡터 등불 요정 — idle/think/cheer/worry 표정·둥둥·점프·기울임
- `scripts/title.gd` + `scenes/title.tscn`: 별빛 등대 배경·타이틀·`시작`(다음 등불 추천, 펄스 링)·`등불 지도`·`설정`·`크레딧`·`업데이트 내역`
- `scripts/ui_kit.gd`·`scripts/pulse_ring.gd`: 공통 팔레트·패널/버튼 스타일·아이콘·주 버튼 금빛 펄스 링
- `scripts/scene_transition.gd` + `shaders/universal_transition.gdshader`: Universal Transition Shader(시계형) 전환, 전환 중 입력 차단, reduced motion 시 짧은 페이드
- `scripts/audio.gd`: SFX·Music 버스, 첫 입력에 시작하는 직접 합성 앰비언트 BGM `sounds/lighthouse_theme.mp3`
- `scenes/main.tscn`: `Camera2D` 추가, `scripts/main.gd`: Feel 호출(타일 파열·그룹 히트·연쇄·등불 점화 confetti/흔들림/히트스톱/사운드), 점수·등치·삼색·연쇄·무효 플로팅 텍스트, HUD 바, 결과 카드, `다음 등불` 버튼, 루미·대사 패널
- `scripts/lantern_map.gd`: 타이틀·설정·크레딧 버튼, 전환 적용, 카드 버튼 44px
- `project.godot`: 메인 장면 `scenes/title.tscn`, 자동 로드·플러그인·Noto Sans KR 기본 글꼴, 기본 지우기 색

### 확인
- `feel.gd` 밖에서 Spark·GodotxLabelUp·Juice·PulseLiteUI API 직접 호출 0건
- 타이틀→시작→등불 1→키보드 클리어→결과 카드(`다시 하기` 기본 포커스·`다음 등불 2`)→등불 2→일시정지→지도→타이틀 흐름 확인
- 실제 플레이 중 오류·경고 0, 연쇄 3물결·cascade cap 동작 유지

## v0.2.11 — 2026-12-16 (Phase 3 게이트 통과 — 같은 분모 우회 차단·연쇄 상한)

### 추가·변경
- `scripts/match_rules.gd`: `score_groups(groups, board, chain = 1, energy_enabled = true)`
  - `energy_enabled=false`(자동 연쇄 물결)이면 혼합 그룹 수만 세고 에너지·삼색 보너스 0, 점수만 계산
- `scripts/main.gd`
  - 스왑 직후 첫 물결(`combo_count == 1`)에서만 에너지·삼색 보너스 계산, 자동 연쇄는 점수만
  - 연쇄 물결 피드백 `연쇄 ×N · 점수만`
  - `MAX_CASCADE_WAVES = 3` 상한, `_settle_cascade_board()`로 3물결 뒤 남은 매치를 점수·에너지 없이 안정 보드로 정리
- `tests/test_match_rules.gd`: 자동 연쇄 물결(일반·삼색) 에너지 0·보너스 0·점수만 검사 추가
- `docs/learning-loop-contract.md`, `docs/level-plan.md`, `docs/technical-design.md`, `README.md`: 에너지·연쇄 규칙과 Phase 3 완료 상태 갱신
- `docs/phase3-gate.md`: 게이트 항목별 실측 증거·남은 위험 기록

### 확인
- 등불 1~6 실제 규칙 클리어: 1·2·2·4·6·6수, 모두 ★★★·힌트 0회, `밝힌 등불 6 / 6`, `분수 도감 10 / 11`
- 같은 분모 전용: 등불 1 7수 뒤 에너지 0/8, 등불 2 1수 뒤 에너지 0/12 → 남은 유효 이동이 모두 혼합 등치라 목표 도달 불가
- 패배 원인·`다시 하기` 기본 포커스·자동 힌트(10초 idle, `hints_used=1` 저장)·세이브 동작 확인
- `test_match_rules` 35/35, `test_save_game` 33/33, `test_fraction` 5/5 통과, 게임 로그 오류·경고 0
- 검증용 임시 세이브 삭제 후 사용자 세이브 보존 확인

## v0.2.10 — 2026-12-16 (Phase 3 Step 3.8 — 분수 도감)

### 추가·변경
- `scripts/match_rules.gd`: `families_in_groups(groups, board)` — 분모 2종 이상이 섞인 등치 그룹의 기약분수 가족 키 추출(같은 분모 그룹 제외, 인접해 합쳐진 그룹은 가족별 판정)
- `scripts/save_game.gd`: `discover_family(key)` — 처음 발견한 가족만 `discovered_families`에 추가하고 즉시 저장
- `scripts/main.gd`: 점수 물결마다 새 가족을 도감에 등록하고 콘솔에 `도감 발견: <가족> 가족` 출력
- `scripts/lantern_map.gd`: `분수 도감 N / 11` 버튼과 4열×3행 도감 모달
  - 발견 카드: `1/2 가족`·`1/2 · 2/4 · 3/6 · 4/8`·`발견 완료`
  - 미발견 카드: `??? 가족`·`· · ·`·`아직 발견하지 못했어요`
  - `닫기` 버튼·`Esc` 닫기, 열기/닫기 시 포커스 이동
- `tests/test_match_rules.gd`, `tests/test_save_game.gd`: 도감 테스트 추가
- `README.md`, `docs/implementation-plan.md`: 진행 현황 갱신

### 확인
- 지도 `분수 도감 0 / 11`, 모달 11장 미발견 → 혼합 등치 스왑 후 `discovered_families=["1/2"]`·저장 JSON 반영·콘솔 `도감 발견: 1/2 가족`
- 지도 `분수 도감 1 / 11`, FamilyCard6 `1/2 가족`·`1/2 · 2/4 · 3/6 · 4/8`·`발견 완료`, 나머지 10장 `??? 가족`
- 게임 종료·재실행 후 도감 상태 유지
- `test_match_rules` 33/33, `test_save_game` 33/33, `test_fraction` 5/5 통과

## v0.2.9 — 2026-12-16 (Phase 3 Step 3.7 — 로컬 JSON 세이브·복원)

### 추가·변경
- `scripts/save_game.gd`
  - `user://fraction_gems_save.json`에 `version: 1` · `unlocked_lantern` · `lanterns`(등불별 `cleared`·`stars`·`best_score`·`best_moves_left`·`hints_used`) · `discovered_families` 저장
  - 시작 시 `_ready()`에서 자동 복원, 힌트·클리어·실패 직후 즉시 저장
  - `save_path` 속성으로 저장 경로 지정 가능(테스트용)
  - 파일 없음 → 기본값, JSON 문법 오류·지원하지 않는 버전 → 경고 후 기본값 복구, 잘못된 필드 → 경고 후 범위/기본값 보정
- `scripts/main.gd`: 패배 결과 표시 시 `SaveGame.save_progress()` 호출
- `tests/test_save_game.gd`: 저장·복원·손상 복구 자동 테스트 27개 추가
- `README.md`, `docs/implementation-plan.md`: 진행 현황 갱신

### 확인
- 클리어(★★★, 점수 2640, 남은 이동 15, 힌트 2회) 후 게임 종료·재실행 → 지도 카드 `★★★·최고 점수 2640점·다시 도전`, 등불 2 해금, `hints_used=2` 유지
- 등불 2 패배 결과에서 `last_save_ok=true`, 세이브 파일 수정 시각 갱신·JSON 유효
- `{ broken json` 재실행 → 경고 1줄과 기본값 복구, 다음 힌트 저장으로 정상 JSON 재생성, 원래 세이브 복원 후 별·점수·해금 유지
- `test_save_game` 27/27, `test_fraction` 5/5, `test_match_rules` 28/28 통과

## v0.2.8 — 2026-12-16 (Phase 3 Step 3.6 — 결과 오버레이)

### 추가·변경
- `Main/UI`에 `RetryButton`(다시 하기) · `ResultMapButton`(등불 지도) 추가(평소 숨김), `ResultLabel` 영역 확장(90,170~1190,466, 글자 32)
- `scripts/main.gd`
  - `same_only_lines`: 해소 물결마다 `result.same_only_groups` 누적, 판 시작 시 초기화
  - 승리 오버레이: `승리! 등불을 밝혔어요` + 별(`★★★`) + `등불 에너지 N / 목표 · 점수 S · 남은 이동 M`
  - 패배 오버레이: `아깝다! 등불 에너지 D 부족` + 에너지/점수 + `같은 분수만 이은 라인 L회 (에너지 0)` + `힌트: <fail_hint>`
  - 결과 표시 시 두 버튼 표시, `다시 하기`에 `grab_focus()` 기본 포커스
  - `RetryButton` → `_restart_game()`, `ResultMapButton` → `_go_to_map()` 연결

### 확인
- 승리 오버레이(에너지 8/8, 점수 50, 남은 이동 15, ★★★): `다시 하기` 기본 포커스 확인
- 실제 `Enter` 키로 재시작: **220ms** 만에 새 인스턴스, 이동 16·에너지 0·점수 0·오버레이 숨김
- 패배 오버레이: `아깝다! 등불 에너지 5 부족`, `같은 분수만 이은 라인 3회 (에너지 0)`, `fail_hint`, 두 버튼, `다시 하기` 기본 포커스 확인
- `ResultMapButton` 신호로 등불 지도 이동 확인
- `test_fraction` 5/5, `test_match_rules` 28/28 통과, 오류/경고 없음

## v0.2.7 — 2026-12-16 (힌트 제시 시간 10초로 변경)

### 변경
- `scripts/main.gd`: `HINT_IDLE_SECONDS` 7.0 → **10.0** (사용자 요청)
  - 클릭·드래그·키·터치가 없으면 10초 뒤 자동 힌트 표시
  - 단순 커서 이동(hover)은 기존처럼 대기 시간을 초기화하지 않음

### 확인
- `HINT_IDLE_SECONDS = 10` 확인
- `idle_time=9.3`에서 0.3초 뒤(9.62)에는 힌트 미표시, 10초 경과 후 자동 힌트 로그와 HUD 문구 표시

## v0.2.6 — 2026-12-16 (힌트 자동 표시 수정)

### 수정
- `scripts/main.gd` `_input()`: 버튼 없는 단순 마우스 커서 이동(hover, `InputEventMouseMotion` with `button_mask == 0`)은 힌트 대기 타이머 `idle_time`을 초기화하지 않도록 변경
  - 클릭·드래그(마우스 버튼 누름)·키 입력·터치는 기존처럼 `idle_time`을 0으로 초기화
  - 이제 커서를 조금 움직여도 7초 동안 클릭·드래그·키 입력이 없으면 자동 힌트가 뜸

### 확인
- `idle_time = 6.0`에서 버튼 없는 마우스 motion 주입 → `idle_time`이 0으로 리셋되지 않고 6.18로 증가
- 잠시 뒤 자동 힌트 로그 `hint #3 from_failure=false pair=(2, 4)-(3, 4) family=1/2`와 HUD 문구 표시
- 빈 곳 마우스 클릭 후 `idle_time = 0.1`로 초기화 확인

## v0.2.5 — 2026-12-16 (Phase 3 Step 3.5 — 힌트 시스템)

### 추가
- `scripts/tile.gd`: `show_hint(duration)` 및 민트색(`#7ef0c0`) 펄스 링 렌더링, 선택 펄스와 함께 동작하도록 `_process` 확장
- `scripts/main.gd`
  - 7초 idle(`HINT_IDLE_SECONDS = 7.0`) 시 혼합 등치(에너지 > 0) 유효 스왑 쌍을 골라 0.8초 힌트 링 표시
  - 무효 스왑 2회 연속 시 `invalid_streak`로 감지해 가족 이름 포함 힌트 문구 표시
  - `힌트` 버튼(`Main/UI/HintButton`)과 `H` 키로 즉시 힌트 요청
  - 모든 입력·스왑·게임오버 시 idle 타이머 초기화
  - 힌트 사용 시 `hints_used`와 `SaveGame.record_hint(id)` 증가
- `scripts/save_game.gd`: 레코드에 `hints_used` 추가, `record_hint(id)` 추가

### 확인
- idle 힌트: `(2,4)=6/8`·`(3,4)=1/2` 민트 링 + `힌트: 반짝이는 두 보석을 바꿔 보세요!`, 로그 `hint #N from_failure=false pair=(2, 4)-(3, 4) family=1/2`
- 무효 스왑 2회 연속: 1회차 `invalid_streak=1`·이동 16 유지 → 2회차 `힌트: 1/2 가족 — 반짝이는 두 보석을 이어 보세요!`·힌트 타일 2개 강조
- `힌트` 버튼: `hints_used`·레코드 `hints_used` 증가, 힌트 타일 2개 표시
- 오류/경고 없음

## v0.2.4 — 2026-12-16 (Phase 3 Step 3.4 — 등불 지도·해금·별·최고 점수)

### 추가
- `scenes/lantern_map.tscn` + `scripts/lantern_map.gd`
  - 6개 등불 카드(3×2): 제목, 보드·이동·목표, 별 1~3, 최고 점수, 도전 버튼
  - 해금 등불만 `도전하기`/`다시 도전` 활성화, 잠긴 등불은 `잠금` 비활성화 + 안내 문구
  - 진행 표시 `밝힌 등불 N / 6`, 카드 선택 시 `SaveGame.selected_lantern_id` 저장 후 `main.tscn` 이동
- `scripts/save_game.gd` (자동 로드 `SaveGame`) — 현재는 세션 메모리
  - `unlocked_lantern`, `lanterns` 기록(`cleared`, `stars`, `best_score`, `best_moves_left`), `selected_lantern_id`
  - `record_clear()`: 별·최고 점수 갱신 및 다음 등불 해금(최대 6)
- `scripts/main.gd`
  - 시작 시 `SaveGame.selected_lantern_id` 우선 사용(없으면 `start_lantern_id`)
  - `Main/UI/MapButton`(등불 지도) 추가, `_go_to_map()`로 지도 이동
  - 승리 시 `MatchRules.stars_for()`로 별 계산, `SaveGame.record_clear()` 기록, 결과 문구에 별·남은 이동 표시
- `scripts/match_rules.gd`: `stars_for(energy, goal, moves_left)` 추가 및 테스트 6개 추가
- `project.godot`: 메인 장면 `res://scenes/lantern_map.tscn`, `SaveGame` 자동 로드 등록

### 확인
- 첫 실행: 등불 1만 활성화, 등불 2~6 잠금
- 등불 1 승리(★★★, 점수 930) 후: `unlocked_lantern=2`, 지도에 등불 1 `★★★·최고 점수 930점·다시 도전`, 등불 2 `도전하기` 활성화, 등불 3~6 잠금
- 등불 2 선택 시 7×7·이동 18·목표 12로 시작
- `test_match_rules` 28/28, `test_fraction` 5/5 통과

## v0.2.3 — 2026-12-16 (Phase 3 Step 3.3 — stage_data 로더 + 등불 1~6)

### 추가
- `scripts/stage_data.gd` (`class_name StageData`)
  - `load_all(path)`: `stages.json` 파싱·정규화, 파일/JSON 오류 시 경고 후 빈 배열
  - `load_lantern(id, path)`: id로 등불 검색, 없으면 경고 후 기본 등불
  - 누락/잘못된 필드 기본값 보완, 알 수 없는 필드·잘못된 타일 경고 처리
- `data/stages.json`: 등불 1~6 데이터
  - 1 첫 등불 — 반의 얼굴들: 7×7, 16수, 목표 8, 타일 7종
  - 2 두 번째 등불 — 4분의 가족: 7×7, 18수, 목표 12, 타일 11종
  - 3 세 번째 등불 — 3분의 1과 6분의 1: 7×7, 18수, 목표 14, 타일 12종
  - 4 네 번째 등불 — 세 색 등치: 8×8, 20수, 목표 18, 타일 12종
  - 5 다섯 번째 등불 — 5와 10: 8×8, 20수, 목표 18, 타일 14종
  - 6 별빛 등대 — 도전: 8×8, 18수, 목표 24, 타일 26종
  - 각 등불에 `teach`, `seed`(101~106), `fail_hint`, 가중치 포함
- `scripts/main.gd`
  - `start_lantern_id`(기본 `lantern-1`), `load_stage(id)`, `_apply_stage(stage)` 추가
  - 보드 크기·이동 수·목표 에너지·시드·타일 풀·`fail_hint`를 등불 데이터에서 적용
  - 초기 보드 생성·보충(`_pick_stage_tile`)·자동 셔플이 등불 타일 가중치 사용

### 결정·조정
- 분모 9 타일(`3/9`, `6/9`)은 학습 루프 계약 §3.1의 분모 집합과 보석 8종 표를 지키기 위해 제외하고 등불 3 `teach` 문장을 조정
- Phase 2 플레이테스트의 연쇄 폭주를 줄이기 위해 등불 1 가중치를 가족별 균형(반 12 / 4분의 가족 8 / 4분의 3 가족 8)으로 조정, 등불 2~6도 가족 균형 가중치 적용

### 확인
- `StageData.load_all()` 6개 등불 로드
- 6개 등불 각각 보드 7×7/8×8, 이동 16/18/18/20/20/18, 목표 8/12/14/18/18/24, 타일 7/11/12/12/14/26종, 초기 매치 0, 유효 이동 33/17/16/28/11/5
- 등불 5 실제 스왑 후 이동 19·에너지 5/18·점수 70, 보충 타일 풀 유지, 오류 없음

## v0.2.2 — 2026-12-16 (Phase 3 Step 3.2 — score_groups 확정·에너지 0 표시)

### 추가·변경
- `Main/UI/FeedbackLabel` HUD 추가 (HUD 아래·보드 위, 가운데 정렬)
  - 같은 분모 그룹만 있는 물결: 회색 `에너지 0 · 점수만`
  - 혼합 분모 그룹: 초록 `등치 에너지 +N`
  - 분모 3종 이상: `등치 에너지 +N · 삼색 등치 보너스 +2!`
  - 같은 분모 그룹이 함께 있으면 `(같은 분모 라인은 에너지 0)` 덧붙임
- `scripts/main.gd`: 매 물결 결과로 `FeedbackLabel` 갱신, 콘솔에 `에너지 0 · 점수만 | 같은 분모 라인 N개, 점수 +X` 출력, `_ready`·`handle_swap_logic`에서 feedback 초기화
- `tests/test_match_rules.gd`: 같은 분모 그룹 + 혼합 그룹이 함께 있는 물결 검사 추가 (energy 3, mixed 1, same_only 1, score 80)

### 확인
- `1/4, 1/4, 1/4` 같은 분모 스왑: HUD `등불 에너지 0 / 8`, `점수 30`, `에너지 0 · 점수만`, 이동 15 → 연쇄 없이 종료 시 최종 에너지 0·점수 30
- `1/2, 2/4, 3/6` 삼색 스왑: HUD `등불 에너지 5 / 8`, `점수 80`, `등치 에너지 +5 · 삼색 등치 보너스 +2!`
- `test_match_rules` 22/22, `test_fraction` 5/5 통과, 오류 없음

## v0.2.1 — 2026-12-16 (Phase 3 Step 3.1 — 최종 보석 8종 그리기)

### 변경
- `scripts/tile.gd`
  - 분모별 색·모양 8종: 2 파랑 다이아몬드, 3 초록 삼각형, 4 빨강 정사각형, 5 청록 오각형, 6 보라 육각형, 8 주황 별, 10 분홍 원, 12 금갈색 마름모 (미등록 분모는 회색 원)
  - 큰 분수 숫자 + 가로선 + 흰색 테두리, 두 자리 숫자(10/12·11/12 등)는 자동으로 글자 크기·선 길이 축소
  - 선택 시 금색 테두리 펄스 링(`set_selected`, `_process`에서 `sin` 펄스)
- `scripts/main.gd`
  - `_on_tile_pressed`에서 선택 타일 표시(이전 선택은 해제), `_set_tile_selected()` 추가
  - `calculate_swipe`·`_show_result`에서 선택 해제

### 확인
- 8종 분모 갤러리 보드: 모양 점 개수(4, 3, 4, 5, 6, 16, 원, 4)와 색상 코드 8종 일치, `9/10`, `10/12`, `11/12` 표시 정상
- 선택 펄스: `is_selected=true`, `_process` 동작, 금색 링 표시 확인 → 해제 후 `is_selected=false`, `processing=false`
- 일반 보드: 64칸, 초기 매치 0, 유효 이동 48, 오류 없음

## v0.2.0 — 2026-12-16 (Phase 2 Step 2.7 — 그레이박스 3판 플레이·Phase 2 완료)

### 문서
- `docs/graybox-playtest.md` 추가: 그레이박스 3판 플레이 기록, 재시도 시간, 관찰·문제점, Phase 2 게이트 체크
  - 1판: 1수, 14연쇄, 에너지 92/8, 점수 11030, 승리
  - 2판: 무효 스왑 1회(이동 미차감·원위치 확인) 후 1수, 11연쇄, 에너지 68/8, 점수 4750, 승리
  - 3판: 4수, 최대 5연쇄, 에너지 17/8, 점수 700, 승리
  - `R` 재시작: 209ms·217ms, 상태 초기화 확인
- Phase 2 기능 게이트 통과 표시 (`docs/implementation-plan.md`, `README.md`)

### 발견·다음 조치
- 더미 분수 풀의 `1/2` 값 비중이 50%라 1~2수 만에 11~14연쇄가 터지는 **연쇄 폭주/난이도 붕괴 위험** 발견
- 자연 패배는 3판에서 재현되지 않음 (패배 결과·재시도 자체는 Step 2.5에서 확인)
- Phase 3에서 7×7 보드·`stages.json` 타일 가중치·목표 에너지·이동 수·연쇄 안전장치를 최우선으로 조정

## v0.1.11 — 2026-12-15 (Phase 2 Step 2.6 — 막힌 보드 검사와 자동 셔플)

### 추가
- `scripts/main.gd`
  - `_generate_fraction_board(seed_base)`: 현재 4종 더미 풀로 안정 보드 생성 (최대 10개 시드 재시도)
  - `_shuffle_board()`: 막힌 보드일 때 새 안정 보드로 값을 다시 배정, 타일 팝 인 애니메이션, 0.4초 대기
  - `process_board_state()` 종료 시 게임오버가 아니고 `MatchRules.find_valid_moves(grid)`가 비어 있으면 자동 셔플
  - 셔플 중 이동 수·점수·에너지 유지, `shuffle_count` 증가, 콘솔 로그 `board blocked: auto shuffle #N (moves unchanged=M)`
  - `setup_grid_array()`도 `_generate_fraction_board()`를 사용하도록 정리

### 확인
- 64칸 모두 서로 다른 분수인 막힌 보드: 매치 그룹 0, 유효 이동 0
- `process_board_state(true)` 호출 후: `shuffle_count = 1`, 유효 이동 41, 매치 그룹 0, 타일 64개(분수 4종 풀)
- 이동 7·에너지 2·점수 200 그대로 유지, `is_swapping = false`, 오류 없음
- `test_fraction` 5/5, `test_match_rules` 21/21 통과

## v0.1.10 — 2026-12-15 (Phase 2 Step 2.5 — 이동 수·점수·에너지·승패·재시작)

### 추가
- `Main/UI` HUD: `MovesLabel`(이동 16), `EnergyLabel`(등불 에너지 0 / 8), `ScoreLabel`(점수 0), `RestartButton`(다시 시작 (R)), `ResultLabel` + `ResultBackdrop`(승리/패배 결과)
- 게임 상태: `moves_left`, `goal_energy`, `score`, `energy`, `is_game_over` (`START_MOVES = 16`, `GOAL_ENERGY = 8`)
- 유효 스왑 시 이동 수 -1, 해소 물결마다 `MatchRules.score_groups()`의 점수·에너지 누적 및 HUD 갱신
- 해소 종료 후 승리(`energy >= goal_energy`) / 패배(`moves_left <= 0`이고 에너지 부족) 판정과 결과 문구 표시
- 무효 스왑은 이동 수 미차감 유지
- `R` 키와 `다시 시작` 버튼으로 `reload_current_scene()` 즉시 재시작
- `setup_grid_array()`가 `MatchRules.generate_board(..., seed 101)`로 초기 3연속 없음·유효 이동 존재 보장 보드를 생성 (초기 정리 중 점수 미지급·입력 잠금)

### 확인
- 초기 보드: 매치 그룹 0개, 유효 이동 48개, HUD `이동 16 / 등불 에너지 0 / 8 / 점수 0`
- 무효 스왑 후 이동 16 유지
- `1/2, 2/4, 1/2` 유효 스왑 후 이동 15, 에너지 3/8, 점수 50
- 승리 조건: `승리! 등불 에너지 8 / 8 · 점수 100`, 결과 배경 표시
- 패배 조건: `패배 — 등불 에너지 5 부족 (3 / 8) · 점수 50`, 결과 배경 표시
- `R` 키·버튼 신호 재시작: 새 장면 인스턴스, 이동 16·에너지 0·점수 0·결과 숨김
- `test_fraction` 5/5, `test_match_rules` 21/21 통과, 오류 없음

## v0.1.9 — 2026-12-15 (Phase 2 Step 2.4 — 새 매치 규칙을 스왑·해소 루프에 연결)

### 변경
- `scripts/main.gd`
  - 기존 `find_matches()` 제거, `MatchRules.find_match_groups(grid)`로 매치 판정
  - `process_board_state()`: 그룹별 타일 제거(교차점 중복 제거) → 낙하 → 보충 → 재탐지 연쇄 반복
  - 매 물결마다 `MatchRules.score_groups(groups, grid, combo_count)` 결과를 콘솔에 출력 (`combo`, `groups`, `energy`, `bonus`, `score`, `mixed`, `same_only`)
  - 무효 스왑 시 원위치 복귀 + 두 타일 회전 흔들림 `_shake_tiles()` 추가

### 확인
- 무효 스왑: 보드 변화 없음, 흔들림 중 회전 0.08rad, `is_swapping = true` → 0.3초 뒤 정상 복귀
- 유효 스왑 `1/2, 2/4, 1/2`: 3칸 제거 후 `combo=1 groups=1 energy=3 bonus=0 score=50 mixed=1 same_only=0`
- 이어진 연쇄: `combo=2 groups=1 energy=0 bonus=0 score=80 mixed=0 same_only=1`, 종료 후 64칸 모두 채워짐
- 오류 로그 없음

## v0.1.8 — 2026-12-15 (Phase 2 Step 2.3 — 매치 규칙 순수 함수와 테스트)

### 추가
- `scripts/match_rules.gd` (`class_name MatchRules`): 보드 UI와 분리된 순수 함수
  - `find_match_groups(board)`: `Frac.eq`로 가로·세로 3+ 연속 탐지, 중복 제거 후 4방향 연결 요소 그룹 반환
  - `score_groups(groups, board, chain)`: 같은 분모만 → energy 0, 분모 2종 이상 → 타일 수만큼 에너지, 3종 이상 → +2 보너스, 점수 = 타일 수×10×연쇄 + 혼합 보너스 20
  - `find_valid_moves(board)`: 입력 보드를 바꾸지 않고 스왑 시 매치가 생기는 인접 쌍 반환
  - `generate_board(cols, rows, tiles, seed)`: 시드 고정 가중 랜덤, 초기 3연속 없음 + 유효 이동 존재 보장
- `tests/test_match_rules.gd`: 매치 탐지(가로 3·세로 3·4연속·L자 교차·비동치·두 그룹), 점수·에너지(같은 분모·두 분모 혼합·삼색 3개·삼색 4개·연쇄 ×2), 유효 이동, 200개 시드 보드 불변식 검사 21개

### 확인
- `test_match_rules.gd`: `passed=21 failed=0`, 종료 코드 0
- `test_fraction.gd`: `passed=5 failed=0` 유지
- **규칙 메모:** `1/2, 2/4, 3/6`은 분모가 3종(2·4·6)이라 삼색 등치 보너스 +2가 적용되어 에너지 5가 맞음. 구현 계획 예시의 energy 3은 두 분모 혼합(`1/2, 2/4, 1/2`)으로 검증하고, 삼색 3개/4개 케이스를 별도로 검증함

## v0.1.7 — 2026-12-15 (Phase 2 Step 2.2 — 분수 타일 4종 그레이박스)

### 변경
- `scripts/tile.gd`
  - 타일 값을 `type: String` → `num: int`, `den: int`로 교체
  - `setup_fraction(num, den)` 추가, `_draw()` + `draw_string()`으로 가로선 있는 분수 숫자 표시
  - 그레이박스 임시 색: 분모 2 = 파랑(`#4f7cff`), 분모 4 = 빨강(`#e85d5d`), 기타 = 회색
  - 템플릿 `Sprite2D`는 숨김, 호버 시 타일 전체 살짝 확대, `move_to` 위치 이동·착지음 유지
- `scripts/main.gd`
  - 임시 더미 분수 4종 풀 `FRACTION_POOL` 추가 (`1/2, 2/4, 1/4, 3/4`)
  - `spawn_at()`이 텍스처 랜덤 선택 대신 `setup_fraction()`으로 분수 타일 생성
  - `find_matches()`는 Step 2.3 전까지 같은 표기(`num`·`den` 동일)끼리만 임시 매치

### 확인
- 실행 화면 8×8 보드에 분수 4종 표시 확인: `1/2` 20개, `2/4` 14개, `1/4` 16개, `3/4` 14개
- 타일 64개 생성, 스왑→3매치→연쇄 해소 후 `is_swapping = false`로 정상 복귀, 오류 로그 없음

## v0.1.6 — 2026-12-15 (Phase 2 Step 2.1 — 템플릿 해부)

### 문서
- `docs/template-anatomy.md` 추가
  - `scenes/main.tscn` 노드 구조(Main / Background / Board)와 export·상태 변수 정리
  - `scenes/tile.tscn`·`scripts/tile.gd`의 타일 표현(`type: String`, `grid_position`, `tile_pressed`, `move_to`)
  - 입력 → 스왑 흐름 함수 위치와 줄 번호 (`_on_tile_pressed`, `_input`, `calculate_swipe`, `handle_swap_logic`, `swap_pieces`)
  - 매치 탐지(`find_matches` 147줄), 제거·연쇄(`process_board_state` 165줄), 낙하(`collapse_columns` 193줄), 보충(`refill_board` 207줄), 초기 채우기(`setup_grid_array` 51줄·`spawn_at` 67줄)
  - Phase 2.2~2.6 개조 지도와 헷갈리기 쉬운 점(`grid[x][y]` 순서, 그룹 정보 없음, 시드·점수·승패 미구현 등)

### 확인
- `godot-ai` MCP로 현재 장면 계층·스크립트 심볼·장면 파일을 다시 읽어 줄 번호와 구조 확인
- 게임 코드 변경 없음 (문서 단계)

## v0.1.5 — 2026-12-15 (Phase 1 Step 1.4 — 스테이지 데이터 뼈대, Phase 1 완료)

### 추가
- `data/stages.json` 스테이지 데이터 뼈대
  - `version: 1`, `lanterns` 배열에 등불 1(`lantern-1`) 데이터
  - 제목 `첫 등불 — 반의 얼굴들`, 학습 문장 `1/2 = 2/4 = 3/6`
  - 보드 7×7, 이동 16, 목표 에너지 8, 시드 101
  - 타일 풀 7종(가중치 포함): 1/2, 2/4, 3/6, 1/4, 2/8, 3/4, 6/8
  - 실패 힌트 문구 포함

### 확인
- Python JSON 구문·필드 검사 통과
- Godot 4.8 실행 중 `FileAccess` + `JSON.parse_string("res://data/stages.json")` 파싱 성공, 필드 값 정상
- Phase 1 게이트 충족: 헤드리스 테스트 `passed=5 failed=0` + Godot 4.8 실행 + `data/stages.json` 존재

## v0.1.4 — 2026-12-15 (Phase 1 Step 1.3 — 헤드리스 자동 테스트)

### 추가
- `tests/test_fraction.gd`: `Frac` 순수 함수 5개 검사(headless SceneTree 스크립트)
  - `1/2 == 2/4`, `3/4 == 9/12`, `2/3 != 3/4`, `family_key(6, 8) == "3/4"`, `gcd(12, 18) == 6`

### 확인
- 정상 실행: `passed=5 failed=0`, 종료 코드 0
- 일부러 틀린 검사 추가 시: `ERROR: FAIL: intentional failure`, `passed=5 failed=1`, 종료 코드 1 확인 후 원복
- 원복 후 재실행: `passed=5 failed=0`, 종료 코드 0

## v0.1.3 — 2026-12-15 (Phase 1 Step 1.2 — 분수 비교 함수)

### 추가
- `scripts/frac.gd` (`class_name Frac`): 보드 UI와 분리된 순수 함수
  - `gcd(a, b)`: 정수 최대공약수 (0이 들어오면 1)
  - `eq(a_num, a_den, b_num, b_den)`: 정수 교차곱으로 분수 값 비교 (부동소수 미사용)
  - `family_key(num, den)`: 기약분수 키 (등치 가족 ID)
  - `label(num, den)`: 화면·로그용 분수 표기

### 확인
- Godot 실행 중 `Frac.eq`, `Frac.family_key`, `Frac.label`, `Frac.gcd` 호출 결과 정상
- `scripts/frac.gd` 파싱 진단 오류 없음

## v0.1.2 — 2026-12-15 (Phase 1 Step 1.1 — 프로젝트 초기화)

### 추가
- `fraction-gems/`를 Godot 4.8 프로젝트로 초기화 (`GL Compatibility`, 기준 해상도 1280×720, stretch `canvas_items` + `expand`, 앱 이름 `분수 젬 마스터`)
- Kenney Starter Kit Match-3 기반 장면·스크립트·사운드·스프라이트·라이선스 복사
- `.gitignore`에 Godot 캐시·`build/`·`_editor.log`·`.DS_Store` 제외 항목 추가
- Godot AI 작업 연결용 애드온과 실행 도우미 등록 (게임용 자동 로드는 템플릿 기본 `Audio`만 유지)
- Git 저장소 초기화: 첫 커밋 `docs: 설계 문서`, 두 번째 커밋 `chore: Phase 1.1 Godot 프로젝트 초기화`

### 확인
- Godot 4.8 GL Compatibility에서 열리고 F5로 8×8 템플릿 보드가 표시됨
- 스왑→3매치가 실제로 동작하고 오류 없음
- Phase 0의 에셋 자동 로드(Spark·GodotxLabelUp·Juice·Trail·PulseLiteUI)는 아직 포함하지 않음

## v0.1.1 — 2026-12-15 (Phase 0 워밍업 완료)

### 완료
- 연습 프로젝트 `match3-lab/`에서 Phase 0 워밍업(W0~W8) 완료
  - 기반: Kenney Starter Kit Match-3 1.0.0
  - 연출·손맛: Saltmire Spark·Juice·Trail, GodotX Label Up
  - UI 소리: PulseLite UI Sounds + `다시 시작` 버튼
  - 한글 웹 표시: Noto Sans KR 글꼴 서브셋, 배경 자동 맞춤
- 웹 빌드(WebGL2, 스레드 끔) 확인: `index.pck` 948KB, 전체 31.81MB·gzip 약 10.02MB
- before/after 세 줄 메모, 성공 기준 8개 체크리스트, 에셋 라이선스·출처를 `match3-lab/README.md`·`CREDITS.md`에 정리
- `docs/implementation-plan.md` 진행 현황에서 Phase 0 완료 표시

### 다음
- Phase 1 Step 1.1: `fraction-gems` 본 프로젝트 초기화부터

## v0.1.0 — 2026-12-15 (설계 단계, 구현 전)

### 추가
- 프로젝트 설계 문서: `docs/intake.md`, `docs/design-brief.md`, `docs/learning-loop-contract.md`, `docs/level-plan.md`, `docs/technical-design.md`, `docs/asset-guide.md`, `docs/playtest-script.md`
- 단계별 구현 계획·수업 교재: `docs/implementation-plan.md` (Phase 0~6, Step별 할 일·확인·게이트, 새 세션 시작 프롬프트)
- 프로젝트 안내 `README.md`, 업데이트 내역 `docs/UPDATELOG.md`

### 결정
- 게임: **분수 젬 마스터 (Fraction Gems)** — 등치분수 매치-3 웹 게임 (Godot 4.8 / GDScript / GL Compatibility / 한국어)
- 기반 템플릿: Kenney **Starter Kit Match-3** (MIT / 아트 CC0), 필·UI 에셋 조합은 `docs/asset-guide.md` 참고
- 학습 규칙: 보석 색·모양 = 분모, 값 = 숫자. **분모가 다른 등치 라인만 등치 에너지 지급** → 같은 분수만 매치하는 우회 차단
- 캠페인: 등불 6개(Teach 1 → Test 2 → Twist 3·4 → Transfer 5 → Challenge 6)
