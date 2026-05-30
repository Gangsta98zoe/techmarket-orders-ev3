#!/usr/bin/env bash
# health-check.sh
# Verifica si el endpoint /health del servicio Orders responde correctamente.
# Cumple: detección automática de fallo y validación post-remediación (IL3.4)

SERVICE_URL="${SERVICE_URL:-http://localhost:5000}"
MAX_RETRIES=5
RETRY_DELAY=5

echo "==> Ejecutando health check contra: $SERVICE_URL/health"

for i in $(seq 1 $MAX_RETRIES); do
    HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "$SERVICE_URL/health" 2>/dev/null || echo "000")
    if [ "$HTTP_CODE" == "200" ]; then
        echo "✔ Health check OK (intento $i/$MAX_RETRIES) - HTTP $HTTP_CODE"
        exit 0
    fi
    echo "✗ Health check FALLIDO (intento $i/$MAX_RETRIES) - HTTP $HTTP_CODE"
    sleep $RETRY_DELAY
done

echo "ERROR: Servicio no disponible tras $MAX_RETRIES intentos."
exit 1
