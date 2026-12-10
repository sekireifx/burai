# Current Progress

- Updated: 2026-12-10 UTC
- Scope: `docs/3D_UPGRADE_PROMPT.md`; branch `feature/combat-3d`.
- Status: **INCOMPLETE — 3D presentation and automated checks are in place. The first real-browser flow passed wooden, lethal, rematch, return, and arm-transition steps but timed out waiting for the arm-injury finish. Changes made after inspecting those screenshots still need real-browser verification.**
- Runtime/export: Godot 4.7.2 stable, Compatibility renderer. The latest sequential `./tools/test.sh` and `./tools/export_web.sh` both passed, including the edge-clamp change.
- Implemented: real SubViewport 3D dojo; distinct jointed low-poly fighters, weapons, and AnimationPlayer motions with 18-key cut, 16-key thrust, and 8+ keys for supporting actions. FightSim remains the sole source of combat timing, reach, defense, injury, and results.
- Browser evidence: real 390×844 Playwright run loaded the scene and reached the required phases. It timed out waiting for the arm bout to finish at 25.63 seconds of simulation. The seven required screenshots from that run were inspected; the impact shot clips one fighter at the edge and the floor is too bright.
- Fixes made: reduced light energy, narrower camera framing with clamped fighter placement, corrected sandal height, and changed the browser test to tap the visible 4× game control before the arm bout finish.
- Browser retry: after the latest export, Chromium aborted before page creation with `sandbox_host_linux.cc:41 ... Operation not permitted (1)`. The Cloud desktop/browser tool is unavailable in this session. No screenshots have been captured after the visual changes.
- Existing uncommitted source/docs/screenshot changes were present at task start and preserved. No save data, branch, or Git history was rewritten.

## Next concrete task

Run the real-browser script in an environment that can launch Chromium. Confirm arm-bout completion via its 4× UI control, capture fresh required screenshots, inspect the updated framing/lighting and all combat poses, repair any remaining visual issue, then repeat the full verification. The latest sequential Godot tests and Web export pass. Keep the completion marker absent until browser verification passes.
