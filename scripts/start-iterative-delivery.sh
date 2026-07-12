#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
사용법:
  bash scripts/start-iterative-delivery.sh "<목표와 완료 조건>"

예시:
  bash scripts/start-iterative-delivery.sh \
    "CSV 검증기를 만든다. 완료 조건: 테스트와 lint가 통과하고 README에 사용법이 있다."
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

if [[ $# -eq 0 ]]; then
  usage >&2
  exit 2
fi

if ! command -v omx >/dev/null 2>&1; then
  echo "오류: omx가 설치되지 않았거나 PATH에서 찾을 수 없습니다." >&2
  exit 127
fi

if ! command -v tmux >/dev/null 2>&1; then
  echo "경고: tmux가 없습니다. 네이티브 서브에이전트는 사용할 수 있지만 장기 OMX Team 모드는 사용할 수 없습니다." >&2
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
GOAL="$*"
PROMPT="$(printf '%s\n\n목표와 완료 조건:\n%s' \
  '$iterative-delivery를 사용하라. 완료 조건을 만족하거나 실제 블로커가 입증될 때까지 근거가 확보된 계획, 역할별 구현, 검증, 근거 기반 재계획을 계속하라. 사용자의 명시적인 승인 없이 커밋하지 마라.' \
  "$GOAL")"

cd "$PROJECT_ROOT"
exec omx launch --sandbox workspace-write "$PROMPT"
