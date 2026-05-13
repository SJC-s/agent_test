#!/usr/bin/env bash
set -euo pipefail

PROJECT="${1:-$(pwd)}"
SESSION="${2:-codex-team}"

if tmux has-session -t "$SESSION" 2>/dev/null; then
  exec tmux attach -t "$SESSION"
fi

tmux new-session -d -s "$SESSION" -c "$PROJECT" -n team \
  'codex --sandbox workspace-write --ask-for-approval on-request'

tmux split-window -h -t "$SESSION:team.0" -c "$PROJECT" \
  'codex --sandbox read-only --ask-for-approval on-request "You are Architect Codex. Inspect this repository only. Do not modify files. Produce architecture map, entry points, build/test commands, and top risks."'

tmux split-window -v -t "$SESSION:team.0" -c "$PROJECT" \
  'codex --sandbox read-only --ask-for-approval on-request "You are Reviewer Codex. Review the current codebase for correctness, security, maintainability, and missing tests. Do not modify files."'

tmux split-window -v -t "$SESSION:team.1" -c "$PROJECT" \
  'codex --sandbox workspace-write --ask-for-approval on-request "You are Implementer Codex. Wait for a scoped task from the Lead/user before editing. Never make broad changes."'

tmux split-window -v -t "$SESSION:team.2" -c "$PROJECT" \
  'codex --sandbox read-only --ask-for-approval on-request "You are QA Codex. Find verification commands, run read-only checks where possible, analyze failures, and report edge cases. Do not modify files."'

tmux select-layout -t "$SESSION:team" tiled
tmux attach -t "$SESSION"
