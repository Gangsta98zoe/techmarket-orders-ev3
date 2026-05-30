# IL3.1 — Identificación de Escenarios de Error o Contingencia

**Caso:** TechMarket Orders — Microservicio de procesamiento de pedidos

---

## 1. Introducción

Durante el despliegue del microservicio **Orders** de TechMarket se identificaron
escenarios de falla o contingencia asociados a cuatro estrategias de deployment.
A continuación se describe cada escenario, su mecanismo de manifestación y su
relación con la estrategia correspondiente.

---

## 2. Escenarios por Estrategia de Deployment

### 2.1 All-in-Once (Recreate)

| # | Escenario | Descripción | Mecanismo de Manifestación |
|---|-----------|-------------|---------------------------|
| 1 | Error en el build | El contenedor no compila por dependencias faltantes | Pipeline falla en etapa de build; health check retorna 502 |
| 2 | Variable de entorno incorrecta | `DATABASE_URL` apunta a entorno de staging en producción | El servicio arranca pero falla al conectar; logs muestran `Connection refused` |
| 3 | Downtime total durante el despliegue | Toda la capacidad se reemplaza simultáneamente | Los usuarios reciben HTTP 503 durante ventana de reemplazo |
| 4 | Regresión de funcionalidad | Nueva versión rompe endpoint `/orders` | Health check pasa (ruta `/health` OK) pero endpoint de negocio falla |

**Riesgo principal:** el impacto es total e inmediato; no hay versión paralela disponible.

---

### 2.2 Rolling Update

| # | Escenario | Descripción | Mecanismo de Manifestación |
|---|-----------|-------------|---------------------------|
| 1 | Actualización incompleta | La nueva versión reemplaza solo parte de los pods | Usuarios reciben respuestas inconsistentes (versión antigua y nueva en paralelo) |
| 2 | Falla progresiva de pods | Cada pod nuevo falla al iniciar por incompatibilidad de dependencias | El rolling update se detiene; parte del tráfico queda sin atender |
| 3 | Timeout en health check | El nuevo contenedor tarda más en iniciar de lo permitido | Kubernetes/ECS marca el pod como unhealthy y no continúa el rolling |
| 4 | Incompatibilidad de esquema de BD | La nueva versión espera una columna que aún no existe | Errores `500 Internal Server Error` intermitentes según qué pod atiende la solicitud |

**Riesgo principal:** degradación parcial y difícil de diagnosticar por la naturaleza gradual.

---

### 2.3 Canary

| # | Escenario | Descripción | Mecanismo de Manifestación |
|---|-----------|-------------|---------------------------|
| 1 | Falla de enrutamiento | El balanceador no distribuye el tráfico correctamente al canary | 100% del tráfico llega a la versión canary en lugar del porcentaje configurado |
| 2 | Degradación de rendimiento en canary | La nueva versión tiene mayor latencia bajo carga real | Las métricas del canary (P95 latency) superan el umbral; debe abortarse |
| 3 | Error en configuración de porcentaje | Se envía 50% al canary en lugar del 5% planificado | Mayor impacto que el esperado si el canary tiene defectos |
| 4 | Regresión detectada tardíamente | El error solo aparece con datos de producción específicos | Monitoreo detecta aumento de error rate en subset de usuarios |

**Riesgo principal:** si las métricas de observabilidad no están bien configuradas, la falla puede pasar desapercibida.

---

### 2.4 Blue-Green

| # | Escenario | Descripción | Mecanismo de Manifestación |
|---|-----------|-------------|---------------------------|
| 1 | Falla en el switch de tráfico | El cambio de DNS/Load Balancer no se completa | Usuarios siguen apuntando a la versión Blue (anterior) sin saber |
| 2 | Inconsistencia de sesiones | Los tokens de sesión del entorno Blue no son válidos en Green | Usuarios reciben errores de autenticación tras el switch |
| 3 | Costo elevado por doble infraestructura | Ambos entornos (Blue y Green) corren simultáneamente demasiado tiempo | Incremento inesperado en costos de EC2/ECS/RDS |
| 4 | Error de configuración en Green | El entorno Green no tiene las variables de producción correctas | Health check del entorno Green falla; switch no puede completarse |

**Riesgo principal:** requiere doble infraestructura y coordinación precisa del switch de tráfico.

---

## 3. Tabla Resumen

| Estrategia | Escenario más crítico | Detección temprana | Impacto en usuarios |
|------------|----------------------|--------------------|---------------------|
| All-in-Once | Downtime total durante despliegue | Difícil — falla total | 100% afectados |
| Rolling Update | Falla progresiva de pods | Medio — gradual | Parcial y variable |
| Canary | Falla de enrutamiento | Alto — si hay buen monitoreo | Mínimo (subset) |
| Blue-Green | Error en switch de tráfico | Alto — antes del switch | 0% si se valida Green primero |

---

*Documento elaborado para EV3 - AUY1104 - TechMarket Orders*
