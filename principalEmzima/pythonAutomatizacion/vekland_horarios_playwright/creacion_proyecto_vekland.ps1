$ErrorActionPreference = "Stop"

$ScriptDir   = $PSScriptRoot
$ProjectName = "vekland_horarios_playwright"
$ProjectDir  = Join-Path $ScriptDir $ProjectName
$AppDir      = Join-Path $HOME "Descargas\Vekland_Microtarea_QA_Web"

$SubDirs = @(
    "test",
    "features\pages",
    "features\steps",
    "reports"
)

foreach ($Sub in $SubDirs) {
    New-Item -ItemType Directory -Force -Path (Join-Path $ProjectDir $Sub) | Out-Null
}

$EmptyFiles = @(
    "test\__init__.py",
    "features\__init__.py",
    "features\pages\__init__.py",
    "features\steps\__init__.py",
    "features\horario_cierre.feature",
    "features\pages\Horario.py",
    "features\steps\test.py",
    "imports.py",
    "conftest.py",
    "configconstan.py",
    "pytest.ini",
    "requirements.txt",
    "README.md"
)

foreach ($File in $EmptyFiles) {
    $FullPath = Join-Path $ProjectDir $File
    if (-not (Test-Path $FullPath)) {
        New-Item -ItemType File -Path $FullPath | Out-Null
    }
}

@'
allure-pytest==2.13.5
allure-python-commons==2.13.5
attrs==26.1.0
exceptiongroup==1.3.2
gherkin-official==29.0.0
greenlet==3.1.1
iniconfig==2.3.1
Jinja2==3.1.6
Mako==1.4.3
MarkupSafe==3.0.4
packaging==26.4
parse==1.22.4
parse_type==0.6.6
playwright==1.49.1
pluggy==1.7.0
pyee==12.0.0
pytest==8.3.3
pytest-bdd==8.1.0
pytest-html==4.1.1
pytest-metadata==3.1.1
six==1.17.0
tomli==2.5.0
typing_extensions==4.16.0
'@ | Set-Content -Path (Join-Path $ProjectDir "requirements.txt") -Encoding UTF8

@'
[pytest]
markers =
    bdd: Behavior-driven development test
    chrome: seleccion por navegador chrome
    edge: seleccion por navegador edge
    firefox: seleccion por navegador firefox
    time-coherence: Validacion de coherencia entre hora de apertura y cierre
    persistence: Verificacion de persistencia tras recargar la pagina
    reset: Verificacion de restablecimiento de campos a valores iniciales
addopts = --alluredir=reports/allure-results --clean-alluredir
testpaths = test
'@ | Set-Content -Path (Join-Path $ProjectDir "pytest.ini") -Encoding UTF8

@'
class BrowserConfig:
    """Clase para gestionar las constantes en la automatización."""
    # URLS
    BASE_URL = "http://127.0.0.1:8000/horarios.html"

    # Configuración de timeouts (en milisegundos)
    TIMEOUTLOW = 2000
    TIMEOUTMEDIUM = 4000
    TIMEOUTHIGH = 6000


class Config:
    def __init__(self):
        self.env = "local"
        self.base_url = BrowserConfig.BASE_URL

    def set_environment(self, env: str):
        self.env = env
        self.base_url = BrowserConfig.BASE_URL


config = Config()
'@ | Set-Content -Path (Join-Path $ProjectDir "configconstan.py") -Encoding UTF8

@'
import os
import subprocess
import time
from typing import Literal

import allure
import pytest
import base64
from playwright.sync_api import Page, Playwright, expect, sync_playwright
from pytest_bdd import given, parsers, scenario, then, when

from configconstan import BrowserConfig, config
'@ | Set-Content -Path (Join-Path $ProjectDir "imports.py") -Encoding UTF8

@'
from imports import allure, pytest, base64
from playwright.sync_api import sync_playwright

from configconstan import config


@pytest.fixture(scope="session")
def browser_context():
    with sync_playwright() as p:
        browser = p.chromium.launch(headless=False)
        context = browser.new_context()
        yield context
        context.close()
        browser.close()


@pytest.fixture(scope="function")
def page(browser_context):
    page = browser_context.new_page()
    yield page
    page.close()


