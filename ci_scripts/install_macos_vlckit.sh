#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FRAMEWORK_DIR="${ROOT_DIR}/Frameworks/VLCKit.xcframework"
VERSION="3.7.4"
# VideoLAN’s desktop 3.7.4 podspec publishes this timestamped archive.
ARCHIVE_NAME="VLCKit-3.0-20260922-1444.tar.xz"
SHA256="d57a80455900e031ec87b08bdc684ba58989f9cec317b04739b2ee6b1d7a1868"
STAMP="${FRAMEWORK_DIR}/cinerama-macos-vlckit.sha256"
CACHE_DIR="${ROOT_DIR}/.build/macos-vlckit"
ARCHIVE="${CACHE_DIR}/${ARCHIVE_NAME}"

if [ -f "${STAMP}" ] && [ "$(cat "${STAMP}")" = "${SHA256}" ] &&
   [ -f "${FRAMEWORK_DIR}/macos-arm64_x86_64/VLCKit.framework/VLCKit" ]; then
    echo "Desktop VLCKit ${VERSION} is installed."
    exit 0
fi
mkdir -p "${CACHE_DIR}"
if [ ! -f "${ARCHIVE}" ]; then
    curl --fail --location --retry 3 --proto '=https' --tlsv1.2 \
        "https://download.videolan.org/pub/cocoapods/prod/${ARCHIVE_NAME}" \
        --output "${ARCHIVE}.partial"
    mv "${ARCHIVE}.partial" "${ARCHIVE}"
fi
printf '%s  %s\n' "${SHA256}" "${ARCHIVE}" | shasum -a 256 --check
STAGE_DIR="$(mktemp -d "${CACHE_DIR}/stage.XXXXXX")"
trap 'rm -rf "${STAGE_DIR}"' EXIT
tar -xf "${ARCHIVE}" -C "${STAGE_DIR}" 'VLCKit - binary package/VLCKit.xcframework'
mkdir -p "${ROOT_DIR}/Frameworks"
rm -rf "${FRAMEWORK_DIR}"
mv "${STAGE_DIR}/VLCKit - binary package/VLCKit.xcframework" "${FRAMEWORK_DIR}"
printf '%s\n' "${SHA256}" > "${STAMP}"
echo "Desktop VLCKit ${VERSION} installed (stock VideoLAN build)."
