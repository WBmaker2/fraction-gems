# 최종 증거 — 분수 젬 마스터 (Phase 4~6)

> 정리일: 2026-12-16 · 환경: Godot 4.8 stable / GL Compatibility / Web(스레드 없음) · macOS
> **요약:** 기능 구현(Phase 4~5)과 웹 빌드·자동/브라우저 QA(Phase 6)를 마쳤다. **사람 대상 플레이테스트(3~5명)와 공개 배포는 하지 않았다.**

---

## 1. 빌드 산출물

명령: `python3 tools/build_web.py`

```text
Web build:
  NotoSansKR-OFL.txt                 4.3 KB
  index.apple-touch-icon.png        12.8 KB
  index.audio.position.worklet.js    2.9 KB
  index.audio.worklet.js             7.1 KB
  index.html                         5.3 KB
  index.icon.png                    12.4 KB
  index.js                         276.2 KB  gzip  0.07 MB
  index.pck                       1133.8 KB  gzip  0.99 MB
  index.png                         40.6 KB
  index.wasm                     31262.1 KB  gzip  9.08 MB
  TOTAL                            31.99 MB  gzip 10.13 MB
```

- `index.pck` **1.13MB** (gzip **0.99MB**) — PCK 10MB 이하 목표 충족.
- 글꼴: Noto Sans KR 원본 9.9MB → 게임에 쓰인 글자만 서브셋(**143KB** fontdata)으로 축소.
- `build/web/index.html`의 `<html lang="ko">` 확인.
- `wasm` 31.26MB(gzip 9.08MB)는 Godot 4.8 웹 템플릿 자체 크기다. 문서 전체 gzip 8MB 목표는 템플릿 때문에 초과하지만, 게임 데이터(PCK)는 1MB 수준이다.
- 로컬 확인: `build/web`에서 `python3 -m http.server 8765 --bind 127.0.0.1` 실행 후 `http://127.0.0.1:8765/index.html` 접속.
- **공개 배포(GitHub Pages, 2026-12-17):** https://wbmaker2.github.io/fraction-gems/ · 소스 https://github.com/WBmaker2/fraction-gems · `tools/deploy_pages.sh`로 `gh-pages` 브랜치에 게시.

---

## 2. 자동 테스트

```bash
for t in test_fraction.gd test_match_rules.gd test_save_game.gd; do
  "/Volumes/ External Drive 256G/Download-Ex/Godot.app/Contents/MacOS/Godot" --headless \
    --path "/Volumes/ External Drive 256G/Dev2/godot/fraction-gems" -s "res://tests/$t"
done
```

| 테스트 | 결과 |
|---|---|
| `test_fraction.gd` | **5 / 5** |
| `test_match_rules.gd` | **35 / 35** |
| `test_save_game.gd` | **33 / 33** |

검증 범위: 정수 교차곱 분수 비교, 같은 분모 그룹 에너지 0, 혼합·삼색 등치 에너지, 자동 연쇄 물결 에너지 0(일반·삼색), `families_in_groups`, `stars_for`, 유효 이동·보드 생성, 세이브 라운드트립·손상 복구·도감.

---

## 3. Godot 런타임 QA (에디터 플레이)

