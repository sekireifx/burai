# Known Issues

- **3D combat upgrade remains incomplete.** A real 390×844 browser flow reached wooden/lethal completion, rematch, return, and the arm-injury transition, then timed out waiting for that bout to finish at 25.63 simulation seconds. The seven required 3D screenshots were captured and inspected; the attack image clips a fighter at the edge and the tatami is over-bright. Lighting, framing, foot placement, render resolution, and browser test speed were adjusted afterward and need a fresh browser run. A subsequent Chromium retry failed before page creation with `sandbox_host_linux.cc:41 ... Operation not permitted (1)`. See `docs/DEMO_VALIDATION.md`.
- The latest screenshots predate the visual fixes, so they do not verify the updated lighting and camera. The older 390×844 images show the former 2D arena and cannot validate the current 3D work.
- Physical iOS/Android device and touch behavior have not been tested.
- Fighters and dojo are lightweight procedural low-poly meshes and require phone-sized browser visual review; audio is synthesized.
- Save migration, corrupt-save recovery, and prototype balance tuning remain unsupported.
- Godot headless/editor operations may log TCP listen and editor-settings write failures in this sandbox, even when the project test or web export command exits successfully.
- No public deployment, paid service, advertisement, or API billing is configured.
