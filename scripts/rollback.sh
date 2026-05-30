#!/usr/bin/env bash
# rollback.sh
# Ejecuta el rollback a la versión anterior del microservicio Orders.
# Cumple: ejecución de acción correctiva - rollback (IL3.3 / IL3.4)
#
# En un entorno AWS real se usaría:
#   aws ecs update-service --cluster techmarket --service orders --task-definition orders:PREV_REVISION
# Aquí se simula con variables de entorno y git tags.

CURRENT_VERSION="${CURRENT_VERSION:-v1.1.0}"
PREVIOUS_VERSION="${PREVIOUS_VERSION:-v1.0.0}"

echo "==> Iniciando ROLLBACK del microservicio Orders"
echo "    Versión actual  : $CURRENT_VERSION"
echo "    Rollback a      : $PREVIOUS_VERSION"

# --- Simulación AWS ECS rollback ---
echo ""
echo "[AWS ECS - simulado]"
echo "aws ecs update-service \\"
echo "  --cluster techmarket-cluster \\"
echo "  --service orders-service \\"
echo "  --task-definition orders-task:PREVIOUS \\"
echo "  --force-new-deployment"

# --- En un repo real se haría git checkout al tag anterior ---
# git checkout $PREVIOUS_VERSION -- app/

echo ""
echo "✔ Rollback ejecutado correctamente a $PREVIOUS_VERSION"
echo "   Siguiente paso: validar health check del servicio restaurado."