| 항목 | 결과 | 증거 |
|---|---|---|
| 타이틀 시작·이어하기 | 통과 | 타이틀 `StartButton` 기본 포커스, 추천 등불 표시(`등불 N부터 이어서 · 크기 · 목표`) |
| 타이틀→게임 전환 | 통과 | 전환 오버레이 표시 후 `main.tscn` 로드, 루미 시작 대사 `분모가 달라도 크기가 같으면 이어져! 1/2 = 2/4 = 3/6` |
| 설정 저장·복원 | 통과 | Master 70%·Music 40%·SFX 80%·음소거·움직임 줄이기·글자 크기 2(크게) 설정 → `user://fraction_gems_prefs.cfg`에 `reduced=true, text=2, muted=true` 저장, 타이틀 글자 68→78, `Feel.effects_on()=false`, Master 버스 음소거 확인. 기본값 복원 후 68·볼륨 1.0 복귀 |
| `M` 음소거 | 통과 | 실제 `InputEventKey(KEY_M)` 입력으로 Master 버스 음소거 on/off 확인 |
| 일시정지 | 통과 | 일시정지 오버레이, `계속하기` 기본 포커스, 설정 열기/닫기 후 `설정` 버튼으로 포커스 복귀, 계속하기로 게임 재개 |
| 키보드만으로 등불 1 클리어 | 통과 | 실제 방향키 6회 + Enter 2회 입력으로 `(2,4)↔(3,4)` 스왑 → 에너지 8/8, ★★★, 결과 카드·`다음 등불 2` 표시, `RetryButton` 기본 포커스 |
| 탭 두 번 무효 스왑 | 통과 | `(0,6)↔(1,6)` 무효: 선택 표시→두 번째 탭 후 원위치, 이동 16 유지·에너지 0 유지, `같은 값이 아니야 — 분모가 달라도 크기가 같은 분수를 이어 보세요.`, 루미 `같은 값이 아니야! 두 분수의 크기를 비교해 봐.` |
| 결과 카드·다음 등불 흐름 | 통과 | 결과 카드(840×436) 안에 문구·`다시 하기`·`다음 등불 2`·`등불 지도`, `다음 등불 2` → 등불 2 시작, 일시정지→등불 지도 → 카드 갱신 확인 |
| Feel 래퍼 게이트 | 통과 | `grep -RInE "\b(Spark\|GodotxLabelUp\|Juice\|PulseLiteUI)\." scripts --exclude=feel.gd` 결과 0건. 전환은 `scene_transition.gd`만 `change_scene_to_file` 사용 |
| 임시 사용자 세이브 보존 | 통과 | 모든 QA는 `user://qa_save.json`·`ui_test_save.json`에서 진행. 실제 `fraction_gems_save.json` SHA-256 `7094c31d…c39badf` 변동 없음 |

참고: Phase 3 게이트(등불 1~6 실제 규칙 클리어·같은 분모 우회 차단·패배 원인·힌트·세이브)는 `docs/phase3-gate.md`에 기록했고, Phase 4~5 변경 후에도 규칙 함수·데이터는 그대로이며 테스트 35/35가 통과한다.

---

## 4. 브라우저 웹 QA (ego-browser, `build/web` 로컬 서버)

### 4.1 데스크톱 1280×720

1. 페이지 로드 → 타이틀 한글 글꼴·등대·루미·버튼 정상 표시 (`docs/screenshots/title.png`)
2. `시작` 클릭 → 등불 1 시작, HUD `이동 16 · 등불 에너지 0 / 8 · 점수 0`, 7×7 보드 (`docs/screenshots/gameplay-lantern1.png`)
3. **키보드만으로** 방향키·Enter 입력 → `(2,4)↔(3,4)` 스왑 → 3물결 연쇄 후 승리 오버레이 `★★★ · 에너지 8/8 · 점수 710 · 남은 이동 15`, `다음 등불 2` 표시 (`docs/screenshots/result-win.png`)
4. `다음 등불 2` 클릭 → 등불 2(8×8·18수·목표 12) 정상 시작
5. `Esc` → 일시정지 오버레이 → `등불 지도` 클릭 → 지도에 등불 1 `★★★ · 최고 점수 620점 · 다시 도전`, 등불 2 `도전하기`, 나머지 잠금, `밝힌 등불 1 / 6`, `분수 도감 2 / 11` 표시
6. 페이지 새로고침 → 타이틀 추천 문구 `등불 2부터 이어서 · 7×7 · 목표 에너지 12` 유지 → **웹에서도 세이브 유지 확인**

### 4.2 태블릿 1024×768 · 터치 전용

