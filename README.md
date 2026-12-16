# 분수 젬 마스터 (Fraction Gems)

> 별빛 등대를 되살리는 **등치분수 매치-3 퍼즐** — Godot 4.8 · GDScript · 웹(Compatibility) · 한국어
> **현재 상태:** Phase 0 워밍업 완료(`match3-lab`) + Phase 1 완료 + Phase 2 그레이박스 완료 + **Phase 3 Step 3.1~3.8 완료** (2026-12-16 · 등불 지도·해금, 10초 idle/연속 무효 스왑 힌트, 결과 오버레이: 승리 별·점수·남은 이동 / 패배 부족 에너지·`fail_hint`·같은 분수 라인 횟수, `다시 하기` 기본 포커스·`등불 지도`, 로컬 JSON 세이브·복원·손상 복구, 분수 도감 11종). 다음은 **Phase 3 게이트 점검**(등불 1~6 클리어·같은 분모 우회 차단·힌트·세이브 확인)입니다.

---

## 한 줄 소개

보드에 흩어진 **분수 보석**을 바꿔(스왑), **크기가 같은 분수(등치분수)**를 한 줄로 이어 터뜨리며, 제한된 이동 안에 **등불 에너지**를 모아 등불을 하나씩 밝히는 매치-3 퍼즐입니다.

- **핵심 규칙:** 보석의 색·모양 = 분모, 숫자 = 분수 값. **분모가 다른 등치분수**를 이어야 에너지가 오릅니다(같은 분수만 이으면 점수만).
- **교과:** 초4~초6 수학 — 등치분수, 약분, 분수 크기 비교
- **한 판:** 등불 1개 2~4분 · 캠페인 등불 6개(15~20분)
- **기기:** PC 웹(키보드·마우스) + 태블릿 가로(터치)
- **기반 에셋:** Kenney **Starter Kit Match-3** (MIT / 아트 CC0) + 게임 필·UI 에셋 조합 (아래 "에셋 스택")

---

## 새 세션에서 시작하는 방법

1. 새 프로젝트 세션을 이 폴더(`/Volumes/ External Drive 256G/Dev2/godot/fraction-gems`)에서 엽니다.
2. 아래 프롬프트를 붙여넣습니다.

```
/Volumes/ External Drive 256G/Dev2/godot/fraction-gems 프로젝트를 시작하자.
README.md와 docs/의 문서들(intake, design-brief, learning-loop-contract, level-plan,
technical-design, asset-guide, implementation-plan)을 먼저 읽어 줘.

이번 세션에서는 Phase 0부터 시작해서 한 번에 한 Step씩만 진행해 줘.
각 Step마다 ① 무엇을 왜 하는지 쉬운 설명 ② 내가 직접 할 일(클릭·명령·코드)과 복사용 코드
③ 실행해서 확인하는 방법 ④ 자주 막히는 곳을 알려 줘.
내가 "됐어"라고 확인하면 다음 Step으로 넘어가 줘. 건너뛰거나 여러 Step을 한꺼번에 하지 마.
```

- Phase를 이어서 할 때는 "Phase 2 Step 2.4부터 이어서…"처럼 시작 지점만 바꿉니다.
- 진행하면서 배운 것·바뀐 것은 `docs/UPDATELOG.md`와 `CHANGELOG.md`에 기록합니다.

---

## 문서 지도 (`docs/`)

| 문서 | 내용 | 읽을 때 |
| --- | --- | --- |
| [intake.md](docs/intake.md) | 사용자 결정·기본값·학습 목표·제약·적합성 검사 | 설계 배경 |
| [design-brief.md](docs/design-brief.md) | 한 문장 요약, 동사, 루프 계약, 실패·보상, 공간, 범위, 아트 방향, 체크 | 설계 전체 파악 |
| [learning-loop-contract.md](docs/learning-loop-contract.md) | 학습 루프 계약 문장, 조항별 증명 표, 등치 에너지·점수·별·특수 보석 규칙, 우회·제거 검사, 전이 과제, 6가지 테스트 | 규칙을 구현할 때 |
| [level-plan.md](docs/level-plan.md) | 등불 6개 데이터(타일 풀·이동·목표), 분모 색·모양 표, 첫 30초, Teach-Test-Twist, 텔레그래프, 실패·힌트, 전이 | 콘텐츠를 만들 때 |
| [technical-design.md](docs/technical-design.md) | 프로젝트 구조, 화면 흐름, 데이터 모델, 핵심 알고리즘(스니펫), 에셋 연결 지점, 접근성, 웹 빌드, 테스트, 위험 | 코드를 쓰기 전·중 |
| [asset-guide.md](docs/asset-guide.md) | 에셋 20여 종의 역할·설치·사용법·라이선스·크레딧 문구 | 에셋을 붙일 때마다 |
| [implementation-plan.md](docs/implementation-plan.md) | **단계별 수업 교재.** Phase 0~6, Step별 할 일·확인·게이트, 새 세션 프롬프트, 막히는 지점, 진행 현황 | 매 세션 시작 |
| [playtest-script.md](docs/playtest-script.md) | Phase 6 플레이테스트 관찰표·질문·6가지 테스트 증거표 | Phase 6 |
| [UPDATELOG.md](docs/UPDATELOG.md) | 이 프로젝트의 업데이트 내역 | 변경할 때마다 |

참고 문서(프로젝트 밖):
- [에셋 조합 아이디어 2 — 등치분수 젬 매치](../godot-asset-store/education-web-game-ideas-2026-12-15.md)
- [반나절 워밍업 따라 하기 — Starter Kit Match-3에 기본 스택 얹기](../godot-asset-store/match3-starter-warmup-guide-2026-12-15.md)
- [Godot 에셋 스토어 카탈로그](../godot-asset-store/README.md)

