$ErrorActionPreference = "Stop"

$ProjectDir = $PSScriptRoot
$ResultsDir = Join-Path $ProjectDir "reports\allure-results"
$ReportDirV2  = Join-Path $ProjectDir "reports\allure-report"
$ReportDirV3  = Join-Path $ProjectDir "reports\allure-report-v3"
$ReportDirV3All  = Join-Path $ProjectDir "reports\allure-report-v3-all"
$HtmlReport = Join-Path $ProjectDir "reporte.html"

$PortV2 = 8080
$PortV3 = 8081
$UrlV2  = "http://127.0.0.1:$PortV2"
$UrlV3  = "http://127.0.0.1:$PortV3"

# 1. Buscar Google Chrome
$Chrome = Get-Command chrome -ErrorAction SilentlyContinue
if ($Chrome) {
    $ChromeExe = $Chrome.Source
} else {
    $ChromePaths = @(
        "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
        "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
        "$env:LocalAppData\Google\Chrome\Application\chrome.exe"
    )
    $ChromeExe = $ChromePaths | Where-Object { Test-Path $_ } | Select-Object -First 1
}

if (-not $ChromeExe) {
    Write-Host "Google Chrome no encontrado." -ForegroundColor Red
    exit 1
}

# 2. Abrir primero el reporte HTML (ya está listo en disco)
Write-Host "===== ABRIENDO REPORTE HTML EN CHROME =====" -ForegroundColor Cyan
if (Test-Path $HtmlReport) {
    Start-Process -FilePath $ChromeExe -ArgumentList "file:///$($HtmlReport -replace '\\','/')"
} else {
    Write-Host "Aviso: no se encontró $HtmlReport (se omite su apertura)." -ForegroundColor Yellow
}

# 3. Generar el reporte de Allure 2
Write-Host ""
Write-Host "===== GENERANDO REPORTE ALLURE 2 =====" -ForegroundColor Cyan
allure generate $ResultsDir --clean -o $ReportDirV2
if ($LASTEXITCODE -ne 0) {
    Write-Host "Error al generar el reporte Allure." -ForegroundColor Red
    exit 1
}

# 4. Iniciar el servidor local para Allure 2 si no está corriendo
Write-Host ""
Write-Host "===== INICIANDO SERVIDOR LOCAL V2 =====" -ForegroundColor Cyan
$ServerRunningV2 = Get-NetTCPConnection -LocalPort $PortV2 -State Listen -ErrorAction SilentlyContinue

if (-not $ServerRunningV2) {
    $Python = Get-Command python -ErrorAction SilentlyContinue
    if (-not $Python) {
        $Python = Get-Command py -ErrorAction SilentlyContinue
    }
    if (-not $Python) {
        Write-Host "Python no está disponible en el PATH." -ForegroundColor Red
        exit 1
    }

    Start-Process -FilePath $Python.Source `
        -ArgumentList "-m", "http.server", $PortV2, "--directory", $ReportDirV2 `
        -WindowStyle Hidden

    Start-Sleep -Seconds 2
}

# 5. Abrir Allure 3 en Chrome ahora que el servidor ya responde
Write-Host ""
Write-Host "===== ABRIENDO ALLURE REPORT 2 EN CHROME =====" -ForegroundColor Cyan
Start-Process -FilePath $ChromeExe -ArgumentList $UrlV2

# 6. Generar el reporte de Allure 3
Write-Host ""
Write-Host "===== GENERANDO REPORTE ALLURE 3 =====" -ForegroundColor Cyan
npx allure generate $ResultsDir --clean -o $ReportDirV3
if ($LASTEXITCODE -ne 0) {
    Write-Host "Error al generar el reporte Allure." -ForegroundColor Red
    exit 1
}

# 7. Generar el reporte de Allure 3 autocontenido
Write-Host ""
Write-Host "===== GENERANDO REPORTE ALLURE 3 AUTOCONTENIDO =====" -ForegroundColor Cyan
npx allure generate $ResultsDir --clean -o $ReportDirV3All --config allurerc.single.json
if ($LASTEXITCODE -ne 0) {
    Write-Host "Error al generar el reporte Allure." -ForegroundColor Red
    exit 1
}

# 8. Iniciar el servidor local para Allure 3 si no está corriendo
Write-Host ""
Write-Host "===== INICIANDO SERVIDOR LOCAL V3 =====" -ForegroundColor Cyan
$ServerRunningV3 = Get-NetTCPConnection -LocalPort $PortV3 -State Listen -ErrorAction SilentlyContinue

if (-not $ServerRunningV3) {
    $Python = Get-Command python -ErrorAction SilentlyContinue
    if (-not $Python) {
        $Python = Get-Command py -ErrorAction SilentlyContinue
    }
    if (-not $Python) {
        Write-Host "Python no está disponible en el PATH." -ForegroundColor Red
        exit 1
    }

    Start-Process -FilePath $Python.Source `
        -ArgumentList "-m", "http.server", $PortV3, "--directory", $ReportDirV3 `
        -WindowStyle Hidden

    Start-Sleep -Seconds 2
}

# 8. Abrir Allure 3 en Chrome ahora que el servidor ya responde
Write-Host ""
Write-Host "===== ABRIENDO ALLURE REPORT 3 EN CHROME =====" -ForegroundColor Cyan
Start-Process -FilePath $ChromeExe -ArgumentList $UrlV3

Write-Host ""
Write-Host "Listo." -ForegroundColor Green