# 업데이트 내역 — 분수 젬 마스터

## 2026-12-15

- 새 프로젝트 폴더 `fraction-gems/`를 만들고 **설계 문서와 구현 계획 문서**를 추가했다. (게임 코드는 아직 없음 — 새 세션에서 Phase 0부터 구현 시작)
- 설계 문서: `intake.md`(조건·기본값·적합성), `design-brief.md`(한 페이지 디자인 브리프), `learning-loop-contract.md`(학습 계약·규칙 정의·우회/제거 검사·전이·6가지 테스트), `level-plan.md`(등불 6개 데이터·첫 30초·Teach-Test-Twist·텔레그래프·실패/힌트)
- 기술 문서: `technical-design.md`(프로젝트 구조·데이터 모델·핵심 알고리즘·에셋 연결 지점·접근성·웹 빌드·테스트·위험), `asset-guide.md`(에셋 20여 종 설치·사용법·라이선스·크레딧)
- 진행 안내: `implementation-plan.md`(Phase 0~6 단계별 수업 교재, Step별 할 일·확인·게이트, 새 세션 시작 프롬프트, 진행 체크리스트), `playtest-script.md`(플레이테스트 관찰표·질문·증거표)
- 프로젝트 안내 `README.md`, `CHANGELOG.md` 추가.
- **Phase 0 워밍업 완료 (2026-12-15)**: 연습 프로젝트 `match3-lab/`에서 Starter Kit Match-3에 Saltmire Spark·Juice·Trail, GodotX Label Up, PulseLite UI Sounds를 하나씩 붙이고, `다시 시작` 버튼·4매치 보상음·웹 빌드(스레드 끔, 브라우저 확인)까지 마쳤다. 성공 기준 8개를 모두 통과했으며, before/after 메모·라이선스는 `match3-lab/README.md`·`match3-lab/CREDITS.md`에 정리했다. 다음은 Phase 1 Step 1.1이다.
- **Phase 1 Step 1.1 완료 (2026-12-15)**: `fraction-gems/`를 Godot 4.8 **GL Compatibility** 프로젝트로 초기화하고, Starter Kit Match-3의 장면·스크립트·사운드·스프라이트를 복사했다. 기준 해상도 1280×720, stretch `canvas_items` + `expand`, 게임 이름 `분수 젬 마스터`로 설정했다. `git init` 후 첫 커밋 `docs: 설계 문서`를 만들고, 프로젝트 파일은 두 번째 커밋으로 정리했다. Godot 4.8에서 열어 F5로 8×8 템플릿 보드가 뜨고 스왑→3매치가 동작하는 것을 확인했다. 게임용 자동 로드는 템플릿 기본 `Audio`만 있으며, Phase 0의 애드온 자동 로드(Spark·LabelUp·Juice·Trail·PulseLite)는 아직 넣지 않았다.
- **Phase 1 Step 1.2 완료 (2026-12-15)**: `scripts/frac.gd`에 `class_name Frac` 순수 함수 4개(`gcd`, `eq`, `family_key`, `label`)를 추가했다. 값 비교는 부동소수 없이 정수 교차곱(`a*d == c*b`)을 사용한다. Godot 실행 중 `Frac.eq(1,2,2,4)=true`, `Frac.eq(3,4,9,12)=true`, `Frac.eq(2,3,3,4)=false`, `Frac.family_key(6,8)="3/4"`, `Frac.family_key(9,12)="3/4"`, `Frac.label(2,4)="2/4"`, `Frac.gcd(12,18)=6`을 확인했다.
- **Phase 1 Step 1.3 완료 (2026-12-15)**: `tests/test_fraction.gd` 헤드리스 테스트(SceneTree 스크립트)를 추가했다. Godot `--headless -s`로 실행해 `passed=5 failed=0`, 종료 코드 0을 확인했다. 일부러 틀린 검사를 하나 넣었을 때는 `ERROR: FAIL: intentional failure`, `passed=5 failed=1`, 종료 코드 1이 나오는 것도 확인한 뒤 되돌려 다시 통과시켰다.
- **Phase 1 Step 1.4 완료 · Phase 1 게이트 통과 (2026-12-15)**: `data/stages.json`에 스키마 `version: 1`과 등불 1 데이터를 만들었다. 등불 1은 `lantern-1` · "첫 등불 — 반의 얼굴들" · 7×7 · 이동 16 · 목표 에너지 8 · 시드 101 · 분수 타일 7종(1/2, 2/4, 3/6, 1/4, 2/8, 3/4, 6/8) · 실패 힌트로 구성했다. Python JSON 검사와 Godot 실행 중 `FileAccess` + `JSON.parse_string`으로 읽어 모든 필드가 정상 파싱되는 것을 확인했다. Phase 1 게이트(테스트 통과 + Godot 4.8 실행 + `data/stages.json` 존재)를 모두 만족했다.
- **Phase 2 Step 2.1 완료 (2026-12-15)**: 템플릿 장면·스크립트를 읽고 `docs/template-anatomy.md`에 해부 노트를 정리했다. `Main.grid[x][y]`(열→행) 배열 구조, `tile.tscn`(Area2D + Sprite2D, `type: String`), 입력→스왑 흐름과 함수 줄 번호, 매치 탐지(`find_matches` 147줄)·제거·연쇄(`process_board_state` 165줄)·낙하(`collapse_columns` 193줄)·보충(`refill_board` 207줄)의 위치와 Phase 2.2~2.6 개조 지점을 표시했다. 게임 코드는 바꾸지 않았다.