---

## 단계별 로드맵 (요약)

| Phase | 이름 | 무엇을 배우나 | 예상 |
| ---: | --- | --- | ---: |
| 0 | 워밍업: 템플릿에 기본 스택 얹기 | 플러그인 설치·오토로드·한 줄 호출(Spark·Label Up·Juice·Trail·PulseLite) | 반나절 |
| 1 | 규칙 준비: 분수 비교 + 자동 테스트 | 순수 함수, 정수 교차곱, 헤드리스 테스트 | 1~2h |
| 2 | 그레이박스: 코어 루프 | 템플릿 해부, 매치 탐지·낙하·보충·연쇄, 이동·에너지·승패 | 4~6h |
| 3 | 학습 규칙·등불 6개·세이브 | 분모 색·모양, 혼합 등치 에너지, JSON 스테이지, 힌트, 결과·별, 등불 지도 | 4~6h |
| 4 | 손맛·프레젠테이션(에셋 조합) | Spark·Label Up·Juice 연결, 루미, 타이틀·결과, 전환, 오디오, (특수 보석) | 4~6h |
| 5 | 프레임·접근성·대화 | 설정(Settings Menu Lite + 움직임 줄이기·글자 크기), Dialogue Manager, 크레딧, 접근성 | 3~4h |
| 6 | 웹 빌드·QA·플레이테스트 | 웹 내보내기(스레드 끔), 최적화 4종, 실제 입력 QA, 플레이테스트, 증거 | 3~4h |

자세한 Step은 [docs/implementation-plan.md](docs/implementation-plan.md)에 있습니다.

---

## 에셋 스택 (2026-12-15 스토어 스냅샷 기준)

| 단계 | 에셋 | 역할 | 라이선스 |
| --- | --- | --- | --- |
| 기반 | **Starter Kit Match-3** (Kenney) | 매치-3 템플릿(보드·스왑·애니·사운드) | MIT / 아트 CC0 |
| Phase 0·4 | **Saltmire Spark** | 파티클 버스트 | MIT |
| Phase 0·4 | **GodotX Label Up** | 점수·에너지·콤보 플로팅 텍스트 | MIT |
| Phase 0·4 | **Saltmire Juice** | 화면 흔들림·히트스톱·플래시 | MIT |
| Phase 0·4 | **PulseLite UI Sounds** | 버튼·보상 UI 사운드 | MIT + 소리 CC BY 4.0 |
| Phase 0·4 (선택) | **Saltmire Trail** | 잔상 | MIT |
| Phase 4 | **Universal Transition Shader** 또는 **Scene Change Transition Effects** | 화면 전환 | CC0 / MIT |
| Phase 4 (오디오) | **gdfxr**, (선택) **ChiptunePlayer** | 효과음 생성 / 8비트 BGM 합성 | MIT |
| Phase 5 | **Settings Menu Lite** | 볼륨·화면 설정 저장 | MIT |
| Phase 5 (권장) | **Dialogue Manager**, **Typewriter Dialogue Blips** | 루미 대사·타자기 블립 | MIT |
| Phase 5 | **Fancy StyleBoxes**, **@icons** | UI 패널·아이콘 | MIT |
| Phase 6 | **Greenlight**, **Minimize Web Build**, **Web Export Optimizer**, **Web Export Doctor** | 웹 내보내기 점검·최적화 | MIT |

- 모든 에셋은 **4.8 웹(Compatibility) 안전** 기준으로 골랐습니다. C# 전용·GDExtension·Forward+ 전용은 사용하지 않습니다.
- 설치 순서·사용법·라이선스 원문은 [docs/asset-guide.md](docs/asset-guide.md)에 있습니다.
- 실행 환경 메모: Godot 4.8 stable 경로 `/Volumes/ External Drive 256G/Download-Ex/Godot.app/Contents/MacOS/Godot`, 웹 템플릿 설치 위치 `~/Library/Application Support/Godot/export_templates/4.8.stable/`.

---

## 핵심 규칙 요약 (구현 기준)

- **값 비교:** `a.num * b.den == b.num * a.den` (정수 교차곱, 부동소수 금지)
- **매치:** 스왑 후 가로·세로 3개 이상 연속 + 모든 값이 같음. 매치 없으면 원위치(이동 미차감)
- **등치 에너지:** 제거 그룹에 **분모가 2종 이상**이면 제거 타일 수만큼 +1. 분모 1종뿐이면 0(점수만). 분모 3종 이상이면 +2 보너스
- **승리:** 이동을 다 쓰기 전 등불 에너지 ≥ 목표. **패배:** 이동 0 & 에너지 < 목표 → 부족분·등치 예시 표시 → 2초 내 재시도
- **별:** 목표 달성 1★ / 남은 이동 2+ 또는 에너지 목표+4 2★ / 남은 이동 4+ 또는 에너지 목표+8 3★
- 자세한 내용: [docs/learning-loop-contract.md](docs/learning-loop-contract.md) §3, [docs/level-plan.md](docs/level-plan.md)

---

## 폴더 구조 (설계 시점)

```
fraction-gems/
├─ README.md
├─ CHANGELOG.md
└─ docs/
   ├─ UPDATELOG.md
   ├─ intake.md
   ├─ design-brief.md
   ├─ learning-loop-contract.md
   ├─ level-plan.md
   ├─ technical-design.md
   ├─ asset-guide.md
   ├─ implementation-plan.md
   └─ playtest-script.md
```

구현을 시작하면 [technical-design.md](docs/technical-design.md) §2의 구조(`scripts/`, `scenes/`, `addons/`, `data/`, `tests/`, `art/`, `audio/`, `build/`)가 만들어집니다.
