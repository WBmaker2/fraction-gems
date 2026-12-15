# 변경 이력 (CHANGELOG)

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
