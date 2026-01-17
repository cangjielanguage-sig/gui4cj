#!/bin/bash
#
# gui4cj - macOS 原生库构建脚本
# 
# 支持架构: x86_64 (Intel), arm64 (Apple Silicon)
# 
# 功能:
#   1. 检测系统架构
#   2. 检查 Homebrew 依赖
#   3. 使用 CMake 编译 native 库
#   4. 将库文件复制到仓颉产物目录
#
# 使用方法:
#   ./scripts/build_macos.sh
#

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 打印带颜色的消息
info() { echo -e "${BLUE}[INFO]${NC} $1"; }
success() { echo -e "${GREEN}[OK]${NC} $1"; }
warning() { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }

# 获取脚本目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
NATIVE_DIR="$PROJECT_DIR/native"
BUILD_DIR="$NATIVE_DIR/build"

# 检测架构
detect_arch() {
    local arch="$(uname -m)"
    case "$arch" in
        x86_64)         echo "x86_64";;
        arm64|aarch64)  echo "aarch64";;
        *)              echo "$arch";;
    esac
}

# 获取仓颉产物目录
get_output_dir() {
    local arch="$1"
    echo "$PROJECT_DIR/target/darwin_${arch}_llvm/release/bin"
}

# 检查命令是否存在
check_command() {
    local cmd="$1"
    if command -v "$cmd" &> /dev/null; then
        success "$cmd"
        return 0
    else
        error "$cmd 未找到"
        return 1
    fi
}

# 获取 Homebrew 前缀
get_homebrew_prefix() {
    if [ -d "/opt/homebrew" ]; then
        echo "/opt/homebrew"  # Apple Silicon
    else
        echo "/usr/local"      # Intel
    fi
}

# 检查 Homebrew 包
check_brew_pkg() {
    local pkg="$1"
    local prefix=$(get_homebrew_prefix)
    
    # 检查头文件或库文件是否存在
    if [ -d "$prefix/include/$pkg" ] || [ -f "$prefix/include/$pkg.h" ] || \
       [ -d "$prefix/opt/$pkg" ]; then
        success "$pkg"
        return 0
    fi
    
    # 使用 brew 检查
    if brew list "$pkg" &>/dev/null; then
        success "$pkg"
        return 0
    fi
    
    error "$pkg 未找到"
    echo "       安装命令: brew install $pkg"
    return 1
}

