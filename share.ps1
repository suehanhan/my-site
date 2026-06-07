$port = 3000

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  圆锥曲线学习系统 - 公网分享" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

# 检查服务器
try {
    $null = Invoke-WebRequest -Uri "http://localhost:$port" -TimeoutSec 3 -UseBasicParsing
    Write-Host "[OK] 服务器运行中" -ForegroundColor Green
} catch {
    Write-Host "[错误] 服务器未运行！请先启动 npm start" -ForegroundColor Red
    pause
    exit 1
}

Write-Host ""
Write-Host "使用 Pinggy 创建公网隧道..." -ForegroundColor Yellow
Write-Host "隧道建立后下方会显示链接 (https://xxx.pinggy.io)" -ForegroundColor Yellow
Write-Host "将此链接发送给其他人即可访问" -ForegroundColor Yellow
Write-Host ""
Write-Host "按 Ctrl+C 可关闭隧道" -ForegroundColor Gray
Write-Host ""

ssh -o StrictHostKeyChecking=no -p 443 -R0:localhost:$port a.pinggy.io
pause