@pytest.fixture()
def allure_attach():
    def attach(image_bytes, name):
        allure.attach(
            image_bytes,
            name=name,
            attachment_type=allure.attachment_type.PNG,
        )
    return attach


def pytest_addoption(parser):
    """Agrega la opción '--env' para cambiar el entorno desde la línea de comandos."""
    parser.addoption(
        "--env",
        action="store",
        default="local",
        help='Selecciona el entorno: "local", "test", "prod" o "prbl"',
    )


@pytest.fixture(autouse=True)
def set_environment(pytestconfig):
    """Configura el entorno según la opción '--env'."""
    env = pytestconfig.getoption("env")
    config.set_environment(env)
    print(f"ENTORNO CONFIGURADO: {env}")


@pytest.fixture()
def html_attach(request):
    """Guarda capturas PNG en memoria para incrustarlas en pytest-html."""
    if not hasattr(request.node, "_html_screenshots"):
        request.node._html_screenshots = []

    def attach(image_bytes, name="Captura"):
        request.node._html_screenshots.append((name, image_bytes))

    return attach


def pytest_bdd_before_scenario(request, feature, scenario):
    """Título dinámico por ejemplo y parámetros separados en Allure y pytest-html."""
    allure.dynamic.feature(feature.name or "Horarios")
    allure.dynamic.story(scenario.name)

    tags = sorted(getattr(scenario, "tags", set()) or [])
    request.node._bdd_tags = tags
    for tag in tags:
        allure.dynamic.tag(tag)

    callspec = getattr(request.node, "callspec", None)
    params = callspec.params if callspec and hasattr(callspec, "params") else {}
    row = params.get("_pytest_bdd_example")

    title = scenario.name
    if isinstance(row, dict):
        for key, value in row.items():
            allure.dynamic.parameter(key, value)

        open_t = row.get("open_time", "")
        close_t = row.get("close_time", "")
        if open_t or close_t:
            title = f"{scenario.name} [{open_t} -> {close_t}]"

    request.node._dynamic_title = title
    allure.dynamic.title(title)


def pytest_bdd_before_step(request, feature, scenario, step, step_func):
    """Abre el paso en Allure y registra el paso ejecutado para pytest-html."""
    label = f"{step.keyword.strip()} {step.name}"
    ctx = allure.step(label)
    ctx.__enter__()
    if not hasattr(request.node, "_bdd_step_ctxs"):
        request.node._bdd_step_ctxs = []
    request.node._bdd_step_ctxs.append(ctx)

    if not hasattr(request.node, "_bdd_executed_steps"):
        request.node._bdd_executed_steps = []
    request.node._bdd_executed_steps.append(label)


def pytest_bdd_after_step(request, feature, scenario, step, step_func, step_func_args):
    ctxs = getattr(request.node, "_bdd_step_ctxs", [])
    if ctxs:
        ctx = ctxs.pop()
        ctx.__exit__(None, None, None)


def pytest_bdd_step_error(request, feature, scenario, step, step_func, step_func_args, exception):
    ctxs = getattr(request.node, "_bdd_step_ctxs", [])
    if ctxs:
        ctx = ctxs.pop()
        ctx.__exit__(type(exception), exception, exception.__traceback__)


