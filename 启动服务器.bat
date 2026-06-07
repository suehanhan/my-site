@echo off
chcp 65001 >nul
title 圆锥曲线专题学习系统 - 启动服务器

echo ============================================
echo   圆锥曲线专题学习系统
echo   正在启动本地服务器…
echo ============================================
echo.

REM ========== 1. 找 Node.js ==========
set "NODE_CMD=node"
if exist "nodejs\node.exe" (
    set "NODE_CMD=nodejs\node.exe"
    set "NPM_CMD=nodejs\npm.cmd"
    set "NPX_CMD=nodejs\npx.cmd"
    goto :found_node
)

where node >nul 2>&1
if %ERRORLEVEL% equ 0 goto :found_node

echo [!] 未检测到 Node.js
echo.
echo 正在尝试下载便携版 Node.js（约 30MB）...
echo.

where curl >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo [错误] 本机缺少 curl，无法自动下载 Node.js。
    echo 请手动访问 https://nodejs.org 安装 Node.js 18+
    pause
    exit /b 1
)

set NODE_VER=v20.18.0
set NODE_URL=https://nodejs.org/dist/%NODE_VER%/node-%NODE_VER%-win-x64.zip
set NODE_ZIP=node-portable.zip

curl -L --progress-bar -o "%NODE_ZIP%" "%NODE_URL%"
if %ERRORLEVEL% neq 0 (
    echo [错误] 下载失败，请检查网络后重试。
    del "%NODE_ZIP%" >nul 2>&1
    pause
    exit /b 1
)

echo 正在解压...
powershell -NoProfile -Command "Expand-Archive -Path '%NODE_ZIP%' -DestinationPath '.' -Force" >nul 2>&1
move "node-%NODE_VER%-win-x64" "nodejs" >nul 2>&1
del "%NODE_ZIP%" >nul 2>&1

set "NODE_CMD=nodejs\node.exe"
set "NPM_CMD=nodejs\npm.cmd"
set "NPX_CMD=nodejs\npx.cmd"
echo [OK] Node.js 便携版已就绪

:found_node
echo [OK] Node.js: 
%NODE_CMD% -v

REM ========== 2. 安装依赖（首次需要）==========
if not exist "node_modules" (
    echo.
    echo [*] 首次启动，正在安装依赖（约 2-5 分钟，需联网）...
    call "%NPM_CMD%" install --no-audit --no-fund --legacy-peer-deps
    if %ERRORLEVEL% neq 0 (
        echo [错误] 依赖安装失败
        pause
        exit /b 1
    )
    echo [OK] 依赖安装完成
) else (
    echo [OK] 依赖已存在
)

REM ========== 3. 初始化数据库 ==========
echo.
echo [*] 初始化数据库...
call "%NPX_CMD%" prisma generate >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo [错误] 数据库初始化失败
    pause
    exit /b 1
)
echo [OK] 数据库就绪

REM ========== 4. 构建（首次需要）==========
if not exist ".next\BUILD_ID" (
    echo.
    echo [*] 首次启动，正在构建前端（约 1-2 分钟）...
    call "%NPM_CMD%" run build
    if %ERRORLEVEL% neq 0 (
        echo [错误] 构建失败
        pause
        exit /b 1
    )
    echo [OK] 构建完成
) else (
    echo [OK] 构建缓存已存在
)

REM ========== 5. 启动 ==========
echo.
echo ============================================
echo   服务器已启动！
echo.
echo   🌐 http://localhost:3000
echo.
echo   关闭方式: 按 Ctrl+C 或关闭此窗口
echo ============================================
echo.

start http://localhost:3000
call "%NPM_CMD%" start

pause
