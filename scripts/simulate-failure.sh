#!/usr/bin/env bash
# simulate-failure.sh
# Simula una falla en el microservicio Orders para disparar el pipeline de remediación.
# Cumple: detección automática de fallo simulado (IL3.4)

echo "==> Simulando falla en el microservicio Orders..."

# Escribir indicador de falla que el pipeline de CI/CD detectará
echo "FAILURE_DETECTED=true" > /tmp/failure-status.env
echo "FAILURE_TYPE=health_check_fail"  >> /tmp/failure-status.env
echo "FAILURE_TIMESTAMP=$(date -u +%Y-%m-%dT%H:%M:%SZ)" >> /tmp/failure-status.env

# En un entorno real esto sería una llamada a CloudWatch Alarms o similar
echo "⚠ ALERTA: El servicio Orders ha fallado el health check."
echo "   Tipo de falla: health_check_fail"
echo "   Timestamp: $(date -u)"
echo "   Acción requerida: ROLLBACK automático"

cat /tmp/failure-status.env
exit 1   # exit 1 dispara la siguiente etapa del pipeline (remediación)
