#!/usr/bin/env bash
set -euo pipefail

# Runs xcodebuild test-without-building against a booted simulator, retries
# individual failed tests once via xcodebuild, retries once after a simulator
# reboot if the runner itself failed to launch, and reports every retry as a
# GitHub Actions warning and job summary line.

PROJECT=""
SCHEME=""
DERIVED_DATA=""
SIM_ID=""
RESULT_DIR=""
LABEL="Simulator Tests"
TEST_ENV_PREFIX=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --project) PROJECT="$2"; shift 2 ;;
    --scheme) SCHEME="$2"; shift 2 ;;
    --derived-data) DERIVED_DATA="$2"; shift 2 ;;
    --sim-id) SIM_ID="$2"; shift 2 ;;
    --result-dir) RESULT_DIR="$2"; shift 2 ;;
    --label) LABEL="$2"; shift 2 ;;
    --destination-prefix) TEST_ENV_PREFIX="$2"; shift 2 ;;
    *)
      echo "ERROR: unknown argument '$1'" >&2
      exit 2
      ;;
  esac
done

if [[ -z "${PROJECT}" || -z "${SCHEME}" || -z "${DERIVED_DATA}" || -z "${SIM_ID}" || -z "${RESULT_DIR}" ]]; then
  echo "ERROR: --project, --scheme, --derived-data, --sim-id, and --result-dir are required" >&2
  exit 2
fi

mkdir -p "${RESULT_DIR}"
DEST_PREFIX="${TEST_ENV_PREFIX:-platform=iOS Simulator}"
DEST="${DEST_PREFIX},id=${SIM_ID}"

report_retries() {
  local xcresult="$1"
  local attempt_label="$2"
  if [[ ! -d "${xcresult}" ]]; then
    return 0
  fi
  local json_file="${RESULT_DIR}/xcresult-tests-${attempt_label}.json"
  if ! xcrun xcresulttool get test-results tests --path "${xcresult}" --compact > "${json_file}" 2>/dev/null; then
    return 0
  fi
  python3 - "${json_file}" "${LABEL}" "${attempt_label}" <<'PY'
import json
import os
import sys

json_path, label, attempt_label = sys.argv[1], sys.argv[2], sys.argv[3]
data = json.load(open(json_path, encoding="utf-8"))
summary_path = os.environ.get("GITHUB_STEP_SUMMARY")
retried = []

def walk(node, parents):
    if not isinstance(node, dict):
        return
    ntype = node.get("nodeType", "")
    name = node.get("name", "")
    children = node.get("children") or []
    if ntype == "Test Case":
        reps = [c for c in children if isinstance(c, dict) and c.get("nodeType") in ("Repetition", "Test Case Run")]
        if len(reps) > 1:
            ident = node.get("nodeIdentifier") or "/".join(p for p in parents + [name] if p)
            result = node.get("result", "unknown")
            retried.append((ident, result, len(reps)))
        return
    next_parents = parents + ([name] if name and ntype in ("Unit test bundle", "UI test bundle", "Test Suite") else [])
    for child in children:
        walk(child, next_parents)

for root in data.get("testNodes", []):
    walk(root, [])

for ident, result, count in retried:
    msg = f"[{label} {attempt_label}] Retried test: {ident} (result: {result}, attempts: {count})"
    print(f"::warning::{msg}")
    if summary_path:
        with open(summary_path, "a", encoding="utf-8") as fh:
            fh.write(f"- Warning: {msg}\n")
PY
}

run_attempt() {
  local attempt="$1"
  local xcresult="${RESULT_DIR}/result-${attempt}.xcresult"
  local log_file="${RESULT_DIR}/xcodebuild-${attempt}.log"
  rm -rf "${xcresult}"
  set +e
  xcodebuild test-without-building \
    -project "${PROJECT}" \
    -scheme "${SCHEME}" \
    -destination "${DEST}" \
    -derivedDataPath "${DERIVED_DATA}" \
    -resultBundlePath "${xcresult}" \
    -retry-tests-on-failure \
    -test-iterations 2 \
    CODE_SIGNING_ALLOWED=NO 2>&1 | tee "${log_file}"
  local rc="${PIPESTATUS[0]}"
  set -e
  report_retries "${xcresult}" "${attempt}"
  return "${rc}"
}

booted_devices="$(xcrun simctl list devices booted 2>/dev/null || true)"
if [[ "${booted_devices}" == *"(${SIM_ID})"* ]]; then
  echo "==> Simulator ${SIM_ID} is already booted"
else
  echo "==> Waiting for simulator ${SIM_ID} to finish booting"
  xcrun simctl bootstatus "${SIM_ID}" -b
fi

if run_attempt "attempt1"; then
  exit 0
fi

LAUNCH_PATTERN="Failed to launch app|Timed out waiting for AX loaded notification|Failed to install or launch the test runner|The test runner hung before establishing connection"
if grep -E -q "${LAUNCH_PATTERN}" "${RESULT_DIR}/xcodebuild-attempt1.log"; then
  msg="[${LABEL}] Simulator runner launch failure detected; rebooting ${SIM_ID} and retrying test-without-building once."
  echo "::warning::${msg}"
  if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
    echo "- Warning: ${msg}" >> "${GITHUB_STEP_SUMMARY}"
  fi
  xcrun simctl shutdown all || true
  xcrun simctl bootstatus "${SIM_ID}" -b
  run_attempt "attempt2"
else
  exit 1
fi
