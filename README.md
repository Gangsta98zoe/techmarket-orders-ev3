# TechMarket Orders — Estrategia de Remediación

**Evaluación Parcial N°3 | AUY1104 - Ciclo de Vida del Software II**

---

## Descripción

Este repositorio implementa la estrategia de remediación integral para el
microservicio **TechMarket Orders**, que procesa pedidos de clientes en línea.

Se implementan mecanismos automatizados de detección de fallas, rollback,
hotfix y feature toggles, integrados mediante pipelines de GitHub Actions.

---

## Estructura del Repositorio

```
techmarket-orders-ev3/
├── README.md                          # Este archivo
├── docs/
│   ├── IL3.1-escenarios-error.md     # Identificación de escenarios de error
│   ├── IL3.2-analisis-impacto.md     # Análisis de impacto de estrategias
│   └── IL3.3-estrategia-remediacion.md # Diseño de la estrategia
├── app/
│   ├── app.py                         # Microservicio Flask (simulado)
│   ├── requirements.txt
│   └── Dockerfile
├── scripts/
│   ├── health-check.sh               # Verificación de salud del servicio
│   ├── simulate-failure.sh           # Simulación de falla para pruebas
│   ├── rollback.sh                   # Script de rollback
│   ├── hotfix.sh                     # Script de hotfix
│   └── validate-service.sh           # Validación post-remediación
├── feature-flags/
│   └── flags.json                    # Control de feature toggles
├── tests/
│   └── test_orders.py                # Pruebas unitarias automatizadas
└── .github/workflows/
    ├── ci-cd.yml                     # Pipeline principal (IL3.4)
    ├── rollback.yml                  # Rollback manual (IL3.4)
    └── hotfix.yml                    # Pipeline de hotfix (IL3.4)
```

---

## Pipelines de GitHub Actions

| Pipeline | Trigger | Propósito |
|----------|---------|-----------|
| `ci-cd.yml` | Push a `main` | Build, detección, remediación y validación automática |
| `rollback.yml` | Manual (workflow_dispatch) | Rollback a versión específica |
| `hotfix.yml` | Push a `hotfix/**` | Aplicación y validación de hotfix |

---

## Flujo de Remediación

```
Detección → Notificación → Acción → Verificación
```

1. **Detección**: CloudWatch Alarms / health check del pipeline
2. **Notificación**: AWS SNS → equipo de operaciones
3. **Acción**: rollback automático, feature toggle o hotfix
4. **Verificación**: health check + smoke tests + métricas

---

## Documentación por Indicador de Logro

- **IL3.1**: [`docs/IL3.1-escenarios-error.md`](docs/IL3.1-escenarios-error.md)
- **IL3.2**: [`docs/IL3.2-analisis-impacto.md`](docs/IL3.2-analisis-impacto.md)
- **IL3.3**: [`docs/IL3.3-estrategia-remediacion.md`](docs/IL3.3-estrategia-remediacion.md)
- **IL3.4**: Pipelines en [`.github/workflows/`](.github/workflows/)

---

## Cómo ejecutar localmente

```bash
# Instalar dependencias
pip install -r app/requirements.txt

# Levantar el microservicio
python app/app.py

# En otra terminal: ejecutar health check
bash scripts/health-check.sh

# Ejecutar pruebas
pytest tests/ -v
```

---

## Referencias (APA)

Forsgren, N., Humble, J., & Kim, G. (2018). *Accelerate: The Science of Lean
Software and DevOps*. IT Revolution Press.

Amazon Web Services. (2024). *AWS CodeDeploy User Guide*.
https://docs.aws.amazon.com/codedeploy/latest/userguide/

GitHub. (2024). *GitHub Actions Documentation*.
https://docs.github.com/en/actions

---

## Declaración de uso de IA

Para la elaboración de este trabajo se utilizó inteligencia artificial
(herramienta de asistencia) como apoyo en la estructuración de documentos
y revisión de sintaxis de los archivos YAML y scripts de Bash.
La lógica de la estrategia de remediación, el análisis de impacto y las
decisiones de diseño fueron desarrolladas por el equipo de estudiantes.