@pytest.hookimpl(hookwrapper=True)
def pytest_runtest_makereport(item, call):
    outcome = yield
    report = outcome.get_result()

    dynamic_title = getattr(item, "_dynamic_title", None)
    if dynamic_title:
        report.nodeid = dynamic_title

    if report.when == "call":
        extras = getattr(report, "extras", [])
        try:
            from pytest_html import extras as html_extras

            # 0) Tags del escenario BDD si existen
            tags = getattr(item, "_bdd_tags", [])
            if tags:
                badges_html = "".join(
                    f"<span style='display:inline-block;padding:2px 8px;margin-right:6px;"
                    f"background:#eef2ff;color:#1e3a8a;border:1px solid #c7d2fe;"
                    f"border-radius:12px;font-size:12px;'>@{t}</span>"
                    for t in tags
                )
                extras.append(
                    html_extras.html(
                        f"<div style='margin:6px 0;'><strong>Tags:</strong> {badges_html}</div>"
                    )
                )

            # 1) Tabla de datos del ejemplo BDD si existen
            callspec = getattr(item, "callspec", None)
            params = callspec.params if callspec and hasattr(callspec, "params") else {}
            row = params.get("_pytest_bdd_example")
            if isinstance(row, dict) and row:
                rows_html = "".join(
                    f"<tr><th style='text-align:left;padding:4px 8px;border:1px solid #ddd;background:#f7f7f7;'>{k}</th>"
                    f"<td style='padding:4px 8px;border:1px solid #ddd;'>{v}</td></tr>"
                    for k, v in row.items()
                )
                extras.append(
                    html_extras.html(
                        f"<div style='margin:8px 0;'><strong>Datos del escenario:</strong>"
                        f"<table style='border-collapse:collapse;margin-top:4px;'>{rows_html}</table></div>"
                    )
                )

            # 2) Pasos Given/When/Then ejecutados
            steps = getattr(item, "_bdd_executed_steps", [])
            if steps:
                items_html = "".join(f"<li>{s}</li>" for s in steps)
                extras.append(
                    html_extras.html(
                        f"<div style='margin:8px 0;'><strong>Pasos BDD:</strong>"
                        f"<ul style='margin:4px 0 0 18px;'>{items_html}</ul></div>"
                    )
                )

            # 3) Capturas en base64
            screenshots = getattr(item, "_html_screenshots", [])
            for name, image_bytes in screenshots:
                b64 = base64.b64encode(image_bytes).decode("utf-8")
                html_img = (
                    f"<div style='margin:10px 0;'>"
                    f"<strong>{name}</strong><br/>"
                    f"<img src='data:image/png;base64,{b64}' "
                    f"style='max-width:720px;border:1px solid #ccc;border-radius:4px;margin-top:4px;'/>"
                    f"</div>"
                )
                extras.append(html_extras.html(html_img))

            report.extras = extras
        except Exception:
            pass
'@ | Set-Content -Path (Join-Path $ProjectDir "conftest.py") -Encoding UTF8

@'
# Automatización QA - Horarios (Playwright en forma sincrónica + Python + pytest-bdd + Allure 2 + Allure 3 + HtmlReport)
'@ | Set-Content -Path (Join-Path $ProjectDir "README.md") -Encoding UTF8

@'
{
  "name": "Allure Report v3 - Horarios",
  "output": "./reports/allure-report-v3",
  "plugins": {
    "awesome": {
      "options": {
        "reportLanguage": "es",
        "singleFile": false
      }
    }
  }
}
'@ | Set-Content -Path (Join-Path $ProjectDir "allurerc.json") -Encoding UTF8

@'
{
  "name": "Allure Report v3 (Single File) - Horarios",
  "output": "./reports/allure-report-v3-all",
  "plugins": {
    "awesome": {
      "options": {
        "reportLanguage": "es",
        "singleFile": true
      }
    }
  }
}
'@ | Set-Content -Path (Join-Path $ProjectDir "allurerc.single.json") -Encoding UTF8

@'
$ErrorActionPreference = "Stop"

$AppDir     = Join-Path $HOME "Descargas\Vekland_Microtarea_QA_Web"
$ProjectDir = $PSScriptRoot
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
    Write-Host "Iniciando servidor HTTP en http://127.0.0.1:$Port ..." -ForegroundColor Cyan
    $script:ServerProcess = Start-Process -FilePath $PythonCmd.Source `
        -ArgumentList "-m", "http.server", $Port, "--bind", "127.0.0.1" `
        -WorkingDirectory $AppDir `
        -RedirectStandardOutput $LogFile `
        -RedirectStandardError $LogFile `
        -WindowStyle Hidden `
        -PassThru

    for ($i = 0; $i -lt 20; $i++) {
        $Listening = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
        if ($Listening) {
            break
        }
        Start-Sleep -Milliseconds 250
    }

    Set-Location -Path $ProjectDir
    $VenvActivate = Join-Path $ProjectDir ".venv\Scripts\Activate.ps1"
    if (Test-Path -Path $VenvActivate) {
        . $VenvActivate
    }

    pytest features/steps/test.py --html=reporte.html --self-contained-html

    Write-Host ""
    Write-Host "Pruebas finalizadas. El servidor del puerto $Port se cerrará automáticamente." -ForegroundColor Green
}
finally {
    Stop-VeklandServer
}
'@ | Set-Content -Path (Join-Path $ProjectDir "ejecutar_servidor_y_pruebas.ps1") -Encoding UTF8