1. CDP 모바일 에뮬레이션(1024×768, touch)에서 페이지 로드 → 타이틀 레이아웃 정상 (`docs/screenshots/title.png`와 같은 구성, 세로 여유는 바다 배경으로 채움)
2. **터치 탭**으로 `등불 지도` → 지도 카드 3×2 배치 확인
3. **터치 탭**으로 등불 1 `다시 도전` → 7×7 보드 시작 (`docs/screenshots/tablet-1024x768.png`)
4. **터치 탭 두 번**으로 `(2,4)↔(3,4)` 스왑 → 승리 `★★★ · 에너지 8/8 · 점수 890 · 남은 이동 15`, 다음 등불 2 버튼 표시
5. 4:3 화면에서 HUD·보드·일시정지 버튼·루미 대사가 겹치지 않도록 `Camera2D` 기준점과 보드 세로 중심을 1280×720 기준으로 고정했다.

### 4.3 스크린샷 (`docs/screenshots/`)

| 파일 | 내용 |
|---|---|
| `title.png` | 1280×720 타이틀(별빛 등대·달·루미·시작/지도/설정/크레딧/업데이트 내역) |
| `gameplay-lantern1.png` | 1280×720 등불 1 플레이(HUD 바·보드·루미·대사) |
| `result-win.png` | 1280×720 등불 1 승리 결과 카드(`다시 하기`·`다음 등불 2`·`등불 지도`) |
| `tablet-1024x768.png` | 1024×768 태블릿 가로 터치 플레이 화면 |

---

## 5. 실제 입력 QA 체크리스트 (Step 6.3)

| 항목 | 상태 | 확인 방법 |
|---|---|---|
| 시작 | 통과 | 타이틀 `시작` 클릭/Enter → 등불 1 |
| 첫 결정 | 통과 | 키보드·터치 첫 스왑 동작 |
| 무효 스왑 | 통과 | 탭 두 번 무효 스왑: 이동·에너지 유지, 흔들림·문구·루미 대사 |
| 혼합 등치 | 통과 | `1/2, 2/4, 1/2` 첫 물결 에너지 3, `+10`·`등치 +3` 표시(규칙 테스트·Godot QA), 6타일 혼합 그룹 에너지 8 승리(브라우저) |
| 패배 | 통과(상태 주입) | Phase 3 게이트에서 `moves_left=0, energy=3` 주입: `아깝다! 등불 에너지 9 부족`, 같은 분수 라인 횟수, `fail_hint`, `RetryButton` 기본 포커스·세이브 확인. 브라우저에서 자연 패배를 끝까지 재현하지는 않음 |
| 재시도 | 통과 | 결과 `다시 하기`(Enter) → 전환 후 새 판(이동·에너지·점수 초기화) |
| 승리 | 통과 | 브라우저 데스크톱·태블릿, Godot 런타임 모두 ★★★ 결과 |
| 일시정지 | 통과 | `Esc`/`일시정지` 버튼 → 오버레이, 계속하기·다시 하기·설정·등불 지도·타이틀 |
| 음소거 | 통과 | `M` 키: Master 버스 음소거 on/off, 설정 체크박스 연동 |
| reduced motion | 통과 | 설정 `움직임 줄이기` → `Feel.effects_on()=false`로 Spark·LabelUp·Juice·PulseRing·Lumi 모션 끔(코드·런타임 값 확인) |
| 새로고침 후 세이브 유지 | 통과 | 브라우저 새로고침 후 타이틀 추천 등불 2·지도 기록 유지 확인 |

---

## 6. Phase 4·5 게이트 점검

