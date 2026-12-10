# Development Roadmap

## Real-screen automatic sword-fight demo — INCOMPLETE

| ID | Item | Priority | Completion evidence | Cycle 1 status |
|---|---|---:|---|---|
| B-1 | Entry to wooden bout | Highest | From the visible entry button, watch an unprompted fight through finish; capture guard, exchange, finish | Godot scene/UI flow tests pass; real-browser flow not run because Chromium failed before page load |
| B-2 | Entry to shinken bout | Highest | Observe footwork, active strike, valid hit, loser reaction and fall | Not verified in a real browser this cycle |
| B-3 | Full bodies, feet, weapons, spacing | Highest | Observe in actual phone-sized browser screenshots | Historical PNGs exist; not freshly captured or reviewed this cycle |
| B-4 | Arm-wound stance transition | High | Observe two-handed to one-handed animation and continued fight | Not verified in a real browser this cycle |
| B-5 | Rematch and return | High | Operate both controls and start another fight after return | Scene test asserts controls; real-browser flow not run this cycle |
| B-6 | Ordered screen evidence | High | Current guard, exchange, finish, and injury transition PNGs | No new screenshots this cycle |

### Validation status

`./tools/test.sh`: PASS. `./tools/export_web.sh`: PASS with Godot sandbox/editor-settings warnings. `node tools/check_combat_demo_web.mjs`: FAIL before navigation; Playwright Chromium headless shell 1255 terminated with `sandbox_host_linux.cc:41 ... Operation not permitted (1)`. Details and historical screenshot names: `docs/DEMO_VALIDATION.md`.

**Do not mark `BURAI_DEMO_COMPLETE` yet.** Next task: run the existing browser checker in a BURAI-authorized environment where Chromium starts, then exercise all four prompt criteria through the actual entry screen and capture fresh screenshots. Do not extend this roadmap into surrender, training, career, inheritance, online, or economy work during this demo cycle.
