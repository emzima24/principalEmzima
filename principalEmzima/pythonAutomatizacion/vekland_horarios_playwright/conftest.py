from imports import allure, pytest, base64 
from playwright.sync_api import sync_playwright

from configconstan import config


@pytest.fixture(scope="session")
def browser_context():
    with sync_playwright() as p:
        browser = p.chromium.launch(headless=False,  # Cambiar a True si prefieres sin interfaz
        executable_path="/usr/bin/google-chrome")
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