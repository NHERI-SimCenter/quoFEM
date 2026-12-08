#!/bin/bash
set -euo pipefail

# Usage: makeLinux.sh [--wipe]
#
# Builds quoFEM on Linux (dev build only, no release packaging yet).
# Assumes: ../SimCenterCommon checked out, Qt6 findable by CMake (e.g. CMAKE_PREFIX_PATH
# or Qt6_DIR set), Conan 2 on PATH, and the system packages below.
#
# System packages (tested on Ubuntu 24.04; keep in sync with .github/workflows/build.yml):
#
#   # build tools & deps
#   sudo apt-get update
#   sudo apt-get install -y git build-essential cmake ninja-build python3-pip python3-venv \
#     libgl1-mesa-dev libglu1-mesa-dev freeglut3-dev \
#     libcurl4-openssl-dev libxkbcommon-dev libvulkan-dev
#
#   # libs prebuilt Qt WebEngine links against (needed at link time)
#   sudo apt-get install -y \
#     libxcomposite1 libxdamage1 libxfixes3 libxrandr2 libxrender1 \
#     libxtst6 libxkbfile1 libasound2t64
#
#   # libs Qt needs at runtime
#   sudo apt-get install -y \
#     libnss3 libgbm1 libegl1 libfontconfig1 libdbus-1-3 \
#     libxkbcommon-x11-0 libxcb-cursor0 libxcb-icccm4 libxcb-image0 \
#     libxcb-keysyms1 libxcb-randr0 libxcb-render-util0 libxcb-shape0 \
#     libxcb-xinerama0 libxcb-xkb1
#
# Qt and Conan (example):
#
#   python3 -m venv ~/venv && source ~/venv/bin/activate
#   pip install "conan>=2,<3" aqtinstall
#   conan profile detect --force
#   aqt install-qt linux desktop 6.10.2 linux_gcc_64 -O ~/Qt \
#     -m qtcharts qtwebengine qtwebchannel qtpositioning qt3d
#   export CMAKE_PREFIX_PATH=~/Qt/6.10.2/gcc_64

PROJECT_NAME="quoFEM"
CONAN_PROFILE="default"
BUILD_DIR="build"
RELEASE_FLAG="-DNO_RELEASE"
APPLICATIONS_DIR=$(pwd)/../SimCenterBackendApplications/applications
WIPE="FALSE"

while [[ $# -gt 0 ]]; do
    case "$1" in
	--wipe|-w)
	    WIPE="TRUE"
	    shift 1
	    ;;
        *)
            echo "Unknown argument: $1"
            echo "Usage: $0 [--wipe]"
            exit 1
            ;;
    esac
done

die() { echo ""; echo "$1"; echo ""; exit 1; }
msg() { echo ""; echo "$1"; echo ""; }

command -v conan &> /dev/null || die "FAIL: 'conan' command not found. Please install it first."

if [[ "$WIPE" == "TRUE" ]]; then
    rm -rf "${BUILD_DIR}"
fi

#
# Conan build dependencies (conanfile2.py is the Conan 2 recipe)
#

msg "Running conan install..."
if [ -f "conanfile2.py" ]; then
    mv conanfile.py conanfile.old
    cp conanfile2.py conanfile.py
fi

conan_status=0
conan install . --output-folder="${BUILD_DIR}" --build missing -s build_type=Release -pr "${CONAN_PROFILE}" || conan_status=$?

if [ -f "conanfile2.py" ]; then
    mv conanfile.old conanfile.py
fi
[ $conan_status -eq 0 ] || die "FAIL : Conan install failed."

#
# Configure and build
#

msg "Configuring CMake..."
cmake -B "${BUILD_DIR}" -S . \
    -DCMAKE_TOOLCHAIN_FILE="${BUILD_DIR}/conan_toolchain.cmake" \
    -DCMAKE_CXX_FLAGS=${RELEASE_FLAG} -DCMAKE_BUILD_TYPE=Release || die "FAIL: CMake configure failed."

msg "Building..."
cmake --build "${BUILD_DIR}" --parallel "$(nproc)" || die "FAIL: CMake build failed."

[ -x "${BUILD_DIR}/${PROJECT_NAME}" ] || die "FAIL: ${BUILD_DIR}/${PROJECT_NAME} not produced."

#
# Copy backend next to executable if it has been built
#

if [ -d "${APPLICATIONS_DIR}" ]; then
    mkdir -p "${BUILD_DIR}/applications"
    cp -fr "${APPLICATIONS_DIR}"/* "${BUILD_DIR}/applications"
else
    msg "WARNING: no backend at ${APPLICATIONS_DIR}, built without applications folder"
fi

msg "Build complete: ${BUILD_DIR}/${PROJECT_NAME}"
