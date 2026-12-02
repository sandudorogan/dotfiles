#!/usr/bin/env bash
set -uo pipefail

f=$(jq -r '.tool_input.file_path // empty')
[[ $f =~ \.(clj|cljs|cljc|edn|bb)$ && -f $f ]] || exit 0

out=$(cd "$(dirname "$f")" && cljfmt fix "$f" 2>&1) || {
  printf 'cljfmt could not format %s. Fix the syntax error it reports:\n%s\n' "$f" "$out" >&2
  exit 2
}
