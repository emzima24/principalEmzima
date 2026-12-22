$ErrorActionPreference = "Stop"

$AppDir     = Join-Path $HOME "Descargas\Vekland_Microtarea_QA_Web"
$ProjectDir = Join-Path $HOME "Escritorio\principalEmzima\pythonAutomatizacion\vekland_horarios_playwright"
$Port       = 8000
$LogFile    = Join-Path $env:TEMP "vekland-8000.log"

if (-not (Test-Path -Path $AppDir -PathType Container)) {
    Write-Host "Error: no existe la carpeta $AppDir" -ForegroundColor Red
    exit 1
}

if (-not (Test-Path -Path $ProjectDir -PathType Container)) {
    Write-Host "Error: no existe la carpeta $ProjectDir" -ForegroundColor Red
    exit 1
}

$PythonCmd = Get-Command python -ErrorAction SilentlyContinue
if (-not $PythonCmd) {
    $PythonCmd = Get-Command py -ErrorAction SilentlyContinue
}
if (-not $PythonCmd) {
    Write-Host "Error: Python no está disponible en el PATH." -ForegroundColor Red
    exit 1
}

$ServerProcess = $null

function Stop-VeklandServer {
    if ($script:ServerProcess -and (-not $script:ServerProcess.HasExited)) {
        try {
            Stop-Process -Id $script:ServerProcess.Id -Force -ErrorAction SilentlyContinue
        } catch {}
    }

    try {
        $Listeners = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
        if ($Listeners) {
            $Pids = $Listeners | Select-Object -ExpandProperty OwningProcess -Unique
            foreach ($ProcId in $Pids) {
                if ($ProcId -and $ProcId -ne $PID) {
                    Stop-Process -Id $ProcId -Force -ErrorAction SilentlyContinue
                }
            }
        }
    } catch {}
}

try {
    # 1. Levantar el servidor HTTP en segundo plano apuntando a APP_DIR
    Write-Host "Iniciando servidor HTTP en http://127.0.0.1:$Port ..." -ForegroundColor Cyan
    $script:ServerProcess = Start-Process -FilePath $PythonCmd.Source `
        -ArgumentList "-m", "http.server", $Port, "--bind", "127.0.0.1" `
        -WorkingDirectory $AppDir `
        -RedirectStandardOutput $LogFile `
        -RedirectStandardError $LogFile `
        -WindowStyle Hidden `
        -PassThru

    # Esperar brevemente a que el puerto escuche
    for ($i = 0; $i -lt 20; $i++) {
        $Listening = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
        if ($Listening) {
            break
        }
        Start-Sleep -Milliseconds 250
    }

    # 2. Ejecutar pytest en la carpeta del proyecto
    Set-Location -Path $ProjectDir
    $VenvActivate = Join-Path $ProjectDir ".venv\Scripts\Activate.ps1"
    if (Test-Path -Path $VenvActivate) {
        . $VenvActivate
    }

    pytest features/steps/test.py --html=reporte.html --self-contained-html

    Write-Host ""
    Write-Host "Pruebas finalizadas. El servidor del puerto $Port se cerrará automáticamente." -ForegroundColor Green
    # Write-Host "Ve a la ventana del servidor y presiona Ctrl+C para cerrarlo cuando termines." -ForegroundColor Yellow
}
finally {
    Stop-VeklandServer
}