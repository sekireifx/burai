# Combat Demo Validation — cycle 1

- Date: 2026-12-10 UTC
- Status: **INCOMPLETE**. The Godot app and tests run, but the required real-browser entry-flow validation could not start because Chromium crashed before opening the exported game. No completion marker is assigned.
- Godot: 4.7.2 stable (`4.7.2.stable.official.ed1daf0bf`)
- Web export: `build/index.html`, freshly exported with `./tools/export_web.sh`
- Intended browser: Playwright Chromium headless shell 1255
- Intended viewport: 390×844 CSS px, deviceScaleFactor 1, `isMobile: true`, `hasTouch: true`
- Browser command: `node tools/check_combat_demo_web.mjs`

## This cycle's exact validation

| Scenario/check | Result | Evidence |
|---|---|---|
| Godot project import/editor initialization | PASS with environment warnings | `./tools/test.sh` completed; editor logged TCP listen failure due the sandbox. |
| Godot main scene boot | PASS | `./tools/test.sh` runs `godot --headless --path . --quit-after 5`. |
| FightSim logic suite | PASS | Output: `BURAI_TESTS_PASS: wooden, pause, fake surrender, replay, lethal scenario`. |
| UI/save flow suite | PASS | Output: `BURAI_UI_FLOW_PASS: demo entry, creation, suspend/resume, permadeath, sword recovery, retirement, title, aging`. It asserts the entry labels and demo start/rematch/return on the actual scene. |
| Fresh web export | PASS with environment warnings | Export packed `build/index.html` and resources; editor logged TCP listen and editor-settings write failures. |
| Real-browser load and entry screen | NOT RUN | Playwright launch exited before page creation: `sandbox_host_linux.cc:41 Check failed: . shutdown: Operation not permitted (1)`. A minimal launch retry with `--disable-seccomp-filter-sandbox --disable-setuid-sandbox --no-zygote --single-process` failed with the same error. No browser UI was loaded. |
| Phone viewport buttons, wooden fight, rematch, return | NOT RUN | Blocked by Chromium startup; no UI actions occurred in this cycle. |
| Phone viewport shinken fight, active strike / visible finish | NOT RUN | Blocked by Chromium startup; no UI actions occurred in this cycle. |
| Arm-wound two-hand to one-hand transition and finish | NOT RUN | Blocked by Chromium startup; no UI actions occurred in this cycle. |
| New ordered screenshots | NOT CAPTURED | Browser did not start. Existing files below are older artifacts and are not evidence of this cycle's browser run. |

## Existing screenshot artifacts

The repository already contains 390×844 PNG files under `docs/screenshots/`. Their prior validation record says they came from an earlier Playwright run, but they were not recaptured or visually revalidated during cycle 1. They remain available as historical artifacts only:

1. `wooden-guard.png`
2. `wooden-exchange.png`
3. `wooden-finish.png`
4. `shinken-guard.png`
5. `shinken-exchange.png`
6. `shinken-finish.png`
7. `arm-two-handed.png`
8. `arm-one-handed-transition.png`
9. `arm-finish.png`
10. `bokken-guard.png`
11. `bokken-finish.png`
12. `arm-injury-one-hand.png`
13. `rematch.png`

`rematch.png` is described by the previous record as a result screen with the rematch button, not a screenshot captured during an active rematch. The four criteria in `docs/DEMO_PROMPT.md` therefore have not been exercised through a real browser entry flow in this cycle.

## Code and tests reviewed

The current Godot project entry is `scenes/main.tscn` → `scripts/main.gd`. The entry screen contains the exact 「木刀戦を見る」 and 「真剣勝負を見る」 controls plus the arm-wound verification control. The demo path starts FightSim directly with fixed seeds, then exposes rematch and entry-return controls. FightSim uses a fixed 60 Hz accumulator; strike resolution uses current spacing and defender guard/evasion, and the arena renders fighter state. These source checks are not a substitute for browser observation.

The existing test command passed. `node tools/check_combat_demo_web.mjs` failed before navigation with the Chromium host sandbox error above. No browser error from the game itself was observable because the game never loaded. No real browser screenshots were produced this cycle.

## Next concrete task

Run `node tools/check_combat_demo_web.mjs` in a BURAI-authorized environment where the configured Playwright Chromium headless shell can start. If it opens the page, complete the existing scripted entry flow, inspect the screenshots, and update this record from observed results. If the Chromium startup restriction persists, diagnose an allowed browser runtime for this same project environment; do not change runner files, model settings, or access another project. Keep the demo marked incomplete until all four prompt criteria are demonstrated from the game entry screen and supported by current screenshots.
