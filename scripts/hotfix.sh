#!/usr/bin/env bash
# hotfix.sh
# Aplica un hotfix al microservicio sin rollback completo.
# Cumple: mecanismo hotfix como alternativa al rollback (IL3.3)

HOTFIX_DESCRIPTION="${1:-Fix: corrección de variable de entorno incorrecta}"

echo "==> Aplicando HOTFIX al microservicio Orders"
echo "    Descripción: $HOTFIX_DESCRIPTION"

# Crear rama de hotfix
git checkout -b "hotfix/$(date +%Y%m%d-%H%M%S)" 2>/dev/null || true

# Ejemplo: corregir variable de entorno errónea (simulado)
echo "FEATURE_ORDERS_ENABLED=true" >> app/.env.hotfix

echo "✔ Hotfix preparado. Aplicar y redesplegar con:"
echo "   git add . && git commit -m 'hotfix: $HOTFIX_DESCRIPTION'"
echo "   git push origin HEAD"
