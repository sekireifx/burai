# Known Issues

- **Demo completion is not currently verified.** During cycle 1 (2026-12-10), the prescribed Playwright Chromium headless shell 1255 crashed before loading the game with `sandbox_host_linux.cc:41 ... Operation not permitted (1)`. This is a host/browser startup block; no browser UI assertions or screenshots ran in this cycle. See `docs/DEMO_VALIDATION.md`.
- Historical 390×844 screenshots exist in `docs/screenshots/`, but they were not captured or visually reviewed this cycle. `rematch.png` is a historical result screen with the rematch button according to the previous record; it is not current proof of an active rematch.
- Physical iOS/Android device and touch behavior have not been tested.
- Fighters and dojo remain code-drawn prototype visuals; audio is synthesized.
- Save migration, corrupt-save recovery, and prototype balance tuning remain unsupported.
- Godot headless/editor operations may log TCP listen and editor-settings write failures in this sandbox, even when the project test or web export command exits successfully.
- No public deployment, paid service, advertisement, or API billing is configured.
