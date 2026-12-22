from configconstan import config,BrowserConfig  


class Horario:
    def __init__(self, page):
        """Inicializa el navegador en la instancia Horario.
        Lo solicita para comenzar e incorporarlo en el resto de las funciones"""
        self.page = page
        self.logged_in = False
    
    def screenshot_bytes(self):
        """Toma una captura de pantalla del navegador."""
        return self.page.screenshot()
    
    def open_url(self,url):
        """Ingresa a la url."""
        self.page.goto(url)

    def reset_button(self):
        """Restablece el horario."""
        self.page.locator("#restablecer").click()
    
    def submit_button(self):
        """Envía el formulario haciendo clic en Guardar."""
        self.page.get_by_role("button", name="Guardar").click()
        
    def submit_buttom_and_capture(self):
        """Envía el formulario y devuelve los bytes de la captura inmediata."""
        self.submit_button()
        return self.screenshot_bytes()
    
    def fill_opening_time(self, time_24h: str):
        """Rellena el campo Apertura en formato HH:MM (24h)."""
        self.page.locator("#apertura").fill(time_24h.strip())

    def fill_closing_time(self, time_24h: str):
        """Rellena el campo Cierre en formato HH:MM (24h)."""
        self.page.locator("#cierre").fill(time_24h.strip())
    
    def get_validation_message_locator(self, expected_message: str):
        """Devuelve el locator correspondiente al mensaje de éxito (#status) o error (#error)."""
        clean_msg = expected_message.strip()
        if clean_msg in ("Horario guardado.", "Datos restablecidos."):
            return self.get_status_locator()
        return self.page.locator("#error")
    
    def get_status_locator(self):
        """Devuelve el locator del mensaje de estado (#status)."""
        return self.page.locator("#status")

    def reload_page(self):
        """Recarga la página actual."""
        self.page.reload(wait_until="domcontentloaded")

    def get_opening_locator(self):
        """Devuelve el input de hora de apertura (#apertura)."""
        return self.page.locator("#apertura")

    def get_closing_locator(self):
        """Devuelve el input de hora de cierre (#cierre)."""
        return self.page.locator("#cierre")