from configconstan import BrowserConfig, config
from features.pages.Horario import Horario
from imports import allure, expect, given, parsers, pytest, scenario, then, when

URL = BrowserConfig.BASE_URL


# @allure.title("Test de ejemplo horario validos y no validos")
@scenario("../horario_cierre.feature", "Validate opening and closing time combinations")
def test_bdd():
    pass

# @allure.step("Ingresar a la página")
@given(parsers.parse('I am on the schedules page at "{url}"'))
def i_am_on_the_schedules_page_at(page, url):
    global horario
    horario = Horario(page)
    horario.open_url(URL)

# @allure.step("Restablecer datos")
@given("the schedule is reset to the initial values")
@when("the schedule is reset to the initial values")
def and_the_schedule_is_reset_to_the_initial_values(allure_attach,html_attach):
    horario.reset_button()
    screenshot = horario.screenshot_bytes()
    allure_attach(screenshot, "Pantalla de inicio limpio restablecido")
    html_attach(screenshot, "Pantalla de inicio limpio restablecido")
    
# @allure.step("Rellenar el horario de apertura en formato 24 Horas")
@when(parsers.parse("I fill the Opening field with {open_time}"))
def when_i_fill_the_opening_field(open_time,allure_attach,html_attach):
    horario.fill_opening_time(open_time)
    # screenshot = horario.screenshot_bytes()
    # allure_attach(horario.screenshot_bytes(), "Pantalla de horario de apertura")
    # html_attach(screenshot, "Pantalla de horario de apertura")
    
# @allure.step("Rellenar el horario de cierre en formato 24 Horas")
@when(parsers.parse("I fill the Closing field with {close_time}"))
def when_i_fill_the_closing_field(close_time,allure_attach,html_attach):
    horario.fill_closing_time(close_time)
    screenshot = horario.screenshot_bytes()
    allure_attach(screenshot, "Pantalla de horario de apertura y cierre antes de guardar")
    html_attach(screenshot, "Pantalla de horario de apertura y cierre antes de guardar")
    

# @allure.step("Hacer click en guardar")
@when("I submit the schedule form")
def when_i_submit_the_schedule_form():
    horario.submit_button()

# @allure.step("Validar que el mensaje se corresponde según sea válido el horario apertura/cierrre")    
@then(parsers.parse("a validation alert should be displayed saying {message}"))
def then_validation_alert_should_be_displayed(message, allure_attach,html_attach):
    expected_text = message.strip().strip('"')
    target = horario.get_validation_message_locator(expected_text)

    expect(target).to_be_visible()
    expect(target).to_have_text(expected_text)

    screenshot = horario.screenshot_bytes()
    allure_attach(
        screenshot,
        f"Resultado validación - {expected_text}",
    )
    html_attach(screenshot, f"Resultado validación - {expected_text}")
    

@allure.title("Test de persistencia pos reload")
@scenario(
    "../horario_cierre.feature",
    "Verify schedule persists after page reload",
)
def test_verify_schedule_persists_after_page_reload():
    """Escenario BDD para verificar que tras recargar se conserva el horario válido."""
    pass

# @allure.step("Hacer click en guardar y guardar la foto del resultado")
@when("I submit the schedule form capturing the result")
def when_i_submit_the_schedule_form_capturing_the_result(allure_attach,html_attach):
    screenshot = horario.submit_buttom_and_capture()
    allure_attach(screenshot, "Inmediatamente despues de click en submit")
    html_attach(screenshot, "Inmediatamente despues de click en submit")

# @allure.step("Hacer click en recargar la página")
@when("I reload the schedules page")
def step_reload_schedules_page():
    horario.reload_page()


# @allure.step("Confirmar el valor de apertura")
@then(parsers.parse("the Opening field should have value {expected_open}"))
def step_check_opening_value(expected_open):
    expect(horario.get_opening_locator()).to_have_value(expected_open.strip())


# @allure.step("Confirmar el valor de cierre y evaluar la persisitencia pos recarga de la página")
@then(parsers.parse("the Closing field should have value {expected_close}"))
def step_check_closing_value(expected_close, allure_attach,html_attach):
    expect(horario.get_closing_locator()).to_have_value(expected_close.strip())
    screenshot = horario.screenshot_bytes()
    allure_attach(
        screenshot,
        "Persistencia tras recarga",
    )
    html_attach(screenshot, "Persistencia tras recarga")

@allure.title("Test de reestablecimiento de las horas")
@scenario(
    "../horario_cierre.feature",
    "Verify schedule fields reset to initial values",
)
def test_verify_schedule_fields_reset_to_initial_values():
    """Escenario BDD para verificar que al restablecer vuelven los valores iniciales y el mensaje."""
    pass