#!/usr/bin/env bats

setup() {
    load 'test_helper/common'
    _common_setup
    [[ "$(uname -s)" == "Darwin" ]] || skip "macOS-only tests"
    TEMPLATE="run_onchange_after_51-rex-reload-config.sh.tmpl"
}

teardown() {
    _common_teardown
}

@test "template renders with bash shebang" {
    run render_template "$TEMPLATE"
    assert_success
    assert_line --index 0 '#!/bin/bash'
}

@test "template enables strict mode" {
    run render_template "$TEMPLATE"
    assert_success
    assert_line 'set -euo pipefail'
}

@test "reruns when init.lua changes" {
    hash=$(shasum -a 256 "$PROJECT_ROOT/dot_config/rex/init.lua" | cut -d' ' -f1)
    run render_template "$TEMPLATE"
    assert_success
    assert_line "# init.lua hash: $hash"
}

@test "never starts a Rex server" {
    rendered=$(render_template "$TEMPLATE")
    run grep -E 'rex (server|api)' <<< "$rendered"
    assert_failure
}
