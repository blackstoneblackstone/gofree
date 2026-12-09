#!/bin/bash
# 构建 gofree（Release，ad-hoc 签名）并输出 .app 到 build/ 目录
set -euo pipefail

cd "$(dirname "$0")/.."

APP_NAME="gofree"
BUILD_DIR="build"
CONFIG="Release"

echo "==> 生成 Xcode 工程"
if command -v xcodegen >/dev/null 2>&1; then
    xcodegen generate
else
    echo "缺少 xcodegen（brew install xcodegen）；若已有 gofree.xcodeproj 可继续" >&2
fi

echo "==> 编译（${CONFIG}，Universal: arm64 + x86_64）"
xcodebuild \
    -project gofree.xcodeproj \
    -scheme gofree \
    -configuration "$CONFIG" \
    -destination "generic/platform=macOS" \
    -derivedDataPath "$BUILD_DIR" \
    ARCHS="arm64 x86_64" \
    ONLY_ACTIVE_ARCH=NO \
    build

APP_PATH="$BUILD_DIR/Build/Products/$CONFIG/$APP_NAME.app"
BIN_PATH="$APP_PATH/Contents/MacOS/$APP_NAME"

echo "==> ad-hoc 签名"
codesign --force --deep --sign - "$APP_PATH"
codesign --verify --deep --strict --verbose=1 "$APP_PATH"

echo "==> 校验通用二进制架构"
ARCH_LIST=$(lipo -archs "$BIN_PATH")
for req_arch in arm64 x86_64; do
    if [[ " $ARCH_LIST " != *" $req_arch "* ]]; then
        echo "错误：$BIN_PATH 缺少 $req_arch 架构（当前：$ARCH_LIST）" >&2
        exit 1
    fi
done
lipo -info "$BIN_PATH"

echo "==> 完成：$APP_PATH"
echo "    运行：open \"$APP_PATH\""