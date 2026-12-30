#!/usr/bin/env bash
# Writes the Antigravity agents (agents/*.md) from the Claude Code ones (agents/claude/*.md).
# Edit only agents/claude/, then run this. The body and description are shared; the settings
# differ because each tool has its own tool and model names, and an unknown tool name can hang an
# Antigravity subagent. Pass --check to only report files that are out of date.
set -euo pipefail
cd "$(dirname "$0")/.."

stale=0
for src in agents/claude/*.md; do
  out="agents/$(basename "$src")"
  new=$(awk '
    /^---$/ && ++fences == 2 {
      print "tools:\n  - read_file"
      print "model: pro"
      print "mainAgent: false"
      print "subagent: true"
      print "inheritMcp: false"
    }
    fences == 1 && /^(tools|model|maxTurns):/ { next }
    fences == 1 && /^description:/ { sub(/no Bash, no edit tools/, "no shell or edit tools") }
    { print }
  ' "$src")
  if [ "${1:-}" = "--check" ]; then
    [ -f "$out" ] && [ "$new" = "$(cat "$out")" ] || { echo "out of date: $out"; stale=1; }
  else
    printf '%s\n' "$new" > "$out"
  fi
done
exit "$stale"
