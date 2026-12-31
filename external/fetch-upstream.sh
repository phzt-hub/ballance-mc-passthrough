#!/bin/sh
# 拉取上游源码到 ../Ballanced 与 ../CKRenderEngine。
# 上游不随本仓库分发：代码量大、且持续变动；LICENSE 分别是 MIT 与 Apache-2.0。
#
# 默认固定到与 tools/ballanced-patches/ 对齐的历史提交：
# 上游 sdl 分支后来把多个子模块合并进了 Source/NeMo2，直接拉 HEAD 会导致补丁无法应用。
# 如需覆盖，可传入 BALLANCED_COMMIT / CKRENDERENGINE_COMMIT 环境变量。
set -e
DST=${1:-..}
BALLANCED_COMMIT=${BALLANCED_COMMIT:-ececf940b3d195b3f95c9c55a6f9dd79e0ac1472}
CKRENDERENGINE_COMMIT=${CKRENDERENGINE_COMMIT:-049c78b3daa81b4a47d68932c6123d03ab3b3bdd}

fetch_pinned() {
    url=$1
    commit=$2
    dir=$3
    if [ ! -d "$dir" ]; then
        mkdir -p "$dir"
        git -C "$dir" init -q
        git -C "$dir" remote add origin "$url"
        git -C "$dir" fetch --depth 1 origin "$commit"
        git -C "$dir" checkout -q --detach FETCH_HEAD
    fi
}

fetch_pinned https://github.com/doyaGu/Ballanced.git "$BALLANCED_COMMIT" "$DST/Ballanced"

if ! git -C "$DST/Ballanced" submodule update --init --recursive --depth 1; then
    echo "shallow submodule fetch failed; retrying without --depth 1" >&2
    git -C "$DST/Ballanced" submodule update --init --recursive
fi

fetch_pinned https://github.com/doyaGu/CKRenderEngine.git "$CKRENDERENGINE_COMMIT" "$DST/CKRenderEngine"

echo "done: $DST/Ballanced ($(git -C "$DST/Ballanced" log -1 --format=%h))"
