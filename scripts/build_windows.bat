@echo off
REM ========================================
REM gui4cj - Windows 原生库构建脚本 (CMD)
REM ========================================
REM
REM 支持架构: x86_64
REM 支持编译器: MSVC, MinGW
REM
REM 功能:
REM   1. 检测系统架构和编译器
REM   2. 检查依赖
REM   3. 使用 CMake 编译 native 库
REM   4. 将库文件复制到仓颉产物目录
REM
REM 使用方法:
REM   scripts\build_windows.bat
REM

setlocal enabledelayedexpansion

echo.
echo ========================================
echo   gui4cj - Windows Native 库构建
echo ========================================
echo.

REM 获取脚本目录
set SCRIPT_DIR=%~dp0
set PROJECT_DIR=%SCRIPT_DIR%..
set NATIVE_DIR=%PROJECT_DIR%\native
set BUILD_DIR=%NATIVE_DIR%\build

REM 检测架构
if "%PROCESSOR_ARCHITECTURE%"=="AMD64" (
    set TARGET_ARCH=x86_64
) else if "%PROCESSOR_ARCHITECTURE%"=="ARM64" (
    set TARGET_ARCH=aarch64
) else (
    set TARGET_ARCH=%PROCESSOR_ARCHITECTURE%
)

REM 输出目录 - 放到仓颉产物目录
set OUTPUT_DIR=%PROJECT_DIR%\target\windows_%TARGET_ARCH%_llvm\release\bin
set LIB_NAME=gui4cj_native.dll

echo [INFO] 项目目录: %PROJECT_DIR%
echo [INFO] 目标架构: %TARGET_ARCH%
echo [INFO] 输出目录: %OUTPUT_DIR%
echo.

REM ========================================
REM 检查构建工具
REM ========================================
echo 检查构建工具...

REM 检查 CMake
where cmake >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] cmake 未找到
    echo         请安装 CMake: https://cmake.org/download/
    exit /b 1
)
echo [OK] cmake

REM 检查编译器 (优先 MSVC，其次 MinGW)
set COMPILER=
set GENERATOR=

where cl >nul 2>&1
if %errorlevel% equ 0 (
    set COMPILER=MSVC
    REM 检测 VS 版本
    set GENERATOR="Visual Studio 17 2022"
    echo [OK] MSVC (Visual Studio)
    goto :compiler_found
)

where gcc >nul 2>&1
if %errorlevel% equ 0 (
    set COMPILER=MinGW
    set GENERATOR="MinGW Makefiles"
    echo [OK] MinGW GCC
    goto :compiler_found
)

echo [ERROR] 未找到编译器
echo         请安装以下之一:
echo         - Visual Studio 2022 (带 C++ 工具)
echo         - MinGW-w64
exit /b 1

:compiler_found
echo.

REM ========================================
REM 检查源文件
REM ========================================
if not exist "%NATIVE_DIR%\CMakeLists.txt" (
    echo [ERROR] 未找到 CMakeLists.txt: %NATIVE_DIR%\CMakeLists.txt
    exit /b 1
)

if not exist "%NATIVE_DIR%\gui4cj_native.c" (
    echo [ERROR] 未找到源文件: %NATIVE_DIR%\gui4cj_native.c
    exit /b 1
)

REM ========================================
REM 创建目录
REM ========================================
echo [INFO] 创建构建目录...
if not exist "%BUILD_DIR%" mkdir "%BUILD_DIR%"
if not exist "%OUTPUT_DIR%" mkdir "%OUTPUT_DIR%"

REM ========================================
REM 配置 CMake
REM ========================================
echo.
echo [INFO] 配置 CMake...
cd /d "%BUILD_DIR%"

if "%COMPILER%"=="MSVC" (
    cmake -DCMAKE_BUILD_TYPE=Release -G %GENERATOR% -A x64 "%NATIVE_DIR%"
) else (
    cmake -DCMAKE_BUILD_TYPE=Release -G %GENERATOR% "%NATIVE_DIR%"
)

if %errorlevel% neq 0 (
    echo [ERROR] CMake 配置失败
    exit /b 1
)

REM ========================================
REM 编译
REM ========================================
echo.
echo [INFO] 编译 Native 库...
cmake --build . --config Release

if %errorlevel% neq 0 (
    echo [ERROR] 编译失败
    exit /b 1
)

REM ========================================
REM 查找并复制 DLL
REM ========================================
echo.
echo [INFO] 复制库文件到仓颉产物目录...

set DLL_PATH=
if exist "%BUILD_DIR%\Release\%LIB_NAME%" (
    set DLL_PATH=%BUILD_DIR%\Release\%LIB_NAME%
) else if exist "%BUILD_DIR%\%LIB_NAME%" (
    set DLL_PATH=%BUILD_DIR%\%LIB_NAME%
) else (
    REM 搜索 DLL
    for /r "%BUILD_DIR%" %%f in (%LIB_NAME%) do (
        set DLL_PATH=%%f
        goto :dll_found
    )
)

if not defined DLL_PATH (
    echo [ERROR] 编译后未找到库文件
    echo         搜索目录: %BUILD_DIR%
    dir /s "%BUILD_DIR%\*.dll" 2>nul
    exit /b 1
)

:dll_found
echo [OK] 找到: !DLL_PATH!

REM 复制到产物目录
copy /Y "!DLL_PATH!" "%OUTPUT_DIR%\" >nul
echo [OK] 已复制: %OUTPUT_DIR%\%LIB_NAME%

REM 如果是 MSVC，也复制 .lib 文件
if "%COMPILER%"=="MSVC" (
    set LIB_FILE=%BUILD_DIR%\Release\gui4cj_native.lib
    if exist "!LIB_FILE!" (
        copy /Y "!LIB_FILE!" "%OUTPUT_DIR%\" >nul
        echo [OK] 已复制: %OUTPUT_DIR%\gui4cj_native.lib
    )
)

REM ========================================
REM 完成
REM ========================================
echo.
echo ========================================
echo [OK] Windows Native 库构建完成!
echo ========================================
echo.
echo 库文件位置:
echo   %OUTPUT_DIR%\%LIB_NAME%
echo.
echo 下一步:
echo   运行 'cjpm build' 构建仓颉库
echo.

endlocal
exit /b 0
