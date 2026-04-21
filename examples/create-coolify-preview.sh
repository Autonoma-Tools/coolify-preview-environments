#!/usr/bin/env bash
# examples/create-coolify-preview.sh
#
# Example: manually create a Coolify preview application for a given PR number
# using the same API calls as the GitHub Actions workflow
# (.github/workflows/coolify-preview.yml). Handy for debugging your Coolify
# credentials and project/server UUIDs before wiring up CI.
#
# Required environment variables:
#   COOLIFY_BASE_URL          - e.g. https://coolify.example.com
#   COOLIFY_API_TOKEN         - Coolify personal access token
#   COOLIFY_PROJECT_UUID      - UUID of the project that owns previews
#   COOLIFY_SERVER_UUID       - UUID of the target server
#   COOLIFY_DESTINATION_UUID  - UUID of the Docker destination
#   GIT_REPOSITORY            - e.g. https://github.com/your-org/your-app
#   GIT_BRANCH                - Branch to deploy (e.g. feature/foo)
#   PREVIEW_DOMAIN            - e.g. preview.yourdomain.com
#
# Usage:
#   ./examples/create-coolify-preview.sh 42

set -euo pipefail

if [ "${#}" -lt 1 ]; then
  echo "Usage: $0 <pr-number>" >&2
  exit 1
fi

PR_NUMBER="$1"

for var in COOLIFY_BASE_URL COOLIFY_API_TOKEN COOLIFY_PROJECT_UUID \
           COOLIFY_SERVER_UUID COOLIFY_DESTINATION_UUID \
           GIT_REPOSITORY GIT_BRANCH PREVIEW_DOMAIN; do
  if [ -z "${!var:-}" ]; then
    echo "ERROR: ${var} is required." >&2
    exit 1
  fi
done

APP_NAME="preview-pr-${PR_NUMBER}"
FQDN="pr-${PR_NUMBER}.${PREVIEW_DOMAIN}"
PREVIEW_URL="https://${FQDN}"

echo "Creating ${APP_NAME} -> ${PREVIEW_URL}"

payload=$(jq -n \
  --arg name "${APP_NAME}" \
  --arg project_uuid "${COOLIFY_PROJECT_UUID}" \
  --arg server_uuid "${COOLIFY_SERVER_UUID}" \
  --arg destination_uuid "${COOLIFY_DESTINATION_UUID}" \
  --arg git_repository "${GIT_REPOSITORY}" \
  --arg git_branch "${GIT_BRANCH}" \
  --arg fqdn "${FQDN}" \
  --arg base_url "${PREVIEW_URL}" \
  '{
    name: $name,
    project_uuid: $project_uuid,
    server_uuid: $server_uuid,
    destination_uuid: $destination_uuid,
    git_repository: $git_repository,
    git_branch: $git_branch,
    build_pack: "dockercompose",
    docker_compose_location: "/docker-compose.preview.yml",
    ports_exposes: "3000",
    fqdn: $fqdn,
    environment_variables: [
      { key: "BASE_URL", value: $base_url, is_preview: false },
      { key: "NODE_ENV", value: "production", is_preview: false }
    ]
  }')

curl -fsS \
  -X POST \
  -H "Authorization: Bearer ${COOLIFY_API_TOKEN}" \
  -H "Content-Type: application/json" \
  -d "${payload}" \
  "${COOLIFY_BASE_URL}/api/v1/applications/public" \
  | jq .
