# Automatización QA - Horarios (Playwright en forma sincrónica + Python + pytest-bdd + Allure 2 + Allure 3 + HtmlReport)

El controlador de la página fue diseñado para administrar los métodos reutilizables de la clase `Horario` (**`features/pages/Horario.py`**).

El archivo **`features/horario_cierre.feature`** define los escenarios de prueba mediante BDD (Gherkin) con etiquetas por flujo (`@time-coherence`, `@reload`, `@reset`), permitiendo una lectura clara como casos de prueba.

## Sobre el archivo `features/pages/Horario.py`
Implementa el patrón *Page Object Model* (POM) encapsulando los selectores y acciones sobre la interfaz de horarios (`horarios.html`):

* **Navegación y carga:** apertura de la URL configurada y espera de disponibilidad de los controles de días, horarios y botones de acción.
* **Gestión de horarios por día:** selección de días de la semana, configuración de horas de apertura y cierre, y validación de coherencia horaria (`@time-coherence`).
* **Persistencia y reinicio:** verificación del estado guardado tras recargar el navegador (`@reload`) y restauración de valores predeterminados mediante la acción de reinicio (`@reset`).
* **Consultas de estado:** obtención de mensajes de validación, estados de campos y valores actuales para realizar las aserciones en los pasos de prueba.

## Sobre el archivo `features/steps/test.py`
Contiene la implementación de los pasos BDD (*Given / When / Then*) vinculados a `features/horario_cierre.feature` mediante `pytest-bdd`:

* **Orquestación de escenarios:** conecta cada paso en lenguaje Gherkin con los métodos de la clase `Horario` en `Horario.py`.
* **Evidencias visuales:** invoca las fixtures `allure_attach` y `html_attach` en puntos clave y verificaciones finales para adjuntar capturas de pantalla tanto en Allure como en `reporte.html`.
* **Aserciones:** valida los resultados esperados en pantalla (coherencia de rangos horarios, persistencia después de recarga y restablecimiento tras reinicio).

## Sobre el archivo `configconstan.py`
Contiene 2 clases y una instancia de configuración:

* `BrowserConfig`: contiene la URL base (`BASE_URL`) y las constantes de tiempos de espera en milisegundos (`TIMEOUTLOW`, `TIMEOUTMEDIUM`, `TIMEOUTHIGH`).
* `Config`: define el entorno en combinación con la opción `--env` de pytest. Por defecto se reconoce el entorno `"local"`, pudiendo ampliarse si se requieren nuevos entornos.

## Sobre el archivo `conftest.py`
Contiene:

* `browser_context` y `page`: fixtures para administrar el ciclo de vida del navegador Chromium y cada página durante las pruebas.
* `allure_attach`: fixture que define el método de captura de imágenes en formato PNG para adjuntar evidencia en Allure.
* `html_attach`: fixture que guarda las capturas PNG en memoria para incrustarlas en base64 dentro del reporte HTML autocontenido (`reporte.html`).
* `pytest_addoption` y `set_environment`: establecen el uso de `--env` desde la terminal, predefiniendo el entorno como `'local'`.
* `pytest_bdd_before_scenario`, `pytest_bdd_before_step`, `pytest_bdd_after_step`, `pytest_bdd_step_error` y `pytest_runtest_makereport`: hooks que inyectan títulos dinámicos por combinación de datos, parámetros separados, etiquetas BDD (`tags`), pasos ejecutados (`Given/When/Then`) y capturas tanto en Allure como en `reporte.html`.

## Sobre el archivo `pytest.ini`
Contiene:

* El directorio definido por defecto para los resultados de Allure (`--alluredir=reports/allure-results --clean-alluredir`), la ruta de descubrimiento de pruebas (`testpaths = features/steps`) y los marcadores personalizados (`bdd`, `time-coherence`, `reload`, `reset`, entre otros) para filtrar ejecuciones con `pytest -m`.

## Sobre el archivo `imports.py`
Centraliza todas las librerías e importaciones necesarias para el proyecto, permitiendo que cada archivo `.py` importe únicamente lo que necesita desde `imports`.

## Sobre el archivo `requirements.txt`
Lista las dependencias exactas del proyecto para instalarlas dentro del entorno virtual de Python (`.venv`).

