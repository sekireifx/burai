#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
test_root="$(mktemp -d /tmp/burai-test.XXXXXX)"
trap 'rm -rf "$test_root"' EXIT
export XDG_DATA_HOME="$test_root/data"
export XDG_CONFIG_HOME="$test_root/config"
godot --headless --path . --editor --quit
godot --headless --path . --quit-after 5
godot --headless --path . --script res://tests/run_tests.gd
godot --headless --path . --script res://tests/ui_flow.gd
