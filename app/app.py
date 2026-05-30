"""
TechMarket Orders - Microservicio simulado
Expone endpoints básicos para simular el servicio de pedidos.
"""
from flask import Flask, jsonify
import os

app = Flask(__name__)

# Feature flag: permite desactivar el endpoint de pedidos sin redespliegue
ORDERS_ENABLED = os.environ.get("FEATURE_ORDERS_ENABLED", "true").lower() == "true"

@app.route("/health")
def health():
    return jsonify({"status": "ok", "service": "orders"}), 200

@app.route("/orders", methods=["GET"])
def get_orders():
    if not ORDERS_ENABLED:
        return jsonify({"error": "Servicio temporalmente deshabilitado (feature toggle activo)"}), 503
    return jsonify({"orders": [{"id": 1, "item": "Laptop", "status": "processing"}]}), 200

@app.route("/orders/fail", methods=["GET"])
def simulate_failure():
    """Endpoint para simular falla — usado en pruebas de detección automática."""
    raise RuntimeError("Falla simulada en el microservicio Orders")

@app.errorhandler(500)
def internal_error(e):
    return jsonify({"error": str(e)}), 500

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)


# v1.1.0 - Nueva funcionalidad (simulada) que podría causar problemas
@app.route("/orders/priority", methods=["GET"])
def priority_orders():
    """Endpoint nuevo - podría tener bugs que requieran rollback."""
    return jsonify({"priority_orders": [], "version": "1.1.0"}), 200
