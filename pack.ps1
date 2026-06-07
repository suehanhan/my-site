$src = "d:\网页\conic-learning"
$out = "d:\网页\conic-learning-portable.zip"
if (Test-Path $out) { Remove-Item $out -Force }
$bak = Join-Path $src ".env.local.bak"
if (Test-Path $bak) { Remove-Item $bak -Force }

Write-Host "=== Packaging Conic Learning ==="
Write-Host "Source: $src"
Write-Host "Output: $out"
Write-Host ""

$exclude = @('node_modules','.next','.env.local.bak','tsconfig.tsbuildinfo','pack.ps1','pack.bat')
$items = Get-ChildItem -Path $src | Where-Object { $_.Name -notin $exclude }

try {
    Compress-Archive -Path $items -DestinationPath $out -CompressionLevel Optimal
    $size = [math]::Round((Get-Item $out).Length / 1MB, 1)
    Write-Host "OK! Package created:" -ForegroundColor Green
    Write-Host "  $out" -ForegroundColor Cyan
    Write-Host "  Size: $size MB" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "How to use:"
    Write-Host "  1. Send this .zip to others"
    Write-Host "  2. They unzip and double-click start.bat"
    Write-Host "  3. First run auto-installs dependencies (needs internet)"
    Write-Host "  4. Open http://localhost:3000"
} catch {
    Write-Host "ERROR: $_" -ForegroundColor Red
    Read-Host "Press Enter"
    exit 1
}
Read-Host "Press Enter to exit"