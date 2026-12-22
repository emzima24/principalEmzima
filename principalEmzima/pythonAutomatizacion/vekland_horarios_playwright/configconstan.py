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