# 主构建流程
main() {
    echo ""
    echo "========================================"
    echo "  gui4cj - macOS Native 库构建"
    echo "========================================"
    echo ""
    
    # 检测架构
    local TARGET_ARCH=$(detect_arch)
    local OUTPUT_DIR=$(get_output_dir "$TARGET_ARCH")
    local LIB_NAME="libgui4cj_native.dylib"
    local HOMEBREW_PREFIX=$(get_homebrew_prefix)
    
    info "项目目录: $PROJECT_DIR"
    info "目标架构: $TARGET_ARCH"
    info "Homebrew: $HOMEBREW_PREFIX"
    info "输出目录: $OUTPUT_DIR"
    echo ""
    
    # 检查构建工具
    echo "检查构建工具..."
    local tools_ok=true
    check_command cmake || tools_ok=false
    check_command clang || tools_ok=false
    
    if [ "$tools_ok" != "true" ]; then
        error "缺少必要的构建工具"
        echo ""
        echo "安装命令:"
        echo "  xcode-select --install"
        echo "  brew install cmake"
        echo ""
        exit 1
    fi
    echo ""
    
    # 检查库依赖
    echo "检查库依赖..."
    local deps_ok=true
    
    # GLFW
    if [ -d "$HOMEBREW_PREFIX/include/GLFW" ] || [ -d "$HOMEBREW_PREFIX/opt/glfw" ]; then
        success "glfw"
    else
        error "glfw 未找到"
        echo "       安装命令: brew install glfw"
        deps_ok=false
    fi
    
    # libpng
    if [ -f "$HOMEBREW_PREFIX/include/png.h" ] || [ -d "$HOMEBREW_PREFIX/opt/libpng" ]; then
        success "libpng"
    else
        error "libpng 未找到"
        echo "       安装命令: brew install libpng"
        deps_ok=false
    fi
    
    if [ "$deps_ok" != "true" ]; then
        echo ""
        error "缺少必要的库依赖"
        echo ""
        echo "安装命令:"
        echo "  brew install glfw libpng"
        echo ""
        exit 1
    fi
    echo ""
    
    # 检查 native 源文件
    if [ ! -f "$NATIVE_DIR/CMakeLists.txt" ]; then
        error "未找到 CMakeLists.txt: $NATIVE_DIR/CMakeLists.txt"
        exit 1
    fi
    
    if [ ! -f "$NATIVE_DIR/gui4cj_native.c" ]; then
        error "未找到源文件: $NATIVE_DIR/gui4cj_native.c"
        exit 1
    fi
    
    # 创建目录
    info "创建构建目录..."
    mkdir -p "$BUILD_DIR"
    mkdir -p "$OUTPUT_DIR"
    
    # 运行 CMake
    echo ""
    info "配置 CMake..."
    cd "$BUILD_DIR"
    
    local CMAKE_OPTS=""
    CMAKE_OPTS="$CMAKE_OPTS -DCMAKE_BUILD_TYPE=Release"
    CMAKE_OPTS="$CMAKE_OPTS -DCMAKE_PREFIX_PATH=$HOMEBREW_PREFIX"
    CMAKE_OPTS="$CMAKE_OPTS -DCMAKE_INSTALL_RPATH=@loader_path"
    
    # 设置目标架构
    if [ "$TARGET_ARCH" = "aarch64" ]; then
        CMAKE_OPTS="$CMAKE_OPTS -DCMAKE_OSX_ARCHITECTURES=arm64"
    else
        CMAKE_OPTS="$CMAKE_OPTS -DCMAKE_OSX_ARCHITECTURES=x86_64"
    fi
    
    cmake $CMAKE_OPTS "$NATIVE_DIR"
    
    if [ $? -ne 0 ]; then
        error "CMake 配置失败"
        exit 1
    fi
    
    # 编译
    echo ""
    info "编译 Native 库..."
    local NPROC=$(sysctl -n hw.ncpu 2>/dev/null || echo 4)
    cmake --build . --config Release -j$NPROC
    
    if [ $? -ne 0 ]; then
        error "编译失败"
        exit 1
    fi
    
    # 检查编译结果
    if [ ! -f "$BUILD_DIR/$LIB_NAME" ]; then
        error "编译后未找到库文件: $BUILD_DIR/$LIB_NAME"
        echo "构建目录内容:"
        ls -la "$BUILD_DIR/"
        exit 1
    fi
    
    # 复制库文件到产物目录
    echo ""
    info "复制库文件到仓颉产物目录..."
    cp "$BUILD_DIR/$LIB_NAME" "$OUTPUT_DIR/"
    chmod 755 "$OUTPUT_DIR/$LIB_NAME"
    
    # 修复 install_name
    install_name_tool -id "@rpath/$LIB_NAME" "$OUTPUT_DIR/$LIB_NAME" 2>/dev/null || true
    
    success "已复制: $OUTPUT_DIR/$LIB_NAME"
    
    # 显示库信息
    echo ""
    info "库文件信息:"
    file "$OUTPUT_DIR/$LIB_NAME"
    
    echo ""
    info "链接依赖:"
    otool -L "$OUTPUT_DIR/$LIB_NAME" 2>/dev/null | head -20 || true
    
    echo ""
    echo "========================================"
    success "macOS Native 库构建完成!"
    echo "========================================"
    echo ""
    echo "库文件位置:"
    echo "  $OUTPUT_DIR/$LIB_NAME"
    echo ""
    echo "下一步:"
    echo "  运行 'cjpm build' 构建仓颉库"
    echo ""
}

main "$@"
