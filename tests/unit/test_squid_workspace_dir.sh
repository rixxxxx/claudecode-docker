#!/usr/bin/env bash
# Unit tests for ensure_squid_workspace_dir() in bin/cc-container -- Squid
# refuses to start if its workspace/*.conf include matches no file.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
# shellcheck disable=SC1091
source "$SCRIPT_DIR/../lib/assert.sh"
# shellcheck disable=SC1091
source "$REPO_ROOT/bin/cc-container" # source-guarded: only defines functions

TMP_ROOT="$(mktemp -d)"
trap 'rm -rf "$TMP_ROOT"' EXIT

conf_files() { # workspace
    (cd "$1/.squid-claudecode-docker" && ls -- *.conf)
}

test_missing_folder_gets_placeholder() {
    local ws="$TMP_ROOT/missing"
    mkdir "$ws"
    ensure_squid_workspace_dir "$ws"
    assert_equal "00-empty.conf" "$(conf_files "$ws")"
}

test_empty_folder_gets_placeholder() {
    local ws="$TMP_ROOT/empty"
    mkdir -p "$ws/.squid-claudecode-docker"
    ensure_squid_workspace_dir "$ws"
    assert_equal "00-empty.conf" "$(conf_files "$ws")"
}

test_folder_without_conf_gets_placeholder() {
    local ws="$TMP_ROOT/readme-only"
    mkdir -p "$ws/.squid-claudecode-docker"
    touch "$ws/.squid-claudecode-docker/README.md"
    ensure_squid_workspace_dir "$ws"
    assert_equal "00-empty.conf" "$(conf_files "$ws")"
}

test_existing_conf_is_left_alone() {
    local ws="$TMP_ROOT/own-rules"
    mkdir -p "$ws/.squid-claudecode-docker"
    echo "# mine" > "$ws/.squid-claudecode-docker/10-mine.conf"
    ensure_squid_workspace_dir "$ws"
    assert_equal "10-mine.conf" "$(conf_files "$ws")"
    assert_equal "# mine" "$(cat "$ws/.squid-claudecode-docker/10-mine.conf")"
}

run_test test_missing_folder_gets_placeholder
run_test test_empty_folder_gets_placeholder
run_test test_folder_without_conf_gets_placeholder
run_test test_existing_conf_is_left_alone

print_summary
