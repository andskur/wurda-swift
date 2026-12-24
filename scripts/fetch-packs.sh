#!/usr/bin/env bash
set -euo pipefail

# Downloads the signed Proto-Germanic lexicon pack and inscriptions pack
# from the official data releases and verifies every SHA-256 digest.
# Packs are never committed to this repository.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
OUT_DIR="${WURDA_PACKS_DIR:-${REPO_ROOT}/Packs}"
DEMO_RES_DIR="${REPO_ROOT}/Example/WurdaDemo/Resources"

LEXICON_TAG="2026.10.01-3"
LEXICON_BASE="https://github.com/andskur/wurda-lexicon-data/releases/download/${LEXICON_TAG}"
LEXICON_WPK="wurda-lexicon-gem-pro-2026.10.01-3.wpk"
LEXICON_WPK_SHA256="31629cc663c1408b14a251d6878e9f76ee0de342876592b913d2a5574c0179bd"
LEXICON_SIG="wurda-lexicon-gem-pro-2026.10.01-3.wpk.minisig"
LEXICON_SIG_SHA256="7c655ee7384f1cb84a58a0a83541c89b168ab28951e7a4a29be21df9058fa36b"

INSCRIPTIONS_TAG="2026.12.20-1"
INSCRIPTIONS_BASE="https://github.com/andskur/wurda-inscriptions/releases/download/${INSCRIPTIONS_TAG}"
INSCRIPTIONS_WPK="wurda-inscriptions-2026.12.20-1.wpk"
INSCRIPTIONS_WPK_SHA256="feba121100ad2f19f04de0b075d487cb2fadbbfdeb17504368597ad439cea375"
INSCRIPTIONS_SIG="wurda-inscriptions-2026.12.20-1.wpk.minisig"
INSCRIPTIONS_SIG_SHA256="014483e588625b644b0c3015b723ee4d3ee7b93243a17d3d4246f86b76ea8b59"

CONTINENTAL_TAG="2026.12.24-2"
CONTINENTAL_BASE="https://github.com/andskur/wurda-inscriptions-continental/releases/download/${CONTINENTAL_TAG}"
CONTINENTAL_WPK="wurda-inscriptions-continental-2026.12.24-2.wpk"
CONTINENTAL_WPK_SHA256="a1df7acc31d07e15217bbf178046580ee8c9afbd3678a388065756ee938719c8"
CONTINENTAL_SIG="wurda-inscriptions-continental-2026.12.24-2.wpk.minisig"
CONTINENTAL_SIG_SHA256="32a7efee07bfaa955395266b1bac4cf6a2e424fc5f66b2b3703c4c52164d94ac"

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
download_and_verify "${CONTINENTAL_BASE}/${CONTINENTAL_WPK}" "${CONTINENTAL_WPK}" "${CONTINENTAL_WPK_SHA256}"
download_and_verify "${CONTINENTAL_BASE}/${CONTINENTAL_SIG}" "${CONTINENTAL_SIG}" "${CONTINENTAL_SIG_SHA256}"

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
