# 크레딧 및 라이선스 — 분수 젬 마스터 (Fraction Gems)

게임 안 `크레딧` 화면과 같은 내용입니다. 각 애드온 폴더의 라이선스 원문도 함께 보관합니다.

## 사용 에셋

- **Starter Kit Match-3** by Kenney — MIT License (2D sprites & sound effects CC0)
  - https://store.godotengine.org/asset/kenney/starter-kit-match-3/
  - 원문: `LICENSE`
- **Saltmire Spark** by saltmire — MIT License
  - https://store.godotengine.org/asset/saltmire/saltmire-spark/ · `addons/saltmire_spark/LICENSE.txt`
- **GodotX Label Up** by Paulo Coutinho — MIT License
  - https://store.godotengine.org/asset/paulo/godotx-label-up/ · `addons/godotx_label_up/`
- **Saltmire Juice** by saltmire — MIT License
  - https://store.godotengine.org/asset/saltmire/saltmire-juice/ · `addons/saltmire_juice/LICENSE.txt`
- **PulseLite UI SFX** by Bigshadex (https://bigshadex.itch.io/pulselite-ui-sfx-free) — **CC BY 4.0** (scripts MIT)
  - https://store.godotengine.org/asset/bigshadex/pulselite-ui-sounds-free-button-menu-sfx-autoload/
  - 원문: `addons/pulselite_ui/LICENSE_SCRIPTS.txt`, `addons/pulselite_ui/LICENSE_SOUNDS.txt`
- **Universal Transition Shader** by Cashew OldDew — CC0 1.0
  - https://store.godotengine.org/asset/cashew-olddew/universal-transition-shader/ · `shaders/universal_transition.gdshader`
- **Settings Menu Lite** by eXiForever — MIT License (`SettingsManager` 사용)
  - https://store.godotengine.org/asset/exiforever/settings-menu-lite/ · `addons/settings_menu/LICENSE.txt`
- **Typewriter Dialogue Blips** by yetiancai — MIT License (블립 소리 CC0)
  - https://store.godotengine.org/asset/yetiancai/typewriter-dialogue-blips/ · `sounds/dialogue_blip.ogg`
- **@icons** by Voxy — MIT License (UI 아이콘 SVG 13종)
  - https://store.godotengine.org/asset/voxy/at-icons/ · `art/icons/`
- **Noto Sans KR** by Google — SIL Open Font License 1.1
  - https://fonts.google.com/noto/specimen/Noto+Sans+KR · `assets/fonts/NotoSansKR-OFL.txt`
- **Godot Engine** © Juan Linietsky, Ariel Manzur and contributors — MIT License

## 직접 만든 요소

- 분수 보석 8종·등불·루미(코드 벡터) 그림과 화면 구성 (`scripts/tile.gd`, `scripts/lumi.gd`, `scripts/title.gd`)
- 배경 음악 `sounds/lighthouse_theme.mp3` — 이 프로젝트를 위해 절차적으로 합성한 오리지널 루프
- 스테이지·대사·업데이트 데이터 (`data/stages.json`, `data/updates.json`), 게임 코드와 테스트

## 고지 사항

- **AI 활용 고지:** Saltmire Spark·Juice, GodotX Label Up, PulseLite UI SFX, Settings Menu Lite, Typewriter Dialogue Blips는 제작자가 AI 보조 활용을 고지한 에셋입니다. (수작업 검토·테스트 완료)
- **CC BY 4.0:** PulseLite UI SFX의 소리는 CC BY 4.0이므로 위 출처 표시를 유지합니다.
- **MIT / CC0:** 자유롭게 사용·수정·배포할 수 있으며 저작권·라이선스 표시를 유지합니다.
- **SIL OFL 1.1:** Noto Sans KR은 OFL에 따라 사용하며 원문은 `assets/fonts/NotoSansKR-OFL.txt`에 있습니다.
- 검토만 하고 채택하지 않은 에셋(Dialogue Manager, Fancy StyleBoxes, Saltmire Trail, gdfxr, ChiptunePlayer, Greenlight, Minimize Web Build, Web Export Optimizer, Web Export Doctor 등)은 빌드에 포함하지 않았습니다.

## 개발 도구 (빌드에 포함되지 않음)

- **Godot AI** MCP plugin — 개발 중 에디터 자동화용. `tools/build_web.py`가 웹 빌드 복사본에서 제외합니다.
