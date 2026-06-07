$ErrorActionPreference = "Stop"
$projectDir = "d:\网页\conic-learning"
$portableDir = "d:\网页\conic-learning-portable"
$zipFile = "d:\网页\conic-learning-portable.zip"

Write-Host "=== Portable Package Builder ===" -ForegroundColor Cyan
Write-Host ""

if (-not (Test-Path (Join-Path $projectDir ".next\BUILD_ID"))) {
    Write-Host "[!] Build not found, building..." -ForegroundColor Yellow
    Push-Location $projectDir
    npm run build
    Pop-Location
    if ($LASTEXITCODE -ne 0) { Write-Host "[ERROR] Build failed!" -ForegroundColor Red; pause; exit 1 }
    Write-Host "[OK] Build done" -ForegroundColor Green
}

$nodeDir = Join-Path $projectDir "nodejs"
if (-not (Test-Path (Join-Path $nodeDir "node.exe"))) {
    Write-Host "[*] Downloading portable Node.js (30MB)..." -ForegroundColor Yellow
    $nv = "v20.18.0"
    $url = "https://nodejs.org/dist/$nv/node-$nv-win-x64.zip"
    $zp = Join-Path $projectDir "node-portable.zip"
    try {
        Invoke-WebRequest -Uri $url -OutFile $zp -UseBasicParsing
        Expand-Archive -Path $zp -DestinationPath $projectDir -Force
        Move-Item (Join-Path $projectDir "node-$nv-win-x64") $nodeDir -Force
        Remove-Item $zp -Force
        Write-Host "[OK] Portable Node.js downloaded" -ForegroundColor Green
    } catch {
        Write-Host "[WARN] Download failed: $_" -ForegroundColor Yellow
        Write-Host "Recipient will need to install Node.js manually" -ForegroundColor Yellow
    }
} else {
    Write-Host "[OK] Portable Node.js exists" -ForegroundColor Green
}

if (Test-Path $portableDir) { Remove-Item $portableDir -Recurse -Force }
if (Test-Path $zipFile) { Remove-Item $zipFile -Force }

Write-Host "[*] Assembling portable package..." -ForegroundColor Yellow
New-Item -ItemType Directory -Path $portableDir -Force | Out-Null

$items = @('.next','public','prisma','src','nodejs','启动服务器.bat','start.html','start.bat','.env.example','.npmrc','package.json','package-lock.json','tsconfig.json','next.config.ts','postcss.config.mjs','next-env.d.ts','prisma.config.ts')
foreach ($it in $items) {
    $sp = Join-Path $projectDir $it
    $dp = Join-Path $portableDir $it
    if (Test-Path $sp) {
        if (Test-Path -PathType Container $sp) { Copy-Item -Path $sp -Destination $dp -Recurse -Force -ErrorAction SilentlyContinue }
        else { Copy-Item -Path $sp -Destination $dp -Force -ErrorAction SilentlyContinue }
    }
}

Copy-Item (Join-Path $projectDir ".env.example") (Join-Path $portableDir ".env.local") -Force

Write-Host "[*] Compressing (may take a few minutes)..." -ForegroundColor Yellow
try {
    $children = Get-ChildItem $portableDir
    Compress-Archive -Path $children -DestinationPath $zipFile -CompressionLevel Optimal -ErrorAction Stop
    $size = [math]::Round((Get-Item $zipFile).Length / 1MB, 1)
    Write-Host "[OK] Package created!" -ForegroundColor Green
    Write-Host "  File: $zipFile" -ForegroundColor Cyan
    Write-Host "  Size: $size MB" -ForegroundColor Cyan
} catch {
    Write-Host "[ERROR] $_" -ForegroundColor Red
    pause; exit 1
}

Remove-Item $portableDir -Recurse -Force -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "How to use:" -ForegroundColor Yellow
Write-Host "  1. Send conic-learning-portable.zip to others"
Write-Host "  2. Recipient unzips and double-clicks start.html"
Write-Host "  3. Then double-click '启动服务器.bat' to run"
Write-Host ""
if (Test-Path (Join-Path $projectDir "nodejs")) {
    Write-Host "  Portable Node.js included - no install needed" -ForegroundColor Green
} else {
    Write-Host "  Recipient needs Node.js 18+ from https://nodejs.org" -ForegroundColor Yellow
}
Read-Host "Press Enter to exit"