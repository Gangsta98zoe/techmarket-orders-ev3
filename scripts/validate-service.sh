#!/usr/bin/env bash
# validate-service.sh
# Valida el estado del servicio después de ejecutar la remediación.
# Cumple: etapa de validación post-remediación (IL3.4)

SERVICE_URL="${SERVICE_URL:-http://localhost:5000}"

echo "==> Validando estado del servicio post-remediación..."
echo ""

# 1. Health check
HTTP_HEALTH=$(curl -s -o /dev/null -w "%{http_code}" "$SERVICE_URL/health" 2>/dev/null || echo "000")
echo "   [1] Health check /health    → HTTP $HTTP_HEALTH"

# 2. Endpoint de pedidos
HTTP_ORDERS=$(curl -s -o /dev/null -w "%{http_code}" "$SERVICE_URL/orders" 2>/dev/null || echo "000")
echo "   [2] Endpoint  /orders       → HTTP $HTTP_ORDERS"

# Resultado final
if [ "$HTTP_HEALTH" == "200" ] && [ "$HTTP_ORDERS" == "200" ]; then
    echo ""
    echo "✔ VALIDACIÓN EXITOSA: el servicio Orders opera correctamente."
    exit 0
else
    echo ""
    echo "✗ VALIDACIÓN FALLIDA: el servicio no responde como se espera."
    echo "  Revisar logs y considerar escalación."
    exit 1
fi
