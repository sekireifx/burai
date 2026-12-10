# Development Roadmap — 3D combat upgrade

The controlling scope is [`docs/3D_UPGRADE_PROMPT.md`](docs/3D_UPGRADE_PROMPT.md). Preserve the accepted combat flow and simulation while validating the new 3D presentation.

| ID | Item | Status | Evidence / remaining work |
|---|---|---|---|
| 3D-1 | Genuine 3D arena and Web-compatible renderer | Implemented, browser unverified | SubViewport, Camera3D, WorldEnvironment, lights, procedural dojo. Headless scene test passes. |
| 3D-2 | Distinct jointed swordsmen and weapons | Implemented, visual review pending | Two articulated hierarchies with cloth layers, head/hair/face, limbs, sandals and weapon meshes; new mesh-count test passes. |
| 3D-3 | Dense combat animation | Implemented, visual review pending | AnimationPlayer with 18-key cut, 16-key thrust, and at least 8 keys for guard, retreat, hit, one-hand transition, fall and bow; UI test checks key counts. |
| 3D-4 | Preserve simulation, entry, saves, rematch and return | Automated tests pass | FightSim suite and existing UI/save flow pass; 3D view reads the authoritative simulation. Browser flow still required. |
| 3D-5 | Web Export | Pass | `./tools/export_web.sh` created Web artifacts with Godot sandbox/editor-settings warnings. |
| 3D-6 | Real 390×844 browser flow and screenshot review | Partial; rerun pending | Initial real-browser flow reached wooden/lethal completion, rematch, return, and arm transition; timed out waiting for arm finish at 25.63 simulation seconds. Seven screenshots were captured and inspected; edge clipping and over-bright floor prompted fixes. Retry then failed before page creation with Chromium `sandbox_host_linux.cc:41 ... Operation not permitted (1)`. |
| 3D-7 | Completion marker | Not assigned | Keep incomplete until browser flow and screenshot inspection pass. |

Next task: run `node tools/check_combat_demo_web.mjs` against the latest export in an environment where Chromium can start. The arm scenario now uses the visible in-game 4× control. Capture and inspect fresh screenshots after the lighting, camera, and foot placement changes; fix and revalidate any defects.
