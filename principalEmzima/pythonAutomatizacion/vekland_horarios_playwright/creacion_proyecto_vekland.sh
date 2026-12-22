#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_NAME="vekland_horarios_playwright"
PROJECT_DIR="$SCRIPT_DIR/$PROJECT_NAME"
APP_DIR="$HOME/Descargas/Vekland_Microtarea_QA_Web"

mkdir -p "$PROJECT_DIR"/{test,features/pages,features/steps,reports}
cd "$PROJECT_DIR"

touch test/__init__.py \
      features/__init__.py \
      features/pages/__init__.py \
      features/steps/__init__.py \
      features/horario_cierre.feature \
      features/pages/Horario.py \
      features/steps/test.py \
      imports.py \
      conftest.py \
      configconstan.py \
      pytest.ini \
      requirements.txt \
      README.md

cat << 'EOF' > requirements.txt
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
EOF

cat << 'EOF' > pytest.ini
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
EOF

cat << 'EOF' > configconstan.py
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
EOF

cat << 'EOF' > imports.py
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
EOF

cat << 'EOF' > conftest.py
from imports import allure, pytest, base64
from playwright.sync_api import sync_playwright

from configconstan import config


@pytest.fixture(scope="session")
def browser_context():
    with sync_playwright() as p:
        browser = p.chromium.launch(
            headless=False,  # Cambiar a True si prefieres sin interfaz
            executable_path="/usr/bin/google-chrome"
        )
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
EOF

cat << 'EOF' > README.md
# Automatización QA - Horarios (Playwright en forma sincrónica + Python + pytest-bdd + Allure 2 + Allure 3 + HtmlReport)
EOF

cat << 'EOF' > abrir_allurereport_y_htmlreport_chrome.sh
#!/usr/bin/env bash

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
RESULTS="$PROJECT_DIR/reports/allure-results"
REPORTV2="$PROJECT_DIR/reports/allure-report"
REPORTV3="$PROJECT_DIR/reports/allure-report-v3"
REPORTV3All="$PROJECT_DIR/reports/allure-report-v3-all"
SINGLE_CONFIG="$PROJECT_DIR/allurerc.single.json"
HTML_REPORT="$PROJECT_DIR/reporte.html"
PORTV2=8080
PORTV3=8081
URLV2="http://127.0.0.1:$PORTV2"
URLV3="http://127.0.0.1:$PORTV3"

if [ -f "$HTML_REPORT" ]; then
    echo
    echo "===== ABRIENDO REPORTE HTML EN CHROME ====="
    google-chrome "file://$HTML_REPORT" >/dev/null 2>&1 &
else
    echo "Aviso: no se encontró $HTML_REPORT (se omite su apertura)."
fi

echo "===== GENERANDO REPORTE ALLURE 2 ====="
allure generate "$RESULTS" --clean -o "$REPORTV2" || exit 1

echo
echo "===== INICIANDO SERVIDOR LOCAL 2 ====="
if ! ss -ltn | grep -q ":$PORTV2 "; then
    nohup python3 -m http.server "$PORTV2" --directory "$REPORTV2" \
        > /tmp/allure-v2-chrome-server.log 2>&1 &
    sleep 2
fi

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
nvm use 20 >/dev/null

echo "===== GENERANDO REPORTE ALLURE 3 ====="
npx allure generate "$RESULTS" --clean || exit 1

echo
echo "===== GENERANDO REPORTE ALLURE 3 AUTOCONTENIDO ====="
npx allure generate "$RESULTS" --clean --config "$SINGLE_CONFIG" || exit 1

echo
echo "===== INICIANDO SERVIDOR LOCAL 3 ====="
if ! ss -ltn | grep -q ":$PORTV3 "; then
    nohup python3 -m http.server "$PORTV3" --directory "$REPORTV3" \
        > /tmp/allure-v3-chrome-server.log 2>&1 &
    sleep 2
fi

echo
echo "===== ABRIENDO ALLURE EN CHROME ====="
google-chrome "$URLV2" >/dev/null 2>&1 &
google-chrome "$URLV3" >/dev/null 2>&1 &
EOF

cat << 'EOF' > ejecutar_servidor_y_pruebas.sh
#!/usr/bin/env bash
set -e

APP_DIR="$HOME/Descargas/Vekland_Microtarea_QA_Web"
PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
PORT=8000

if [ ! -d "$APP_DIR" ]; then
    echo "Error: no existe la carpeta $APP_DIR"
    exit 1
fi

if [ ! -d "$PROJECT_DIR" ]; then
    echo "Error: no existe la carpeta $PROJECT_DIR"
    exit 1
fi

# 1. Levantar el servidor en su propio grupo de procesos y cerrarlo al salir
setsid bash -c "cd '$APP_DIR' && exec python3 -m http.server '$PORT' --bind 127.0.0.1 >/tmp/vekland-8000.log 2>&1" &
SERVER_PID=$!

cleanup_server() {
    if kill -0 "$SERVER_PID" 2>/dev/null; then
        kill -TERM -- "-$SERVER_PID" 2>/dev/null || kill -TERM "$SERVER_PID" 2>/dev/null || true
        sleep 0.3
        kill -KILL -- "-$SERVER_PID" 2>/dev/null || kill -KILL "$SERVER_PID" 2>/dev/null || true
    fi
    PIDS_ON_PORT=$(ss -ltnp 2>/dev/null | awk -v p=":$PORT" '$4 ~ p"$" { match($0, /pid=[0-9]+/, m); if (m[0] != "") { sub(/pid=/, "", m[0]); print m[0] } }' | sort -u)
    for pid in $PIDS_ON_PORT; do
        kill -TERM "$pid" 2>/dev/null || true
    done
}

trap cleanup_server EXIT INT TERM

# Esperar brevemente a que el servidor escuche
for _ in $(seq 1 20); do
    if ss -ltn 2>/dev/null | grep -q ":$PORT "; then
        break
    fi
    sleep 0.25
done

# 2. Ejecutar pytest en la carpeta del proyecto
cd "$PROJECT_DIR"
if [ -f "$PROJECT_DIR/.venv/bin/activate" ]; then
    # shellcheck disable=SC1091
    source "$PROJECT_DIR/.venv/bin/activate"
fi

pytest features/steps/test.py --html=reporte.html --self-contained-html

echo ""
echo "Pruebas finalizadas."
EOF

cat << 'EOF' > allurerc.json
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
EOF

cat << 'EOF' > allurerc.single.json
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
EOF

chmod +x "$PROJECT_DIR/abrir_allurereport_y_htmlreport_chrome.sh" \
         "$PROJECT_DIR/ejecutar_servidor_y_pruebas.sh"
