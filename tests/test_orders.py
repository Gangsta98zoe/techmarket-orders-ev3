"""
Tests unitarios para el microservicio Orders.
Cumple IL3.4: pruebas automatizadas como parte de la validación.
"""
import sys
import os
import pytest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', 'app'))

from app import app

@pytest.fixture
def client():
    app.config["TESTING"] = True
    with app.test_client() as c:
        yield c

def test_health_check_returns_200(client):
    """El endpoint /health debe responder HTTP 200."""
    response = client.get("/health")
    assert response.status_code == 200
    data = response.get_json()
    assert data["status"] == "ok"

def test_orders_endpoint_returns_200(client):
    """El endpoint /orders debe responder HTTP 200 cuando el feature toggle está activo."""
    os.environ["FEATURE_ORDERS_ENABLED"] = "true"
    response = client.get("/orders")
    assert response.status_code == 200

def test_orders_disabled_by_feature_toggle(client):
    """Con feature toggle desactivado, /orders debe retornar 503."""
    os.environ["FEATURE_ORDERS_ENABLED"] = "false"
    # Reimportar para que tome el nuevo valor
    import importlib
    import app as app_module
    importlib.reload(app_module)
    with app_module.app.test_client() as c:
        response = c.get("/orders")
        assert response.status_code == 503
    os.environ["FEATURE_ORDERS_ENABLED"] = "true"
