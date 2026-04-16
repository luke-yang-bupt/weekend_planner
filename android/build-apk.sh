#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}    Welcome App - APK 构建脚本${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

capitalize() {
    echo "$(echo "${1:0:1}" | tr '[:lower:]' '[:upper:]')${1:1}"
}

check_env() {
    JAVA_OUTPUT=$(java -version 2>&1 | head -1)
    if ! command -v java &> /dev/null || echo "$JAVA_OUTPUT" | grep -qi "unable to locate\|not found\|no such file"; then
        echo -e "${RED}[错误] 未找到 Java Runtime，请先安装 JDK 17+${NC}"
        echo "  macOS: brew install openjdk@17"
        echo "  然后: sudo ln -sfn \$(brew --prefix openjdk@17)/libexec/openjdk.jdk /Library/Java/JavaVirtualMachines/openjdk-17.jdk"
        exit 1
    fi

    echo -e "${GREEN}[✓] Java 版本: $JAVA_OUTPUT${NC}"

    if [ -z "$ANDROID_HOME" ] && [ -z "$ANDROID_SDK_ROOT" ]; then
        if [ -d "$HOME/Library/Android/sdk" ]; then
            export ANDROID_HOME="$HOME/Library/Android/sdk"
        elif [ -d "$HOME/Android/Sdk" ]; then
            export ANDROID_HOME="$HOME/Android/Sdk"
        else
            echo -e "${RED}[错误] 未找到 Android SDK${NC}"
            echo "  请设置 ANDROID_HOME 环境变量"
            echo "  或安装 Android Studio: https://developer.android.com/studio"
            exit 1
        fi
    fi
    ANDROID_HOME="${ANDROID_HOME:-$ANDROID_SDK_ROOT}"
    echo -e "${GREEN}[✓] Android SDK: $ANDROID_HOME${NC}"
    echo ""
}

sync_html() {
    echo -e "${YELLOW}[1/3] 同步最新的 index.html ...${NC}"
    cp -f "$SCRIPT_DIR/../index.html" "$SCRIPT_DIR/app/src/main/assets/index.html"
    echo -e "${GREEN}      已同步${NC}"
    echo ""
}

build_apk() {
    BUILD_TYPE="${1:-debug}"
    echo -e "${YELLOW}[2/3] 正在构建 ${BUILD_TYPE} APK ...${NC}"
    echo ""
    TASK_NAME="assemble$(capitalize "$BUILD_TYPE")"
    ./gradlew "$TASK_NAME" --no-daemon
    echo ""
}

show_result() {
    BUILD_TYPE="${1:-debug}"
    echo -e "${YELLOW}[3/3] 构建完成！${NC}"
    echo ""

    APK_DIR="$SCRIPT_DIR/output/$BUILD_TYPE"
    if [ -d "$APK_DIR" ]; then
        echo -e "${GREEN}========================================${NC}"
        echo -e "${GREEN}  APK 文件位置:${NC}"
        find "$APK_DIR" -name "*.apk" | while read apk; do
            SIZE=$(du -h "$apk" | cut -f1)
            echo -e "  ${GREEN}→ $apk ($SIZE)${NC}"
        done
        echo -e "${GREEN}========================================${NC}"
    else
        APK_DIR="$SCRIPT_DIR/app/build/outputs/apk/$BUILD_TYPE"
        echo -e "${GREEN}========================================${NC}"
        echo -e "${GREEN}  APK 文件位置:${NC}"
        find "$APK_DIR" -name "*.apk" 2>/dev/null | while read apk; do
            SIZE=$(du -h "$apk" | cut -f1)
            echo -e "  ${GREEN}→ $apk ($SIZE)${NC}"
        done
        echo -e "${GREEN}========================================${NC}"
    fi

    echo ""
    echo -e "${GREEN}将 APK 传输到安卓手机安装即可使用！${NC}"
    echo -e "  adb install <apk路径>    # 通过 USB 安装"
    echo -e "  或直接发送到手机上点击安装"
}

# 主流程
BUILD_TYPE="${1:-debug}"

case "$BUILD_TYPE" in
    debug|release)
        ;;
    clean)
        echo -e "${YELLOW}清理构建缓存...${NC}"
        ./gradlew clean --no-daemon
        echo -e "${GREEN}清理完成${NC}"
        exit 0
        ;;
    help|--help|-h)
        echo "用法: ./build-apk.sh [debug|release|clean|help]"
        echo ""
        echo "  debug   - 构建调试版 APK（默认）"
        echo "  release - 构建发布版 APK（需要签名配置）"
        echo "  clean   - 清理构建缓存"
        echo "  help    - 显示此帮助信息"
        exit 0
        ;;
    *)
        echo -e "${RED}未知参数: $BUILD_TYPE${NC}"
        echo "用法: ./build-apk.sh [debug|release|clean|help]"
        exit 1
        ;;
esac

check_env
sync_html
build_apk "$BUILD_TYPE"
show_result "$BUILD_TYPE"
