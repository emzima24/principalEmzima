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