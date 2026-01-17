#
# gui4cj - Windows 原生库构建脚本 (PowerShell)
#
# 支持架构: x86_64, ARM64
# 支持编译器: MSVC, MinGW
#
# 功能:
#   1. 检测系统架构和编译器
#   2. 检查依赖
#   3. 使用 CMake 编译 native 库
#   4. 将库文件复制到仓颉产物目录
#
# 使用方法:
#   .\scripts\build_windows.ps1
#

$ErrorActionPreference = "Stop"

# 颜色输出函数
function Write-Info($msg) { Write-Host "[INFO] $msg" -ForegroundColor Blue }
function Write-Success($msg) { Write-Host "[OK] $msg" -ForegroundColor Green }
function Write-Warning($msg) { Write-Host "[WARN] $msg" -ForegroundColor Yellow }
function Write-Error($msg) { Write-Host "[ERROR] $msg" -ForegroundColor Red }

Write-Host ""
Write-Host "========================================"
Write-Host "  gui4cj - Windows Native 库构建"
Write-Host "========================================"
Write-Host ""

# 获取脚本目录
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectDir = Split-Path -Parent $ScriptDir
$NativeDir = Join-Path $ProjectDir "native"
$BuildDir = Join-Path $NativeDir "build"

# 检测架构
$TargetArch = switch ($env:PROCESSOR_ARCHITECTURE) {
    "AMD64" { "x86_64" }
    "ARM64" { "aarch64" }
    default { $env:PROCESSOR_ARCHITECTURE }
}

# 输出目录
$OutputDir = Join-Path $ProjectDir "target\windows_${TargetArch}_llvm\release\bin"
$LibName = "gui4cj_native.dll"

Write-Info "项目目录: $ProjectDir"
Write-Info "目标架构: $TargetArch"
Write-Info "输出目录: $OutputDir"
Write-Host ""

# ========================================
# 检查构建工具
# ========================================
Write-Host "检查构建工具..."

# 检查 CMake
$cmake = Get-Command cmake -ErrorAction SilentlyContinue
if (-not $cmake) {
    Write-Error "cmake 未找到"
    Write-Host "        请安装 CMake: https://cmake.org/download/"
    exit 1
}
Write-Success "cmake"

# 检查编译器
$Compiler = $null
$Generator = $null

# 尝试 MSVC
$cl = Get-Command cl -ErrorAction SilentlyContinue
if ($cl) {
    $Compiler = "MSVC"
    # 检测 VS 版本
    $vsWhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    if (Test-Path $vsWhere) {
        $vsVersion = & $vsWhere -latest -property catalog_productLineVersion 2>$null
        if ($vsVersion -eq "2022") {
            $Generator = "Visual Studio 17 2022"
        } elseif ($vsVersion -eq "2019") {
            $Generator = "Visual Studio 16 2019"
        } else {
            $Generator = "Visual Studio 17 2022"
        }
    } else {
        $Generator = "Visual Studio 17 2022"
    }
    Write-Success "MSVC ($Generator)"
}

# 尝试 MinGW
if (-not $Compiler) {
    $gcc = Get-Command gcc -ErrorAction SilentlyContinue
    if ($gcc) {
        $Compiler = "MinGW"
        $Generator = "MinGW Makefiles"
        Write-Success "MinGW GCC"
    }
}

if (-not $Compiler) {
    Write-Error "未找到编译器"
    Write-Host "        请安装以下之一:"
    Write-Host "        - Visual Studio 2022 (带 C++ 工具)"
    Write-Host "        - MinGW-w64"
    exit 1
}

Write-Host ""

# ========================================
# 检查源文件
# ========================================
$cmakeFile = Join-Path $NativeDir "CMakeLists.txt"
if (-not (Test-Path $cmakeFile)) {
    Write-Error "未找到 CMakeLists.txt: $cmakeFile"
    exit 1
}

$sourceFile = Join-Path $NativeDir "gui4cj_native.c"
if (-not (Test-Path $sourceFile)) {
    Write-Error "未找到源文件: $sourceFile"
    exit 1
}

# ========================================
# 创建目录
# ========================================
Write-Info "创建构建目录..."
New-Item -ItemType Directory -Force -Path $BuildDir | Out-Null
New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

# ========================================
# 配置 CMake
# ========================================
Write-Host ""
Write-Info "配置 CMake..."
Push-Location $BuildDir

try {
    if ($Compiler -eq "MSVC") {
        $arch = if ($TargetArch -eq "aarch64") { "ARM64" } else { "x64" }
        & cmake -DCMAKE_BUILD_TYPE=Release -G $Generator -A $arch $NativeDir
    } else {
        & cmake -DCMAKE_BUILD_TYPE=Release -G $Generator $NativeDir
    }
    
    if ($LASTEXITCODE -ne 0) {
        Write-Error "CMake 配置失败"
        exit 1
    }
}
finally {
    Pop-Location
}

# ========================================
# 编译
# ========================================
Write-Host ""
Write-Info "编译 Native 库..."
Push-Location $BuildDir

try {
    & cmake --build . --config Release
    
    if ($LASTEXITCODE -ne 0) {
        Write-Error "编译失败"
        exit 1
    }
}
finally {
    Pop-Location
}

# ========================================
# 查找并复制 DLL
# ========================================
Write-Host ""
Write-Info "复制库文件到仓颉产物目录..."

$dllPath = $null

# 搜索可能的位置
$possiblePaths = @(
    (Join-Path $BuildDir "Release\$LibName"),
    (Join-Path $BuildDir $LibName),
    (Join-Path $BuildDir "Debug\$LibName")
)

foreach ($path in $possiblePaths) {
    if (Test-Path $path) {
        $dllPath = $path
        break
    }
}

# 递归搜索
if (-not $dllPath) {
    $found = Get-ChildItem -Path $BuildDir -Filter $LibName -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($found) {
        $dllPath = $found.FullName
    }
}

if (-not $dllPath) {
    Write-Error "编译后未找到库文件"
    Write-Host "        搜索目录: $BuildDir"
    Get-ChildItem -Path $BuildDir -Filter "*.dll" -Recurse
    exit 1
}

Write-Success "找到: $dllPath"

# 复制到产物目录
Copy-Item -Path $dllPath -Destination $OutputDir -Force
Write-Success "已复制: $OutputDir\$LibName"

# 如果是 MSVC，也复制 .lib 文件
if ($Compiler -eq "MSVC") {
    $libFile = Join-Path $BuildDir "Release\gui4cj_native.lib"
    if (Test-Path $libFile) {
        Copy-Item -Path $libFile -Destination $OutputDir -Force
        Write-Success "已复制: $OutputDir\gui4cj_native.lib"
    }
}

# ========================================
# 完成
# ========================================
Write-Host ""
Write-Host "========================================"
Write-Success "Windows Native 库构建完成!"
Write-Host "========================================"
Write-Host ""
Write-Host "库文件位置:"
Write-Host "  $OutputDir\$LibName"
Write-Host ""
Write-Host "下一步:"
Write-Host "  运行 'cjpm build' 构建仓颉库"
Write-Host ""
