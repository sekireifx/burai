# BURAI 3D Combat and Character Upgrade

The previous browser-playable combat demo is an accepted baseline. Upgrade its combat presentation from 2D to a real 3D scene. The user specifically requested 3D combat, better generated character models, and a substantial increase in animation frames. This is a visual and animation upgrade to the combat demo; preserve its working game flow and simulation.

## Main objective

Replace the current 2D combat arena presentation with a 3D, side-on dojo scene suitable for portrait mobile screens. Keep the existing entry buttons, wooden bout, lethal bout, arm-injury bout, rematch, return-to-entry behavior, fight simulation, hit timing, injuries, deterministic seeds, and saved career flow. The combat must visibly render through Godot's 3D renderer and Web export, not through a 2D scene decorated to resemble 3D.

## Character models

Create original, improved 3D swordsman character models in project assets. Do not use real people, copyrighted game assets, or merely stack a few default capsules as the final character art. Use the tools already available in this Godot project; Blender is not installed. Godot-native procedural meshes/resources or project-authored glTF are acceptable. Make deliberate, readable silhouettes with head/face, hair/topknot, torso, sleeves, waist/haori or hakama layers, arms, hands, legs, feet, and visible sword/wooden sword. Use coherent materials, colors, proportions, and small details. The two fighters should be visually distinguishable. Ensure both feet and the whole weapon remain visible in the portrait viewport and never float unintentionally during idle or footwork.

The rig must permit jointed full-body motion. Use Skeleton3D plus generated mesh/surface parts, or another genuine 3D rig with comparable controllable joints. A hand-authored/procedural low-poly look is fine; do not spend the task chasing photorealism. Prioritize anatomy, cloth shape, blade grip, grounded stance, and recognizable fencing action over excessive polygons. Keep the Web build within reasonable size/performance limits for a mobile browser.

## Animation quality

Increase the animation sampling/keyframe density substantially over the old sparse motion. Use smooth interpolated animation at 30 fps or better (prefer 60 fps simulation with interpolated rendering). For major actions, author enough meaningful poses to show anticipation, weight transfer, weapon path, contact or miss, recoil, and recovery; target at least 16 authored poses/keyframes for each full attack cycle and at least 8 for a distinct guard, evade/retreat, hit reaction, one-handed transition, knockdown/fall, and recovery/bow cycle. These are quality targets, not a mandate to create redundant keys: inspect the motion and add keys where they improve it. Do not just duplicate poses to inflate frame counts.

Use animation blending/transitions so footwork, guard, attacks, hit reactions, injury, fall, and recovery connect cleanly. Keep animation separate from combat outcomes: the fixed-rate deterministic simulation decides attacks, positions, defense, damage, and results; the 3D pose animation visualizes those results. A hit must visually connect at the correct time and range. A missed attack must visibly miss. Preserve the one-handed response to arm injury.

## Scene and camera

Build a clear 3D dojo stage with grounded floor, readable depth, restrained background detail, and stable lighting. The camera should feel side-on with slight perspective/depth, frame both full characters, feet, and swords at 390x844 CSS pixels, and avoid clipping or excessive empty space. Use Godot 4.7.2 Compatibility renderer settings that work in the Web export. Keep mobile controls reachable and the existing pause/rematch/return controls legible.

## Required verification

Work through the normal game entry in a real browser using the Web export at a 390x844 mobile/touch viewport. Do not mock the game canvas or bypass the UI. Keep the existing automated test suite green and add checks as appropriate. Confirm:

1. The combat stage is genuinely 3D and loads in headless Godot and the browser Web export.
2. Both wooden and lethal scenarios run to completion through their entry buttons, with body, weapon, planted/stepping feet, readable spacing, defense/attack/impact/finish visible.
3. The arm-injury bout visibly changes from two-handed grip to one-handed combat.
4. Rematch and return-to-entry work and a new bout starts after navigation.
5. The new higher-density animations show smooth anticipation, strike path, contact/miss, recoil, and recovery; simulation outcomes remain deterministic and are not chosen by animation.
6. Capture genuine browser screenshots into `docs/screenshots/`: `combat-3d-overview.png`, `combat-3d-guard.png`, `combat-3d-footwork.png`, `combat-3d-attack-impact.png`, `combat-3d-finish.png`, `combat-3d-arm-transition.png`, and `combat-3d-rematch.png`. At least one image must make the 3D depth/model quality obvious. Inspect the images, not just file existence.

Update `docs/DEMO_VALIDATION.md` with browser, viewport, actual flow, screenshots, test results, limitations, and any remaining quality issues. Do not claim success if the scene is still 2D, if screenshots show broken/clipped characters, or if the browser flow does not pass. If a check cannot run because the environment blocks browser startup, record the exact error and continue with useful independent work; never disable tests or fabricate success. Keep a playable validated baseline at every checkpoint.

## Operating constraints

- Use Godot 4.7.2 stable and keep the project Web-exportable.
- Keep model `gpt-6-luna`, reasoning `medium`; no API key, paid service, billing change, advertising, or public hosting.
- Keep the repository private. Work only as `burai-dev` in the BURAI repository. Do not access MMA or any other project.
- No destructive Git operations. Use the isolated branch `feature/combat-3d`, based on the completed `feature/combat-demo`; preserve that earlier branch and all validated work. The supervisor performs checkpoints and pushes.
- Do not spend cycles only on documentation. Implement, run sequential tests, export, exercise the actual browser, inspect screenshots, fix issues, and repeat.
- Maintain progress/decision/known-issue/changelog documents. Keep costs, artifacts, memory, and CPU reasonable on the 2-vCPU/7.7-GiB VM. Avoid multiple heavy builds at once.

## Completion

Only mark `BURAI_3D_DEMO_COMPLETE` in `docs/DEMO_VALIDATION.md` after the real browser flow, all applicable tests, Web export, screenshot inspection, and the above 3D/animation checks pass. Otherwise continue autonomously in the next cycle and leave a specific remaining task. A browser-only scripted state assertion without visual inspection is not sufficient.
