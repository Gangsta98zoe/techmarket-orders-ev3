# IL3.3 — Diseño de Estrategia de Remediación Temprana

**Caso:** TechMarket Orders — Diseño del mecanismo de remediación

---

## 1. Herramientas y Servicios

| Herramienta | Rol en la estrategia |
|-------------|---------------------|
| **GitHub Actions** | Orquestador del pipeline de CI/CD y remediación |
| **AWS CloudWatch** | Monitoreo de métricas, health checks y alarmas |
| **AWS SNS** | Notificaciones automáticas al equipo ante fallas |
| **AWS ECS / CodeDeploy** | Despliegue y rollback del contenedor Orders |
| **AWS Lambda** | Función de validación post-remediación |
| **AWS Route 53** | Gestión de DNS para estrategia blue-green |
| **Feature Flags (flags.json)** | Control de activación/desactivación de funcionalidades |
| **Docker** | Contenedorización del microservicio Orders |
| **Git Tags** | Versionamiento para identificar versión a la que hacer rollback |

---

## 2. Flujo de Corrección

```
DETECCIÓN
    │
    ▼
CloudWatch detecta error rate > 5% o health check falla
    │
    ▼
NOTIFICACIÓN
    │
    ├─► SNS → Email/Slack al equipo de operaciones
    └─► GitHub Actions se dispara (webhook o alarma)
    │
    ▼
ACCIÓN (en paralelo según severidad)
    │
    ├─► Si feature toggle disponible → desactivar feature (MTTR: 1-5 min)
    ├─► Si falla de infraestructura → re-despliegue automático
    └─► Si bug crítico → rollback automático a versión anterior
    │
    ▼
VERIFICACIÓN
    │
    ├─► Health check automatizado (/health endpoint)
    ├─► Pruebas de smoke test (endpoints críticos)
    └─► Confirmación de métricas en CloudWatch
    │
    ▼
RESOLUCIÓN (si la remediación fue exitosa)
    └─► Notificación de resolución al equipo
    └─► Post-mortem programado
```

---

## 3. Mecanismos de Control

### 3.1 Versionamiento para Rollback
- Cada despliegue genera un **git tag** semántico (`v1.0.0`, `v1.1.0`).
- Las imágenes Docker se etiquetan con el SHA del commit: `orders:abc1234`.
- CodeDeploy mantiene historial de las últimas 5 revisiones.

### 3.2 Alertas Automáticas
- **CloudWatch Alarm**: `ErrorRate > 5% en los últimos 5 minutos` → dispara SNS.
- **Health check en ECS**: cada 30 segundos; 3 fallos consecutivos = servicio unhealthy.
- **GitHub Actions**: fallo en el job `build-and-test` dispara el job `remediate`.

### 3.3 Feature Toggles
- Archivo `feature-flags/flags.json` controlado en el repositorio.
- Variable de entorno `FEATURE_ORDERS_ENABLED` leída en tiempo de ejecución.
- Cambio de flag no requiere redespliegue; solo reinicio del contenedor o recarga de config.

### 3.4 Health Checks
- Endpoint `/health` devuelve `{"status": "ok"}` con HTTP 200.
- Script `scripts/health-check.sh` ejecuta hasta 5 reintentos con delay de 3 segundos.
- Post-remediación: script `scripts/validate-service.sh` verifica tanto `/health` como `/orders`.

---

## 4. Alineación con Principios DevOps y Agilidad

| Principio | Cómo se implementa |
|-----------|-------------------|
| **Automatización** | Pipeline de GitHub Actions ejecuta detección, remediación y validación sin intervención manual |
| **Reducción del MTTR** | Feature toggles permiten respuesta en menos de 5 minutos; rollback automatizado en menos de 15 |
| **Ciclos cortos de corrección** | Ramas de hotfix despliegan directamente a producción con CI mínimo |
| **Mejora continua** | Post-mortem tras cada incidente; métricas de MTTR visibles en dashboard |
| **Fail fast** | Los health checks fallan rápido y bloquean el despliegue antes de afectar producción |
| **Infrastructure as Code** | Todos los workflows y scripts están versionados en el repositorio |

---

## 5. Diagrama del Pipeline de Remediación

```
[Push a main]
      │
      ▼
┌─────────────────┐
│  build-and-test  │ ──── falla? ──► [detect-failure]
└─────────────────┘                        │
      │ éxito                              ▼
      ▼                           ┌────────────────┐
[deploy a ECS]                    │   remediate     │ (rollback)
      │                           └────────────────┘
      ▼                                    │
[validate]  ◄───────────────────────────────┘
      │
      ▼
 ¿OK? ──► Notificación de resolución
  │
  └─► No OK ──► Escalación manual + post-mortem
```

---

*Documento elaborado para EV3 - AUY1104 - TechMarket Orders*
