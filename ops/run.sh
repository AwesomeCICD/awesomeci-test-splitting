#!/usr/bin/env bash
# Executes ops/request.json. Allowlisted actions only:
#   {"id":"<unique>","action":"trigger","branch":"develop|agent/*|feature/*","parameters":{...}}
#   {"id":"<unique>","action":"rerun","workflow_id":"<uuid>","from_failed":true}
#   {"id":"<unique>","action":"cancel","workflow_id":"<uuid>"}
set -euo pipefail
REQ=ops/request.json
SLUG="gh/AwesomeCICD/awesomeci-test-splitting"
GH_REPO="AwesomeCICD/awesomeci-test-splitting"
DEFINITION_ID="ab8e0572-7f57-4679-9c74-25593861f584"
API="https://circleci.com/api/v2"
ALLOWED_PARAMS='["run-classic","run-smarter","run-macos","analyze-tests","force-flaky"]'

[ -f "${REQ}" ] || { echo "No request"; exit 0; }
id=$(jq -r '.id // empty' "${REQ}")
[[ "${id}" =~ ^[A-Za-z0-9._-]{1,64}$ ]] || { echo "Bad or missing id"; exit 1; }
if [ -f "ops/results/${id}.json" ]; then echo "Request ${id} already done"; exit 0; fi

action=$(jq -r .action "${REQ}")
cci() { curl -sS -w '\n%{http_code}' -H "Circle-Token: ${CIRCLE_TOKEN}" -H "Content-Type: application/json" "$@"; }

case "${action}" in
  trigger)
    branch=$(jq -r .branch "${REQ}")
    [[ "${branch}" =~ ^(develop|agent/[A-Za-z0-9._/-]+|feature/[A-Za-z0-9._/-]+)$ ]] || { echo "Branch not allowed: ${branch}"; exit 1; }
    params=$(jq -c --argjson ok "${ALLOWED_PARAMS}" '(.parameters // {}) | with_entries(select(.key as $k | $ok | index($k)))' "${REQ}")
    body=$(jq -nc --arg d "${DEFINITION_ID}" --arg b "${branch}" --argjson p "${params}" \
      '{definition_id: $d, config: {branch: $b}, checkout: {branch: $b}, parameters: $p}')
    resp=$(cci -X POST "${API}/project/${SLUG}/pipeline/run" -d "${body}") ;;
  rerun)
    wf=$(jq -r .workflow_id "${REQ}"); [[ "${wf}" =~ ^[0-9a-f-]{36}$ ]] || exit 1
    ff=$(jq -r '.from_failed // false' "${REQ}")
    resp=$(cci -X POST "${API}/workflow/${wf}/rerun" -d "{\"from_failed\": ${ff}}") ;;
  cancel)
    wf=$(jq -r .workflow_id "${REQ}"); [[ "${wf}" =~ ^[0-9a-f-]{36}$ ]] || exit 1
    resp=$(cci -X POST "${API}/workflow/${wf}/cancel") ;;
  *) echo "Action not allowed: ${action}"; exit 1 ;;
esac

code=$(tail -n1 <<<"${resp}"); payload=$(sed '$d' <<<"${resp}")
echo "HTTP ${code}: ${payload}"
result=$(jq -n --arg id "${id}" --arg action "${action}" --argjson code "${code}" \
  --arg at "$(date -u +%Y-%m-%dT%H:%M:%SZ)" --arg raw "${payload}" \
  '{id: $id, action: $action, http_status: $code, at: $at, response: ($raw | fromjson? // $raw)}')
body=$(jq -n --arg msg "[skip ci] ops result ${id}" --arg c "$(printf '%s' "${result}" | base64 -w0)" \
  '{message: $msg, content: $c, branch: "agent-ops"}')
curl -fsS -X PUT -H "Authorization: Bearer ${GITHUB_TOKEN}" -H "Accept: application/vnd.github+json" \
  "https://api.github.com/repos/${GH_REPO}/contents/ops/results/${id}.json" -d "${body}" >/dev/null
[ "${code}" -lt 300 ]
