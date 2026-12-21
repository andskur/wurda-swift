#!/usr/bin/env bash
set -euo pipefail

# Downloads the signed Proto-Germanic lexicon pack and inscriptions pack
# from the official data releases and verifies every SHA-256 digest.
# Packs are never committed to this repository.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
OUT_DIR="${WURDA_PACKS_DIR:-${REPO_ROOT}/Packs}"
DEMO_RES_DIR="${REPO_ROOT}/Example/WurdaDemo/Resources"

LEXICON_TAG="2026.10.01-2"
LEXICON_BASE="https://github.com/andskur/wurda-lexicon-data/releases/download/${LEXICON_TAG}"
LEXICON_WPK="wurda-lexicon-gem-pro-2026.10.01-2.wpk"
LEXICON_WPK_SHA256="d131aa230bab5b0d92eb2d9a9c25de8347177d86cd32cced8b2e2615dfe92ab2"
LEXICON_SIG="wurda-lexicon-gem-pro-2026.10.01-2.wpk.minisig"
LEXICON_SIG_SHA256="82eff1c5cde1aec5b4048abcf2d238f872e520809c5f29d45b042d35b41aae32"

INSCRIPTIONS_TAG="2026.12.20-1"
INSCRIPTIONS_BASE="https://github.com/andskur/wurda-inscriptions/releases/download/${INSCRIPTIONS_TAG}"
INSCRIPTIONS_WPK="wurda-inscriptions-2026.12.20-1.wpk"
INSCRIPTIONS_WPK_SHA256="feba121100ad2f19f04de0b075d487cb2fadbbfdeb17504368597ad439cea375"
INSCRIPTIONS_SIG="wurda-inscriptions-2026.12.20-1.wpk.minisig"
INSCRIPTIONS_SIG_SHA256="014483e588625b644b0c3015b723ee4d3ee7b93243a17d3d4246f86b76ea8b59"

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

download_and_verify "${LEXICON_BASE}/${LEXICON_WPK}" "${LEXICON_WPK}" "${LEXICON_WPK_SHA256}"
download_and_verify "${LEXICON_BASE}/${LEXICON_SIG}" "${LEXICON_SIG}" "${LEXICON_SIG_SHA256}"
download_and_verify "${INSCRIPTIONS_BASE}/${INSCRIPTIONS_WPK}" "${INSCRIPTIONS_WPK}" "${INSCRIPTIONS_WPK_SHA256}"
download_and_verify "${INSCRIPTIONS_BASE}/${INSCRIPTIONS_SIG}" "${INSCRIPTIONS_SIG}" "${INSCRIPTIONS_SIG_SHA256}"

if [[ -d "${REPO_ROOT}/Example/WurdaDemo" ]]; then
  mkdir -p "${DEMO_RES_DIR}"
  cp -f \
    "${OUT_DIR}/${LEXICON_WPK}" \
    "${OUT_DIR}/${LEXICON_SIG}" \
    "${OUT_DIR}/${INSCRIPTIONS_WPK}" \
    "${OUT_DIR}/${INSCRIPTIONS_SIG}" \
    "${DEMO_RES_DIR}/"
  echo "copied packs into ${DEMO_RES_DIR}"
fi

echo "Verified packs ready in ${OUT_DIR}"
