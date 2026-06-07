@echo off
chcp 65001 >nul
title 圆锥曲线专题学习系统

echo ============================================
echo   圆锥曲线专题学习系统 - 一键启动
echo ============================================
echo.

REM 检查 Node.js
where node >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo [错误] 未检测到 Node.js！
    echo 请先访问 https://nodejs.org 下载并安装 Node.js 18+ 版本。
    echo 安装完成后重新双击本文件。
    pause
    exit /b 1
)

echo [✓] Node.js 已安装
node -v

REM 检查 node_modules
if not exist "node_modules" (
    echo.
    echo [提示] 首次启动需要下载依赖（约 2-5 分钟），请保持网络畅通...
    echo.
    npm install --no-audit --no-fund --legacy-peer-deps
    if %ERRORLEVEL% neq 0 (
        echo [错误] 依赖安装失败，请检查网络后重试。
        pause
        exit /b 1
    )
    echo [✓] 依赖安装完成
) else (
    echo [✓] 依赖已存在
)

REM 生成 Prisma 客户端
echo.
echo [*] 初始化数据库...
npx prisma generate >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo [错误] 数据库初始化失败。
    pause
    exit /b 1
)
echo [✓] 数据库就绪

REM 检查 .next 构建缓存
if not exist ".next\BUILD_ID" (
    echo.
    echo [提示] 首次启动需要构建前端（约 1-2 分钟）...
    npm run build
    if %ERRORLEVEL% neq 0 (
        echo [错误] 构建失败，请检查后重试。
        pause
        exit /b 1
    )
    echo [✓] 构建完成
) else (
    echo [✓] 构建缓存已存在
)

echo.
echo ============================================
echo   🚀 启动服务器...
echo ============================================
echo.
echo   本地访问:  http://localhost:3000
echo   局域网访问: 按 Wi-Fi 实际 IP:3000
echo.
echo   关闭方式: 按 Ctrl+C 或关闭此窗口
echo.
echo ============================================
echo.

npm start
pause
