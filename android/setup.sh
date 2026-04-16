#!/bin/bash
set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

WRAPPER_JAR="$SCRIPT_DIR/gradle/wrapper/gradle-wrapper.jar"
GRADLE_VERSION="8.2"
WRAPPER_URL="https://raw.githubusercontent.com/gradle/gradle/v${GRADLE_VERSION}.0/gradle/wrapper/gradle-wrapper.jar"
WRAPPER_URL_ALT="https://github.com/nicokosi/gradle-wrapper-jar/raw/refs/heads/master/gradle-wrapper-${GRADLE_VERSION}.jar"

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  Welcome App - 环境初始化脚本${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# 检查 Java
echo -e "${YELLOW}[1/3] 检查 Java 环境...${NC}"
if command -v java &> /dev/null; then
    echo -e "${GREEN}  [✓] $(java -version 2>&1 | head -1)${NC}"
else
    echo -e "${RED}  [✗] 未找到 Java${NC}"
    echo ""
    echo "  请安装 JDK 17+："
    echo "    macOS:   brew install openjdk@17"
    echo "    Ubuntu:  sudo apt install openjdk-17-jdk"
    echo ""
    exit 1
fi

# 检查 Android SDK
echo -e "${YELLOW}[2/3] 检查 Android SDK...${NC}"
if [ -n "$ANDROID_HOME" ] || [ -n "$ANDROID_SDK_ROOT" ]; then
    SDK_PATH="${ANDROID_HOME:-$ANDROID_SDK_ROOT}"
    echo -e "${GREEN}  [✓] Android SDK: $SDK_PATH${NC}"
elif [ -d "$HOME/Library/Android/sdk" ]; then
    echo -e "${GREEN}  [✓] Android SDK: $HOME/Library/Android/sdk${NC}"
elif [ -d "$HOME/Android/Sdk" ]; then
    echo -e "${GREEN}  [✓] Android SDK: $HOME/Android/Sdk${NC}"
else
    echo -e "${RED}  [✗] 未找到 Android SDK${NC}"
    echo ""
    echo "  请安装 Android Studio 或通过 sdkmanager 安装 SDK："
    echo "    https://developer.android.com/studio"
    echo ""
    exit 1
fi

# 下载 Gradle Wrapper JAR
echo -e "${YELLOW}[3/3] 检查 Gradle Wrapper...${NC}"
if [ -f "$WRAPPER_JAR" ]; then
    echo -e "${GREEN}  [✓] gradle-wrapper.jar 已存在${NC}"
else
    echo "  下载 gradle-wrapper.jar ..."
    mkdir -p "$(dirname "$WRAPPER_JAR")"
    if command -v curl &> /dev/null; then
        curl -fsSL -o "$WRAPPER_JAR" "$WRAPPER_URL" 2>/dev/null || \
        curl -fsSL -o "$WRAPPER_JAR" "$WRAPPER_URL_ALT" 2>/dev/null || \
        { echo -e "${RED}  下载失败，请手动使用 Android Studio 打开项目${NC}"; exit 1; }
    elif command -v wget &> /dev/null; then
        wget -q -O "$WRAPPER_JAR" "$WRAPPER_URL" 2>/dev/null || \
        wget -q -O "$WRAPPER_JAR" "$WRAPPER_URL_ALT" 2>/dev/null || \
        { echo -e "${RED}  下载失败${NC}"; exit 1; }
    fi
    echo -e "${GREEN}  [✓] gradle-wrapper.jar 已下载${NC}"
fi

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  环境检查通过！现在可以构建了：${NC}"
echo -e "${GREEN}    ./build-apk.sh          # 构建 debug APK${NC}"
echo -e "${GREEN}    ./build-apk.sh release   # 构建 release APK${NC}"
echo -e "${GREEN}========================================${NC}"
