# 3D Combat Validation — cycle 1

- Date: 2026-12-10 UTC
- Status: **INCOMPLETE.** The 3D game ran in the phone-sized browser and completed wooden, lethal, rematch, return-to-entry, and arm-transition steps. The browser run timed out while waiting for the arm-injury bout to finish. I inspected all seven required 3D screenshots and found edge clipping and an over-bright floor; rendering and the browser flow have since been adjusted but not revalidated. Do not add `BURAI_3D_DEMO_COMPLETE` yet.
- Branch: `feature/combat-3d`; the prior `feature/combat-demo` branch is preserved.
- Starting tree: already contained uncommitted 3D implementation, documentation, tests, and screenshot changes. These were retained; no reset, checkout, or save-file operation was performed.
- Engine: Godot 4.7.2 stable (`4.7.2.stable.official.ed1daf0bf`), Compatibility renderer.
- Browser target: Playwright Chromium headless shell 1255, 390×844 CSS px, deviceScaleFactor 1, mobile/touch enabled.

## Implementation

ArenaView draws a real 3D dojo in a SubViewport with a perspective Camera3D, WorldEnvironment, lighting, floor, shoji wall, and two distinct articulated procedural swordsmen. Their original low-poly parts include layered clothing, face and hair, jointed arms and legs, sandals, and wooden or steel weapons. AnimationPlayer clips use interpolated authored keys: 18 for cut, 16 for thrust, and at least 8 for guard, retreat, hit, one-hand transition, fall, and bow. FightSim remains authoritative for time, position, reach, defense, injury, and outcome.

## Validation results

| Check | Result | Evidence |
|---|---|---|
| Branch and saved data | PASS | Started on `feature/combat-3d`; existing dirty work and the prior branch were left intact. Project tests isolate their user data under `/tmp`. |
| Godot project boot and tests | PASS | `./tools/test.sh`: headless editor initialization, main scene, FightSim suite, and UI/save-flow suite. Output included `BURAI_TESTS_PASS` and `BURAI_UI_FLOW_PASS`. |
| Web export | PASS with environment warnings | `./tools/export_web.sh` completed and packed the updated 3D scripts. Godot logged sandbox TCP-listen and editor-settings save errors. |
| Initial real-browser flow | PARTIAL PASS | At 390×844, the real canvas and 3D scene loaded via the entry button. Wooden and lethal bouts, rematch, return, and arm-injury transition were reached. The final arm finish wait timed out at simulation time 25.63 s with both fighters still active. |
| Initial screenshots | CAPTURED AND INSPECTED | All seven required `combat-3d-*.png` files exist from that browser flow. They show the actual game canvas and 3D depth. `combat-3d-attack-impact.png` shows a fighter clipped at the left edge; several shots show the tatami floor nearly white. |
| Browser errors | FAIL ON RETRY | After the initial flow, a fresh `node tools/check_combat_demo_web.mjs` attempt exited before creating a page: Chromium `sandbox_host_linux.cc:41`, `Operation not permitted (1)`. The shared Cloud desktop/browser tool is not available in this session. |
| Node syntax and diff whitespace | PASS | `node --check tools/browser_demo_check.cjs`, `node --check tools/check_combat_demo_web.mjs`, and `git diff --check`. |
| Latest rendering changes | IMPLEMENTED; browser review pending | Lowered lighting, tightened the camera, grounded the sandals, and clamped the fighters inside the phone camera. The browser script now uses the in-game speed control for the long arm scenario. `./tools/test.sh` and `./tools/export_web.sh` passed after these changes. |

The browser test now taps the visible in-game `4×` control for the arm-injury bout so its naturally simulated finish can complete in a reasonable session. This does not change FightSim outcomes or bypass the game UI. These latest changes require a fresh real-browser run and newly inspected screenshots.

## Limitations and next task

The test suite and export were rerun sequentially after the latest code change and passed. Node syntax and `git diff --check` passed. The latest real-browser retry failed before page creation because Chromium shutdown is denied by the sandbox (`sandbox_host_linux.cc:41 ... Operation not permitted (1)`). In an environment where Chromium can start, run the browser script, complete the arm-injury finish wait, capture fresh screenshots at 390×844, and inspect all seven required images after the lighting/camera changes. Focus on full-body and weapon visibility at screen edges, grounded feet, readable attack contact, and one-handed grip. Repair any remaining issues, rerun tests/export/browser, and only then add `BURAI_3D_DEMO_COMPLETE`.

The physical iOS/Android device flow remains untested. No public hosting, paid services, or API keys are used.

## Historical 2D demo baseline

The previous `feature/combat-demo` branch passed its own entry, wooden/lethal/arm-injury, rematch, return, and 390×844 browser flow. Its screenshots document the accepted 2D baseline and do not validate the 3D upgrade.
