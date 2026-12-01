#!/usr/bin/env bash
# Publishes a JSON report for this pipeline to the ci-metrics branch.
# Needs CIRCLE_TOKEN and GITHUB_TOKEN (vijay-context). Read-only on CircleCI;
# the only write is one new file per pipeline on ci-metrics.
set -euo pipefail

SLUG="gh/AwesomeCICD/awesomeci-test-splitting"
GH_REPO="AwesomeCICD/awesomeci-test-splitting"
API="https://circleci.com/api/v2"
OUT_BRANCH="ci-metrics"
WAIT_LIMIT_S=$((40 * 60))

cci() { curl -fsS --retry 3 -H "Circle-Token: ${CIRCLE_TOKEN}" "${API}$1"; }

# 1. Wait until every other workflow in this pipeline has finished.
start=$(date +%s)
while :; do
  wfs=$(cci "/pipeline/${PIPELINE_ID}/workflow")
  busy=$(jq --arg me "${CIRCLE_WORKFLOW_ID}" \
    '[.items[] | select(.id != $me) | select(.status == "running" or .status == "failing" or .status == "on_hold")] | length' <<<"${wfs}")
  [ "${busy}" = "0" ] && break
  if [ $(( $(date +%s) - start )) -gt ${WAIT_LIMIT_S} ]; then
    echo "Gave up waiting after ${WAIT_LIMIT_S}s; reporting partial state."
    break
  fi
  echo "$(date -u +%H:%M:%S) waiting on ${busy} workflow(s)"
  sleep 20
done

# 2. Collect per-job data.
jobs_json="[]"
for wf in $(jq -r --arg me "${CIRCLE_WORKFLOW_ID}" '.items[] | select(.id != $me) | .id' <<<"${wfs}"); do
  wf_name=$(jq -r --arg id "${wf}" '.items[] | select(.id == $id) | .name' <<<"${wfs}")
  wf_status=$(jq -r --arg id "${wf}" '.items[] | select(.id == $id) | .status' <<<"${wfs}")
  for row in $(cci "/workflow/${wf}/job" | jq -c '.items[] | select(.job_number != null) | {name, status, job_number}'); do
    num=$(jq -r .job_number <<<"${row}")
    detail=$(cci "/project/${SLUG}/job/${num}")
    # Test results (paged). Keep counts plus failed test names.
    tests_failed="[]"; total=0; failed=0; token=""
    while :; do
      page=$(cci "/project/${SLUG}/${num}/tests${token:+?page-token=${token}}" || echo '{"items":[]}')
      total=$(( total + $(jq '.items | length' <<<"${page}") ))
      failed=$(( failed + $(jq '[.items[] | select(.result == "failure")] | length' <<<"${page}") ))
      tests_failed=$(jq -c --argjson acc "${tests_failed}" \
        '$acc + [.items[] | select(.result == "failure") | {name, file, classname}] | unique | .[:50]' <<<"${page}")
      token=$(jq -r '.next_page_token // empty' <<<"${page}")
      [ -z "${token}" ] && break
    done
    jobs_json=$(jq -c \
      --arg wf "${wf_name}" --arg wfs "${wf_status}" \
      --argjson row "${row}" --argjson d "${detail}" \
      --argjson total "${total}" --argjson failed "${failed}" --argjson tf "${tests_failed}" \
      '. + [{workflow: $wf, workflow_status: $wfs, name: $row.name, status: $row.status,
             job_number: $row.job_number, parallelism: $d.parallelism,
             resource_class: $d.executor.resource_class,
             started_at: $d.started_at, stopped_at: $d.stopped_at,
             duration_s: (if $d.duration then ($d.duration / 1000 | floor) else null end),
             tests_total: $total, tests_failed: $failed, failed_tests: $tf}]' <<<"${jobs_json}")
  done
done

# 3. Org-level flaky view for this project (what the Test Analysis tab shows).
flaky=$(cci "/insights/${SLUG}/flaky-tests" || echo '{}')

report=$(jq -n \
  --arg pid "${PIPELINE_ID}" --arg num "${PIPELINE_NUMBER}" \
  --arg branch "${CIRCLE_BRANCH:-}" --arg sha "${CIRCLE_SHA1}" \
  --arg trig "${TRIGGER_SOURCE:-}" \
  --arg at "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  --argjson jobs "${jobs_json}" --argjson flaky "${flaky}" \
  '{pipeline_id: $pid, pipeline_number: ($num | tonumber), branch: $branch, sha: $sha,
    trigger_source: $trig, reported_at: $at, jobs: $jobs,
    flaky: {total: ($flaky.total_flaky_tests // null),
            tests: [($flaky.flaky_tests // [])[] | {test_name, file, job_name, times_flaked, workflow_name}]}}')

echo "${report}" | jq '{pipeline_number, branch, jobs: [.jobs[] | {name, status, parallelism, duration_s, tests_total, tests_failed}], flaky_total: .flaky.total}'

# 4. Publish to ci-metrics (one new file per pipeline, so no write conflicts).
safe_branch=$(printf '%s' "${CIRCLE_BRANCH:-unknown}" | tr '/' '_')
path="reports/${safe_branch}/${PIPELINE_NUMBER}.json"
body=$(jq -n --arg msg "[skip ci] report ${safe_branch} #${PIPELINE_NUMBER}" \
  --arg content "$(printf '%s' "${report}" | base64 -w0)" --arg branch "${OUT_BRANCH}" \
  '{message: $msg, content: $content, branch: $branch}')
mkdir -p /tmp/ci-report && printf '%s' "${report}" > /tmp/ci-report/report.json
code=$(curl -sS -o /tmp/ci-report/gh-response.json -w '%{http_code}' --retry 3 -X PUT \
  -H "Authorization: Bearer ${GITHUB_TOKEN}" -H "Accept: application/vnd.github+json" \
  "https://api.github.com/repos/${GH_REPO}/contents/${path}" -d "${body}" || echo 000)
if [ "${code}" -ge 200 ] && [ "${code}" -lt 300 ]; then
  echo "Published ${path} on ${OUT_BRANCH}"
else
  # Reporting is best-effort: never turn the demo pipeline red.
  echo "WARNING: GitHub write returned HTTP ${code}; report kept as a job artifact only."
fi
