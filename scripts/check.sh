#!/usr/bin/env bash
# Single entry point for development checks, used by humans and CI alike.
#
# Usage: scripts/check.sh {format|lint|test|all}
#
# Tools must be on PATH at the versions pinned in scripts/versions.env.
# Set GODOT_BIN to use a Godot binary that is not on PATH as `godot`.
set -euo pipefail

cd "$(dirname "$0")/.."
# shellcheck source=versions.env
source scripts/versions.env

GODOT_BIN="${GODOT_BIN:-godot}"
GD_PATHS=(addons/godot_option_result tests)

die() {
	echo "error: $*" >&2
	exit 1
}

require_version() {
	local tool="$1" expected="$2" actual
	command -v "$tool" >/dev/null || die "$tool not found on PATH (expected version $expected)"
	actual="$("$tool" --version 2>/dev/null | head -n 1)"
	[[ "$actual" == *"$expected"* ]] || die "$tool version mismatch: expected $expected, got '$actual'"
}

check_format() {
	require_version gdscript-formatter "$GDFMT_VERSION"
	find "${GD_PATHS[@]}" -name '*.gd' -print0 | xargs -0 gdscript-formatter --check --reorder-code
}

check_lint() {
	require_version gdlint "$GDTOOLKIT_VERSION"
	gdlint "${GD_PATHS[@]}"
}

check_test() {
	require_version "$GODOT_BIN" "$GODOT_VERSION.stable"
	"$GODOT_BIN" --headless --import >/dev/null 2>&1 || die "Godot project import failed"
	GODOT_BIN="$(command -v "$GODOT_BIN")" ./addons/gdUnit4/runtest.sh \
		--headless --ignoreHeadlessMode -a res://tests
}

case "${1:-}" in
	format) check_format ;;
	lint) check_lint ;;
	test) check_test ;;
	all) check_format && check_lint && check_test ;;
	*) die "usage: $0 {format|lint|test|all}" ;;
esac