@'
$ErrorActionPreference = "Stop"

$ProjectDir   = $PSScriptRoot
$ResultsDir   = Join-Path $ProjectDir "reports\allure-results"
$ReportV2Dir  = Join-Path $ProjectDir "reports\allure-report"
$ReportV3Dir  = Join-Path $ProjectDir "reports\allure-report-v3"
$ReportV3All  = Join-Path $ProjectDir "reports\allure-report-v3-all"
$SingleConfig = Join-Path $ProjectDir "allurerc.single.json"
$HtmlReport   = Join-Path $ProjectDir "reporte.html"

$PortV2 = 8080
$PortV3 = 8081
$UrlV2  = "http://127.0.0.1:$PortV2"
$UrlV3  = "http://127.0.0.1:$PortV3"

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

Write-Host "===== ABRIENDO REPORTE HTML EN CHROME =====" -ForegroundColor Cyan
if (Test-Path $HtmlReport) {
    Start-Process -FilePath $ChromeExe -ArgumentList "file:///$($HtmlReport -replace '\\','/')"
} else {
    Write-Host "Aviso: no se encontró $HtmlReport (se omite su apertura)." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "===== GENERANDO REPORTE ALLURE 2 =====" -ForegroundColor Cyan
allure generate $ResultsDir --clean -o $ReportV2Dir
if ($LASTEXITCODE -ne 0) {
    Write-Host "Error al generar el reporte Allure 2." -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "===== INICIANDO SERVIDOR LOCAL 2 =====" -ForegroundColor Cyan
$ServerV2 = Get-NetTCPConnection -LocalPort $PortV2 -State Listen -ErrorAction SilentlyContinue
$Python = Get-Command python -ErrorAction SilentlyContinue
if (-not $Python) {
    $Python = Get-Command py -ErrorAction SilentlyContinue
}
if (-not $Python) {
    Write-Host "Python no está disponible en el PATH." -ForegroundColor Red
    exit 1
}

if (-not $ServerV2) {
    Start-Process -FilePath $Python.Source `
        -ArgumentList "-m", "http.server", $PortV2, "--directory", $ReportV2Dir `
        -WindowStyle Hidden
    Start-Sleep -Seconds 2
}

Write-Host ""
Write-Host "===== GENERANDO REPORTE ALLURE 3 =====" -ForegroundColor Cyan
npx allure generate $ResultsDir --clean
if ($LASTEXITCODE -ne 0) {
    Write-Host "Error al generar el reporte Allure 3." -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "===== GENERANDO REPORTE ALLURE 3 AUTOCONTENIDO =====" -ForegroundColor Cyan
npx allure generate $ResultsDir --clean --config $SingleConfig
if ($LASTEXITCODE -ne 0) {
    Write-Host "Error al generar el reporte Allure 3 autocontenido." -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "===== INICIANDO SERVIDOR LOCAL 3 =====" -ForegroundColor Cyan
$ServerV3 = Get-NetTCPConnection -LocalPort $PortV3 -State Listen -ErrorAction SilentlyContinue
if (-not $ServerV3) {
    Start-Process -FilePath $Python.Source `
        -ArgumentList "-m", "http.server", $PortV3, "--directory", $ReportV3Dir `
        -WindowStyle Hidden
    Start-Sleep -Seconds 2
}

Write-Host ""
Write-Host "===== ABRIENDO ALLURE EN CHROME =====" -ForegroundColor Cyan
Start-Process -FilePath $ChromeExe -ArgumentList $UrlV2
Start-Process -FilePath $ChromeExe -ArgumentList $UrlV3

Write-Host ""
Write-Host "Listo." -ForegroundColor Green
'@ | Set-Content -Path (Join-Path $ProjectDir "abrir_allurereport_y_htmlreport_chrome.ps1") -Encoding UTF8

Write-Host "Proyecto '$ProjectName' creado en: $ProjectDir" -ForegroundColor Green