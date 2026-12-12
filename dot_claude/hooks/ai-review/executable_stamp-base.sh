#!/usr/bin/env bash
# SessionStart: record what this session's work will be measured against.
#
# `git stash create` writes a dangling commit of the dirty tree without touching the
# worktree, so pre-existing local edits stay out of the review. It prints nothing on
# a clean tree, hence the HEAD fallback.
set -uo pipefail

payload="$(cat 2>/dev/null || true)"
info="$(
  HOOK_PAYLOAD="$payload" python3 -c '
import json, os
try:
    data = json.loads(os.environ.get("HOOK_PAYLOAD") or "{}")
except Exception:
    data = {}
print(data.get("cwd") or "")
print(data.get("source") or "")
' 2>/dev/null
)"
cwd="$(printf '%s\n' "$info" | sed -n 1p)"
source="$(printf '%s\n' "$info" | sed -n 2p)"

cd "${cwd:-$PWD}" 2>/dev/null || exit 0
git_dir="$(git rev-parse --absolute-git-dir 2>/dev/null)" || exit 0
stamp="$git_dir/ai-review-base"

# resume and compact must keep the base the original session stamped
case "$source" in
  startup | clear) ;;
  *) [ -f "$stamp" ] && exit 0 ;;
esac

base="$(git stash create 2>/dev/null)" || base=""
[ -n "$base" ] || base="$(git rev-parse HEAD 2>/dev/null)" || exit 0
printf '%s\n' "$base" >"$stamp"

# git diff cannot report untracked files, so remember which already existed
git ls-files --others --exclude-standard >"$git_dir/ai-review-untracked" 2>/dev/null || true

# Snapshot the worktrees, so the Stop hook can tell which ones this session created.
# It lives in the shared git dir: every worktree of the repo agrees on that path.
common="$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" || common="$git_dir"
git worktree list --porcelain 2>/dev/null | grep '^worktree ' | sort >"$common/ai-review-worktrees" || true
