#!/usr/bin/env bash
# scripts/trigger-autonoma.sh
#
# Trigger an Autonoma E2E test run against a freshly deployed preview URL.
#
# Required environment variables:
#   PREVIEW_URL       - Public URL of the preview to test
#                       (e.g. https://pr-42.preview.yourdomain.com)
#   AUTONOMA_API_KEY  - Autonoma API key (store as a GitHub Actions secret)
#
# Optional environment variables:
#   AUTONOMA_API_URL  - Override for the Autonoma API base URL.
#                       Defaults to https://api.getautonoma.com
#   AUTONOMA_SUITE    - Optional test suite identifier to run.
#   AUTONOMA_WAIT     - If set to "1", poll until the run finishes and exit
#                       non-zero on failure. Defaults to "0" (fire-and-forget).
#
# Usage (locally):
#   chmod +x scripts/trigger-autonoma.sh
#   PREVIEW_URL=https://pr-42.preview.yourdomain.com \
#   AUTONOMA_API_KEY=... \
#     ./scripts/trigger-autonoma.sh

set -euo pipefail

AUTONOMA_API_URL="${AUTONOMA_API_URL:-https://api.getautonoma.com}"
AUTONOMA_WAIT="${AUTONOMA_WAIT:-0}"

if [ -z "${PREVIEW_URL:-}" ]; then
  echo "ERROR: PREVIEW_URL is required." >&2
  exit 1
fi

if [ -z "${AUTONOMA_API_KEY:-}" ]; then
  echo "ERROR: AUTONOMA_API_KEY is required." >&2
  exit 1
fi

echo "Triggering Autonoma tests against ${PREVIEW_URL}"

payload=$(cat <<JSON
{
  "target_url": "${PREVIEW_URL}",
  "suite": "${AUTONOMA_SUITE:-}",
  "source": "github-actions",
  "metadata": {
    "github_repository": "${GITHUB_REPOSITORY:-}",
    "github_ref": "${GITHUB_REF:-}",
    "github_sha": "${GITHUB_SHA:-}",
    "github_run_id": "${GITHUB_RUN_ID:-}"
  }
}
JSON
)

response_file="$(mktemp)"
trap 'rm -f "${response_file}"' EXIT

http_code=$(curl -sS \
  -o "${response_file}" \
  -w "%{http_code}" \
  -X POST \
  -H "Authorization: Bearer ${AUTONOMA_API_KEY}" \
  -H "Content-Type: application/json" \
  -d "${payload}" \
  "${AUTONOMA_API_URL}/v1/runs")

if [ "${http_code}" -lt 200 ] || [ "${http_code}" -ge 300 ]; then
  echo "ERROR: Autonoma API returned HTTP ${http_code}" >&2
  cat "${response_file}" >&2 || true
  echo >&2
  exit 1
fi

echo "Autonoma run accepted (HTTP ${http_code})."
cat "${response_file}"
echo

run_id=$(jq -r '.id // .run_id // empty' < "${response_file}" 2>/dev/null || true)

if [ "${AUTONOMA_WAIT}" != "1" ] || [ -z "${run_id}" ]; then
  exit 0
fi

echo "Polling Autonoma run ${run_id} for completion..."
deadline=$(( $(date +%s) + 900 ))
while [ "$(date +%s)" -lt "${deadline}" ]; do
  status_file="$(mktemp)"
  curl -fsS \
    -H "Authorization: Bearer ${AUTONOMA_API_KEY}" \
    "${AUTONOMA_API_URL}/v1/runs/${run_id}" \
    > "${status_file}" || true

  status=$(jq -r '.status // "unknown"' < "${status_file}" 2>/dev/null || echo "unknown")
  echo "Run status: ${status}"

  case "${status}" in
    passed|success|succeeded)
      rm -f "${status_file}"
      exit 0
      ;;
    failed|error|errored)
      cat "${status_file}" >&2 || true
      rm -f "${status_file}"
      exit 1
      ;;
  esac

  rm -f "${status_file}"
  sleep 10
done

echo "Autonoma run did not complete within the timeout." >&2
exit 1