## Sobre el archivo **allurerc.json:** configura el directorio de salida (`./reports/allure-report-v3`), el idioma en español y la opción `singleFile: false` por defecto.
Si el archivo se llama allurerc.single.json, configura el output como `./reports/allure-report-v3-all` y activa `singleFile: true` para generar un único HTML autocontenido con Allure 3

## Sobre el archivo `ejecutar_servidor_y_pruebas.sh` o `.ps1`
Script de automatización integral (Linux/macOS con `.sh` y Windows con `.ps1`) que orquesta todo el flujo de ejecución de las pruebas de extremo a extremo (E2E):

* **Servidor web local:** levanta en segundo plano el servidor HTTP de Python en `http://127.0.0.1:8000` apuntando a la carpeta de la aplicación web (`Descargas/Vekland_Microtarea_QA_Web/`).
* **Entorno y ejecución de pruebas:** activa automáticamente el entorno virtual `.venv` del proyecto y ejecuta `pytest features/steps/test.py --html=reporte.html --self-contained-html`.
* **Cierre limpio:** al finalizar las pruebas (o si se interrumpe la ejecución con `Ctrl+C`), detiene automáticamente el servidor local y libera el puerto `8000`.

## Sobre el archivo `abrir_allurereport_y_htmlreport_chrome.sh` o `.ps1`
Script ejecutable (Linux/macOS con `.sh` y Windows con `.ps1`) diseñado para generar y abrir en Google Chrome los tres formatos de reporte en paralelo sin bloquear la terminal:

* **Reporte HTML autocontenido:** abre directamente `reporte.html` en Chrome.
* **Allure Report 2:** genera el reporte estático en `reports/allure-report`, levanta un servidor HTTP local en segundo plano en el puerto `8080` (`http://127.0.0.1:8080`) y lo abre en Chrome.
* **Allure Report 3:** activa Node 20 (vía `nvm` en Linux/macOS), genera el reporte con `npx allure` en `reports/allure-report-v3`, levanta un segundo servidor HTTP local en el puerto `8081` (`http://127.0.0.1:8081`) y lo abre en Chrome.

## Sobre las pruebas y los reportes

### Pruebas al sistema de forma estándar
Mediante el archivo **`test.py`** en la carpeta `features/steps` se ejecutan los escenarios definidos en Gherkin (`horario_cierre.feature`), incluyendo capturas de pantalla, etiquetas BDD (`@time-coherence`, `@reload`, `@reset`) y generación de resultados para **Allure** y **HTML Report**.

1) Iniciar el servidor local desde la carpeta donde se ubica la aplicación web:
   ```bash
   python3 -m http.server 8000 --bind 127.0.0.1
   ```
2) Activar el entorno virtual de Python en la carpeta del proyecto de pruebas:
   * **Linux/macOS:**
     ```bash
     source .venv/bin/activate
     ```
   * **Windows (PowerShell):**
     ```powershell
     .\.venv\Scripts\Activate.ps1
     ```
3) Ejecutar las pruebas con `pytest-bdd` y generar el reporte HTML autocontenido:
   ```bash
   pytest features/steps/test.py --html=reporte.html --self-contained-html
   ```

### Visualización de los reportes de forma estándar
4) Para levantar y abrir el informe de **Allure versión 2**:
   ```bash
   allure serve ./reports/allure-results
   ```
5) Para generar y abrir el informe de **Allure versión 3** *(requiere Node 20 activo, por ejemplo vía `nvm use 20`)*:
   ```bash
   npx allure generate reports/allure-results --clean && npx allure open reports/allure-report-v3
   ```
6) Para generar el informe de **Allure versión 3 autocontenido**:
   ```bash
   npx allure generate reports/allure-results --clean --config allurerc.single.json
   ```

### Pruebas al sistema en una sola ejecución de terminal
Para levantar automáticamente el servidor web en el puerto `8000`, activar el entorno virtual, ejecutar las pruebas y cerrar el servidor al terminar:
* **Linux/macOS:** `./ejecutar_servidor_y_pruebas.sh`
* **Windows (PowerShell):** `.\ejecutar_servidor_y_pruebas.ps1`

### Visualización de los reportes en una sola ejecución de terminal
Para generar y abrir simultáneamente en Google Chrome los reportes de **Allure 2**, **Allure 3** y **reporte.html**:
* **Linux/macOS:** `./abrir_allurereport_y_htmlreport_chrome.sh`
* **Windows (PowerShell):** `.\abrir_allurereport_y_htmlreport_chrome.ps1`

