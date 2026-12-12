#!/usr/bin/env bash
# Stop: tell the nvim watching this repo to open the changeset.
set -uo pipefail

payload="$(cat 2>/dev/null || true)"
cwd="$(
  HOOK_PAYLOAD="$payload" python3 -c '
import json, os
try:
    print(json.loads(os.environ.get("HOOK_PAYLOAD") or "{}").get("cwd") or "")
except Exception:
    print("")
' 2>/dev/null
)"

cd "${cwd:-$PWD}" 2>/dev/null || exit 0
git_dir="$(git rev-parse --absolute-git-dir 2>/dev/null)" || exit 0
common="$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" || common="$git_dir"
toplevel="$(git rev-parse --show-toplevel 2>/dev/null || true)"
main="$(dirname "$common")"

# An agent often edits a worktree while the session's cwd stays in the main one, so
# name the worktrees worth reviewing: the ones this session created, plus the one the
# agent is sitting in when that is not main. Rewritten every time, so a removed
# worktree drops out on its own.
{
  if [ -f "$common/ai-review-worktrees" ]; then
    comm -13 "$common/ai-review-worktrees" \
      <(git worktree list --porcelain 2>/dev/null | grep '^worktree ' | sort) |
      sed 's/^worktree //'
  fi
  if [ -n "$toplevel" ] && [ "$toplevel" != "$main" ]; then
    printf '%s\n' "$toplevel"
  fi
} | sort -u >"$common/ai-review-targets" 2>/dev/null || true

# Running inside an nvim terminal already names the parent's socket. Otherwise the
# repo's pointer file names the socket lua/sandu/ai/server.lua claimed, falling back
# to the main worktree's nvim when this worktree has none of its own. The socket
# cannot live in the git dir: worktree git dirs nest past the 104-byte unix limit.
server="${NVIM:-}"
if [ -z "$server" ] || [ ! -S "$server" ]; then
  server="$(cat "$git_dir/ai-review.sock-path" 2>/dev/null || true)"
fi
if [ -z "$server" ] || [ ! -S "$server" ]; then
  server="$(cat "$common/ai-review.sock-path" 2>/dev/null || true)"
fi
[ -n "$server" ] && [ -S "$server" ] || exit 0

# No bang: nvim skips the rebuild when the changeset has not moved.
nvim --server "$server" --remote-expr 'execute("AiReview")' >/dev/null 2>&1 || true
