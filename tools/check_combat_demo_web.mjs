// Canonical browser-flow entry point used by the BURAI validation runner.
// The imported script launches real Playwright Chromium, serves the actual
// Godot Web export, clicks its canvas UI, asserts FightSim state, and saves
// screenshots. It does not mock the canvas or game behavior.
import './browser_demo_check.cjs';
