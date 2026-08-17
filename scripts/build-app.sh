#!/bin/zsh

set -euo pipefail

SCRIPT_DIR="${0:A:h}"
PROJECT_DIR="${SCRIPT_DIR:h}"
PROJECT_FILE="${PROJECT_DIR}/localhostnt.xcodeproj"
SCHEME="localhostnt"
APP_NAME="localhost'nt"
DIST_DIR="${PROJECT_DIR}/dist"
APP_BUNDLE="${DIST_DIR}/${APP_NAME}.app"
BUILD_DIR="$(mktemp -d "${TMPDIR:-/tmp}/localhostnt-build.XXXXXX")"

cleanup() {
    rm -rf -- "${BUILD_DIR}"
}
trap cleanup EXIT

if [[ ! -d "${PROJECT_FILE}" ]]; then
    print -u2 "error: Xcode project not found at ${PROJECT_FILE}"
    exit 1
fi

echo "Building ${APP_NAME} (Release)…"
xcodebuild \
    -project "${PROJECT_FILE}" \
    -scheme "${SCHEME}" \
    -configuration Release \
    -destination "generic/platform=macOS" \
    -derivedDataPath "${BUILD_DIR}" \
    CODE_SIGNING_ALLOWED=NO \
    ONLY_ACTIVE_ARCH=NO \
    build

BUILT_APP="${BUILD_DIR}/Build/Products/Release/${APP_NAME}.app"
if [[ ! -d "${BUILT_APP}" ]]; then
    print -u2 "error: Expected build product not found at ${BUILT_APP}"
    exit 1
fi

mkdir -p "${DIST_DIR}"
if [[ -e "${APP_BUNDLE}" ]]; then
    rm -rf -- "${APP_BUNDLE}"
fi

/usr/bin/ditto "${BUILT_APP}" "${APP_BUNDLE}"

# Give local builds a valid ad-hoc signature without requiring a developer team.
/usr/bin/codesign --force --deep --sign - "${APP_BUNDLE}"
/usr/bin/codesign --verify --deep --strict "${APP_BUNDLE}"

echo
echo "Built ${APP_BUNDLE}"
echo "Run it with: open \"${APP_BUNDLE}\""
