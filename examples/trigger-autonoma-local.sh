#!/usr/bin/env bash
# examples/trigger-autonoma-local.sh
#
# Example: run the Autonoma trigger script locally against an already-deployed
# preview URL. Useful for smoke-testing credentials before wiring the script
# into GitHub Actions.
#
# Usage:
#   export AUTONOMA_API_KEY=your-key-here
#   ./examples/trigger-autonoma-local.sh https://pr-42.preview.yourdomain.com

set -euo pipefail

if [ "${#}" -lt 1 ]; then
  echo "Usage: $0 <preview-url>" >&2
  exit 1
fi

PREVIEW_URL="$1"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

chmod +x "${REPO_ROOT}/scripts/trigger-autonoma.sh"

PREVIEW_URL="${PREVIEW_URL}" \
AUTONOMA_WAIT="${AUTONOMA_WAIT:-1}" \
  "${REPO_ROOT}/scripts/trigger-autonoma.sh"
