#!/usr/bin/env bash
# Idempotent open-source cloud environment setup for ballance-mc-passthrough.
# Invoked automatically by .agents/environment.json on new cloud VMs.
#
# Installs system build/headless dependencies, fetches pinned upstream Ballanced
# (ececf94) with recursive submodules, applies tools/ballanced-patches/, and
# builds SDL3 3.4.18 + the Ballanced Linux x64 runtime.
# Does NOT contain personal credentials, Drive IDs, or proprietary game assets.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BALLANCE_ROOT="${BALLANCE_ROOT:-$HOME/src/Ballanced}"

need_apt=0
[ -x /usr/lib/jvm/java-25-openjdk-amd64/bin/java ] || need_apt=1
for tool in cmake ninja pkg-config 7z innoextract file Xvfb xdotool xwininfo rsync; do
    command -v "$tool" >/dev/null 2>&1 || need_apt=1
done
for f in \
    /usr/share/vulkan/icd.d/lvp_icd.json \
    /usr/include/vulkan/vulkan.h \
    /usr/include/X11/extensions/Xrandr.h \
    /usr/include/X11/extensions/XInput2.h \
    /usr/include/X11/extensions/scrnsaver.h \
    /usr/include/alsa/asoundlib.h \
    /usr/include/pulse/pulseaudio.h; do
    [ -f "$f" ] || need_apt=1
done

if [ "$need_apt" = 1 ]; then
    echo "== installing system dependencies"
    sudo apt-get update
    DEBIAN_FRONTEND=noninteractive sudo apt-get install -y \
        openjdk-25-jdk mesa-vulkan-drivers vulkan-tools pkg-config \
        libx11-dev libxext-dev libxrandr-dev libxfixes-dev libxi-dev libxcursor-dev \
        libxss-dev libxkbcommon-dev libvulkan-dev libgl-dev libegl-dev \
        libasound2-dev libpulse-dev libdbus-1-dev libudev-dev \
        p7zip-full innoextract file xvfb xdotool x11-utils rsync
else
    echo "== system dependencies already installed"
fi

if [ ! -f "$BALLANCE_ROOT/Source/Player/CMakeLists.txt" ] || \
   [ ! -f "$BALLANCE_ROOT/Source/CK2/deps/miniz/CMakeLists.txt" ]; then
    echo "== fetching pinned upstream Ballanced into $BALLANCE_ROOT"
    mkdir -p "$(dirname "$BALLANCE_ROOT")"
    "$REPO/external/fetch-upstream.sh" "$(dirname "$BALLANCE_ROOT")"
else
    echo "== upstream Ballanced already present at $BALLANCE_ROOT"
fi

echo "== applying Ballanced submodule patches"
BALLANCE_ROOT="$BALLANCE_ROOT" "$REPO/tools/ballanced-patches/apply.sh"

echo "== building SDL3 and Ballanced Linux x64 runtime"
BALLANCE_ROOT="$BALLANCE_ROOT" "$REPO/tools/poc1/build-ballanced.sh"