- **Phase 4 상업적 느낌 7가지 (자체 점검):**
  1. 장르 인지: 타이틀·보드·분수 보석·HUD로 매치-3·분수 퍼즐임을 즉시 인지 — 통과
  2. 아바타·세계: 루미(코드 벡터, 상태별 표정·모션)와 별빛 등대 타이틀·지도 — 통과
  3. 타이틀·시작·결과·한 판 더: 타이틀 → 지도/게임 → 결과 카드(다시 하기·다음 등불·지도) — 통과
  4. 모션: 보석 선택 펄스·힌트 링·터짐 팝·루미 idle/think/cheer/worry·등불 점화 confetti/흔들림/히트스톱 — 통과
  5. 손맛 동시 발생: 파티클·플로팅 숫자·사운드·흔들림·히트스톱이 같은 물결에서 호출(`Feel`) — 통과
  6. 임시 사각형·회색 상자 제거: 대표 화면(타이틀·게임·결과)에 미완성 플레이스홀더 없음 — 통과
  7. 읽기 쉬움: HUD 바 대비 개선, 결과 카드 30px, 한글 Noto Sans KR, 태블릿 4:3 배치 확인 — 통과(사람 대상 가독성 테스트는 Phase 6 플레이테스트)
- **Phase 5 게이트:** 키보드만으로 등불 1 클리어(실제 키 입력), 터치만으로 등불 1 클리어(브라우저 CDP 터치) 확인. 설정·대안 대화(5.3: 루미 타자기+블립)·크레딧·업데이트 내역·일시정지 동작.

---

## 7. 6가지 통합 테스트 현황

| # | 테스트 | 현재 상태 | 근거 / 남은 일 |
| ---: | --- | --- | --- |
| 1 | 자발적 플레이 | **사람 확인 필요** | 타이틀·보상·도감·다음 등불 흐름은 구현. 학생이 스스로 하고 싶어 하는지는 플레이테스트 필요 |
| 2 | 첫 30초 | 자동 QA 통과 / 사람 확인 필요 | 타이틀 로드 후 클릭·키 입력으로 즉시 시작, 등불 1 시작 대사·첫 스왑 가능. 실제 학생 반응 시간은 미측정 |
| 3 | 학습 제거 | 설계·테스트 통과 | 같은 분모 매치는 에너지 0, 분수 값 비교가 목표·보드 규칙을 떠받침(규칙 테스트) |
| 4 | 우회 | 통과 | `docs/phase3-gate.md` §3: 같은 분모 전용 정책 등불 1·2 모두 에너지 0으로 목표 미달 |
| 5 | 공정성 | 통과 | 패배 원인 부족 에너지·같은 분수 라인 횟수·등치 예시·힌트, 즉시 재시도 |
| 6 | 교실 적합 | 기능 통과 / 사람 확인 필요 | 로그인 없음, 1판 짧음, 일시정지·음소거·키보드·터치·reduced motion 구현. 교실 사용성은 플레이테스트 필요 |

---

## 8. 남은 위험과 하지 않은 것

- **사람 대상 플레이테스트 미실시:** `docs/PLAYTEST_RESULTS.md` 참고. 3~5명 학생 관찰과 전이(등불 5 첫 시도) 성공률 측정이 남아 있다.
- **공개 배포 완료:** 2026-12-17 GitHub 공개 저장소 `WBmaker2/fraction-gems`와 GitHub Pages(https://wbmaker2.github.io/fraction-gems/)에 배포했다. 사람 플레이테스트는 여전히 별도 과제다.
- **선택·스트레치 미채택:** 특수 보석(4.9 스트레치), Fancy StyleBoxes, Dialogue Manager, gdfxr/ChiptunePlayer, Greenlight·Web Export Optimizer/Doctor·Minimize Web Build. 대안(루미 타자기 대화, `UiKit` StyleBoxFlat, 직접 합성 BGM, `tools/build_web.py`)으로 구현·검증했다.
- **난이도:** 스크립트 플레이는 등불 1~6을 1·2·2·4·6·6수에 클리어한다. 등불 1은 6타일 혼합 그룹으로 한 수 클리어가 가능하다. 목표 수치의 인간 난이도·2~4분 길이 목표는 사람 플레이테스트로 조정이 필요하다.
- **웹 템플릿 용량:** `index.wasm` 31.26MB(gzip 9.08MB)는 엔진 템플릿 고정 비용이다. 게임 PCK는 1.13MB로 작다.
- **비 16:9 화면:** 4:3 태블릿 가로는 검증·보정했지만, 초광각·세로 모드 전용 레이아웃은 범위 밖이다.
