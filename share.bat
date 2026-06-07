@echo off
chcp 65001 >nul
echo ============================================
echo    圆锥曲线专题学习 - 分享工具
echo ============================================
echo.
echo 第1步：构建生产版本...
call npm run build
if %ERRORLEVEL% neq 0 (
    echo ❌ 构建失败，请检查代码后重试。
    pause
    exit /b 1
)
echo.
echo ✅ 构建成功！
echo.
echo 第2步：启动服务器并生成公网分享链接...
echo.
echo 请稍候，正在启动服务...
echo 注意：首次使用会提示输入一个临时邮箱地址（随意输入即可）
echo.
npx localtunnel --port 3000
pause
