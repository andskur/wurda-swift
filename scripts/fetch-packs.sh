#!/usr/bin/env bash
set -euo pipefail

# Downloads every published signed pack listed in packs.json from its official
# GitHub release and verifies every SHA-256 digest.
# Packs are never committed to this repository.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
MANIFEST="${REPO_ROOT}/packs.json"
OUT_DIR="${WURDA_PACKS_DIR:-${REPO_ROOT}/Packs}"
DEMO_RES_DIR="${REPO_ROOT}/Example/WurdaDemo/Resources"

mkdir -p "${OUT_DIR}"

download_and_verify() {
  local url="$1"
  local file="$2"
  local expected_sha="$3"
  local dest="${OUT_DIR}/${file}"

  if [[ -f "${dest}" ]]; then
    local existing_sha
    existing_sha="$(shasum -a 256 "${dest}" | awk '{print $1}')"
    if [[ "${existing_sha}" == "${expected_sha}" ]]; then
      echo "ok (cached): ${file}"
      return 0
    fi
  fi

  echo "downloading: ${file}"
  curl --fail --location --silent --show-error --output "${dest}.tmp" "${url}"
  echo "${expected_sha}  ${dest}.tmp" | shasum -a 256 -c -
  mv "${dest}.tmp" "${dest}"
}

DEMO_FILES=()
while IFS='|' read -r key repo tag file sha256 sig sig_sha256 demo; do
  if [[ -z "${tag}" ]]; then
    echo "skipping (unreleased): ${key} (${file})"
    continue
  fi
  base="https://github.com/${repo}/releases/download/${tag}"
  download_and_verify "${base}/${file}" "${file}" "${sha256}"
  download_and_verify "${base}/${sig}" "${sig}" "${sig_sha256}"
  if [[ "${demo}" == "1" ]]; then
    DEMO_FILES+=("${OUT_DIR}/${file}" "${OUT_DIR}/${sig}")
  fi
done < <(python3 -c '
import json, sys
with open(sys.argv[1], "r", encoding="utf-8") as fh:
    data = json.load(fh)
for key, item in data.items():
    tag = item.get("tag") or ""
    sha = item.get("sha256") or ""
    sig_sha = item.get("sigSha256") or ""
    demo = "1" if item.get("demo") else "0"
    repo = item["repo"]
    fname = item["file"]
    sig = item["sig"]
    print(f"{key}|{repo}|{tag}|{fname}|{sha}|{sig}|{sig_sha}|{demo}")
' "${MANIFEST}")

if [[ -d "${REPO_ROOT}/Example/WurdaDemo" && ${#DEMO_FILES[@]} -gt 0 ]]; then
  mkdir -p "${DEMO_RES_DIR}"
  cp -f "${DEMO_FILES[@]}" "${DEMO_RES_DIR}/"
  echo "copied demo packs into ${DEMO_RES_DIR}"
fi

echo "Verified packs ready in ${OUT_DIR}"
