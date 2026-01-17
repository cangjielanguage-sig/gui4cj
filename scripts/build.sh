#!/bin/bash
#
# gui4cj - 统一构建入口脚本
# 
# 此脚本自动检测操作系统并调用相应的构建脚本
#
# 使用方法:
#   ./scripts/build.sh              # 仅构建 native 库
#   ./scripts/build.sh native       # 仅构建 native 库
#   ./scripts/build.sh all          # 构建 native 库 + cjpm build
#   ./scripts/build.sh cjpm         # 仅运行 cjpm build (假设 native 已构建)
#   ./scripts/build.sh test         # 构建并运行测试
#   ./scripts/build.sh clean        # 清理所有构建产物
#   ./scripts/build.sh help         # 显示帮助信息
#

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# 打印带颜色的消息
info() { echo -e "${BLUE}[INFO]${NC} $1"; }
success() { echo -e "${GREEN}[OK]${NC} $1"; }
warning() { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }
header() { echo -e "${CYAN}$1${NC}"; }

# 获取脚本目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# 检测操作系统
detect_os() {
    case "$(uname -s)" in
        Linux*)     echo "linux";;
        Darwin*)    echo "macos";;
        CYGWIN*|MINGW*|MSYS*)    echo "windows";;
        *)          echo "unknown";;
    esac
}

# 检测架构
detect_arch() {
    case "$(uname -m)" in
        x86_64|amd64)   echo "x86_64";;
        aarch64|arm64)  echo "aarch64";;
        *)              echo "$(uname -m)";;
    esac
}

# 获取 target 目录名
get_target_dir() {
    local os="$1"
    local arch="$2"
    local os_name
    case "$os" in
        linux)   os_name="linux";;
        macos)   os_name="darwin";;
        windows) os_name="windows";;
        *)       os_name="linux";;
    esac
    echo "${os_name}_${arch}_llvm"
}

# 显示帮助信息
show_help() {
    echo ""
    header "gui4cj 构建系统"
    echo ""
    echo "用法: $0 [命令]"
    echo ""
    echo "命令:"
    echo "  native    仅构建 native C 库 (默认)"
    echo "  all       构建 native 库 + 仓颉库 (完整构建)"
    echo "  cjpm      仅运行 cjpm build (假设 native 已构建)"
    echo "  test      构建并运行测试"
    echo "  clean     清理所有构建产物"
    echo "  help      显示此帮助信息"
    echo ""
    echo "示例:"
    echo "  ./scripts/build.sh          # 构建 native 库"
    echo "  ./scripts/build.sh all      # 完整构建"
    echo "  ./scripts/build.sh test     # 构建并测试"
    echo ""
    echo "环境信息:"
    echo "  操作系统: $(detect_os)"
    echo "  CPU 架构: $(detect_arch)"
    echo "  项目目录: $PROJECT_DIR"
    echo ""
}

# 清理构建产物
clean() {
    echo ""
    header "=========================================="
    header "  gui4cj - 清理构建产物"
    header "=========================================="
    echo ""
    
    info "清理 native 构建目录..."
    rm -rf "$PROJECT_DIR/native/build"
    
    info "清理 target 目录..."
    rm -rf "$PROJECT_DIR/target"
    
    success "清理完成"
    echo ""
}

# 构建 native 库
build_native() {
    local os=$(detect_os)
    local arch=$(detect_arch)
    
    echo ""
    header "=========================================="
    header "  gui4cj - 构建 Native 库"
    header "=========================================="
    echo ""
    
    info "操作系统: $os"
    info "CPU 架构: $arch"
    echo ""
    
    case "$os" in
        linux)
            local script="$SCRIPT_DIR/build_linux.sh"
            if [ -f "$script" ]; then
                bash "$script"
            else
                error "未找到 Linux 构建脚本: $script"
                exit 1
            fi
            ;;
        macos)
            local script="$SCRIPT_DIR/build_macos.sh"
            if [ -f "$script" ]; then
                bash "$script"
            else
                error "未找到 macOS 构建脚本: $script"
                exit 1
            fi
            ;;
        windows)
            # Windows: 优先 PowerShell，其次 bat
            if command -v powershell &> /dev/null; then
                local script="$SCRIPT_DIR/build_windows.ps1"
                if [ -f "$script" ]; then
                    info "使用 PowerShell 构建..."
                    powershell -ExecutionPolicy Bypass -File "$script"
                else
                    error "未找到 Windows 构建脚本"
                    exit 1
                fi
            else
                local script="$SCRIPT_DIR/build_windows.bat"
                if [ -f "$script" ]; then
                    info "使用 CMD 构建..."
                    cmd /c "$script"
                else
                    error "未找到 Windows 构建脚本"
                    exit 1
                fi
            fi
            ;;
        *)
            error "不支持的操作系统: $os"
            exit 1
            ;;
    esac
}

# 运行 cjpm build
build_cjpm() {
    echo ""
    header "=========================================="
    header "  gui4cj - 构建仓颉库"
    header "=========================================="
    echo ""
    
    cd "$PROJECT_DIR"
    
    if ! command -v cjpm &> /dev/null; then
        error "cjpm 未找到，请确保已安装 Cangjie SDK 并添加到 PATH"
        exit 1
    fi
    
    info "运行 cjpm build..."
    cjpm build
    
    local os=$(detect_os)
    local arch=$(detect_arch)
    local target_dir=$(get_target_dir "$os" "$arch")
    local output_dir="$PROJECT_DIR/target/$target_dir/release/bin"
    
    echo ""
    if [ -d "$output_dir" ]; then
        success "构建完成!"
        echo ""
        info "产物目录: $output_dir"
        ls -la "$output_dir/" 2>/dev/null || true
    fi
}

# 完整构建
build_all() {
    build_native
    echo ""
    build_cjpm
    
    echo ""
    header "=========================================="
    success "完整构建完成!"
    header "=========================================="
    echo ""
}

# 构建并测试
build_test() {
    build_native
    
    echo ""
    header "=========================================="
    header "  gui4cj - 运行测试"
    header "=========================================="
    echo ""
    
    cd "$PROJECT_DIR"
    
    if ! command -v cjpm &> /dev/null; then
        error "cjpm 未找到，请确保已安装 Cangjie SDK 并添加到 PATH"
        exit 1
    fi
    
    info "运行 cjpm test..."
    cjpm test
    
    echo ""
    success "测试完成!"
    echo ""
}

# 主入口
main() {
    cd "$PROJECT_DIR"
    
    local command="${1:-native}"
    
    case "$command" in
        native|n)
            build_native
            ;;
        all|a)
            build_all
            ;;
        cjpm|c)
            build_cjpm
            ;;
        test|t)
            build_test
            ;;
        clean)
            clean
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            error "未知命令: $command"
            echo ""
            show_help
            exit 1
            ;;
    esac
}

main "$@"
