# Current Progress

- Updated: 2026-12-10 UTC
- Status: **INCOMPLETE — real-browser validation blocked before game load.** The combat demo implementation is present and the Godot tests pass, but this cycle could not verify the four demo criteria through the real browser entry flow.
- Runtime: Godot 4.7.2 stable (`4.7.2.stable.official.ed1daf0bf`).
- Browser target: Playwright Chromium headless shell 1255 at 390×844 CSS px, deviceScaleFactor 1, mobile/touch enabled.
- Validation: `./tools/test.sh` PASS; `./tools/export_web.sh` PASS with editor environment warnings; `node tools/check_combat_demo_web.mjs` FAIL before navigation because Chromium reports `sandbox_host_linux.cc:41 ... Operation not permitted (1)`.
- App boot: headless main-scene boot completed as part of `./tools/test.sh`; UI flow test confirms exact entry button labels and the demo control paths at scene level. Neither is a substitute for real-browser visual verification.
- Screenshots: older 390×844 artifacts remain in `docs/screenshots/`; none were captured during this cycle. Current detailed results are in `docs/DEMO_VALIDATION.md`.
- Existing user save data was not accessed or modified by the validation scripts. No commit or push was made.

## Cycle 1

- Read the scoped prompt, project instructions, design/status docs, Godot sources, tests, and browser validation scripts before any change.
- Confirmed the scene entry already exposes 「木刀戦を見る」, 「真剣勝負を見る」, and the arm-injury scenario. Existing implementation routes directly to fixed-seed FightSim demo bouts, with result controls for rematch and entry return.
- Ran the Godot main scene headlessly and both test suites through `./tools/test.sh`; all passed.
- Re-exported the web build. Godot logged sandbox TCP listen and editor settings write failures, but the export command completed.
- Attempted the real-browser script. Chromium crashed during process startup before page creation; no game UI was loaded, no fight was run, and no screenshots were captured.
- No gameplay code was changed because the observed failure is the host browser sandbox startup, not a game load or UI failure. The demo remains incomplete pending real-browser validation.

## Next

Run the existing browser checker in a BURAI-authorized environment where its configured Chromium can start. Exercise wooden, shinken, arm transition, rematch, and return through the visible entry screen; capture current ordered screenshots and update the status only from those results.
