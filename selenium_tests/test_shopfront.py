"""
Selenium Automated Test Suite for Shopfront (3-Tier Architecture)
Run against Docker Compose or Kubernetes URL:
    set APP_URL=http://localhost:3000
    pytest -v test_shopfront.py
"""

import os
import pytest
import requests
from selenium import webdriver
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import WebDriverWait

BASE_URL = os.getenv("APP_URL", "http://localhost:3000").rstrip("/")


@pytest.fixture(scope="module")
def driver():
    options = Options()
    if os.getenv("HEADLESS", "1") == "1":
        options.add_argument("--headless=new")
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--window-size=1400,900")
    browser = webdriver.Chrome(options=options)
    browser.implicitly_wait(5)
    yield browser
    browser.quit()


def test_01_homepage_loads(driver):
    """Verify the Shopfront homepage loads with exact brand and hero content."""
    driver.get(BASE_URL)
    assert "Shopfront" in driver.title
    assert "Your Claymania" in driver.page_source
    assert "Explore Catalog" in driver.page_source


def test_02_frontend_to_backend_api_health(driver):
    """Verify frontend connects to backend API and PostgreSQL database."""
    resp = requests.get(f"{BASE_URL}/health", timeout=10)
    assert resp.status_code == 200
    data = resp.json()
    assert data["status"] == "ok"
    assert data["backend"]["database"] == "connected"
    assert data["backend"]["products_count"] >= 10


def test_03_navigation_to_catalog_and_images(driver):
    """Verify clicking Explore Catalog loads seeded products with images."""
    driver.get(BASE_URL)
    driver.find_element(By.CSS_SELECTOR, ".jumbotron-editorial a[href='/products']").click()
    WebDriverWait(driver, 10).until(EC.url_contains("/products"))
    assert "All Products" in driver.page_source
    images = driver.find_elements(By.CSS_SELECTOR, ".product-image-block img")
    assert len(images) > 0, "Expected product images in catalog"
    assert images[0].get_attribute("src").endswith(".jpg")


def test_04_navigation_about_and_contact(driver):
    """Verify About and Contact navigation links render properly."""
    driver.get(BASE_URL)
    driver.find_element(By.LINK_TEXT, "About").click()
    WebDriverWait(driver, 10).until(lambda d: "Handmade in Colour" in d.page_source)
    assert "/about" in driver.current_url

    driver.find_element(By.LINK_TEXT, "Contact").click()
    WebDriverWait(driver, 10).until(lambda d: "Love to Hear From You" in d.page_source)
    assert "/contact" in driver.current_url


def test_05_customer_login_and_cart_flow(driver):
    """Verify login form authenticates seeded customer against backend API."""
    driver.get(f"{BASE_URL}/login")
    driver.find_element(By.NAME, "email").send_keys("amirlaiba546@gmail.com")
    driver.find_element(By.NAME, "password").send_keys("password123")
    driver.find_element(By.CSS_SELECTOR, "input[type='submit']").click()

    WebDriverWait(driver, 10).until(EC.url_contains("/products"))
    assert "Logged in successfully" in driver.page_source
    assert "My Orders" in driver.page_source