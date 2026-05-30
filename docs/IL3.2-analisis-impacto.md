# IL3.2 — Análisis de Impacto de Estrategias de Remediación

**Caso:** TechMarket Orders — Comparación de mecanismos de remediación

---

## 1. Introducción

Se analizan cuatro mecanismos de remediación considerando tres factores críticos:
- **MTTR** (Mean Time To Recovery): tiempo desde la detección hasta la restauración del servicio.
- **Costo operativo**: recursos, horas de trabajo e infraestructura requeridos.
- **Disponibilidad**: nivel de servicio durante la remediación.

---

## 2. Análisis por Mecanismo

### 2.1 Rollback

**Descripción:** se revierte la versión del servicio a la última versión estable conocida.

| Factor | Análisis |
|--------|----------|
| **MTTR** | Bajo a medio (5–15 min con automatización). Requiere identificar la versión estable previa. |
| **Costo operativo** | Bajo si está automatizado. Medio si requiere intervención manual. No requiere infraestructura extra. |
| **Disponibilidad** | Interrupción breve durante el reemplazo. Con blue-green previo puede ser cero downtime. |

**Limitaciones técnicas:**
- Riesgo alto si la BD fue migrada: el rollback del código puede ser incompatible con el esquema nuevo.
- Requiere que exista una versión anterior funcional disponible (tag, imagen Docker).
- En rolling update, el rollback es gradual y puede demorar.

**Aplicabilidad ágil:** ideal en iteraciones cortas donde cada sprint produce una versión etiquetada y testeada.

---

### 2.2 Re-despliegue (Redeploy)

**Descripción:** se vuelve a desplegar la misma versión actual, resolviendo problemas transitorios.

| Factor | Análisis |
|--------|----------|
| **MTTR** | Medio (10–20 min). Útil para fallas de infraestructura, no de código. |
| **Costo operativo** | Similar al despliegue normal. Sin costo adicional de infraestructura. |
| **Disponibilidad** | Igual que un despliegue normal; puede haber downtime breve o no según la estrategia. |

**Limitaciones técnicas:**
- No resuelve bugs en el código.
- Si la falla es determinista (bug reproducible), el re-despliegue no ayuda.

**Aplicabilidad ágil:** útil en pipelines de CI/CD donde el re-trigger es automático y rápido.

---

### 2.3 Hotfix

**Descripción:** se crea una rama de corrección urgente, se prueba mínimamente y se despliega directo a producción.

| Factor | Análisis |
|--------|----------|
| **MTTR** | Variable (30 min a varias horas según complejidad). Depende de la rapidez del desarrollador. |
| **Costo operativo** | Alto: requiere horas de trabajo de desarrolladores y QA bajo presión. |
| **Disponibilidad** | El servicio puede permanecer en modo degradado (con feature toggle) mientras se prepara el hotfix. |

**Limitaciones técnicas:**
- Riesgo de introducir nuevos bugs al codificar bajo presión.
- Requiere un proceso de revisión mínima (PR, CI rápido) para evitar regresiones.
- Deuda técnica: el hotfix debe luego mergearse a la rama principal y revertirse cuando se soluciona correctamente.

**Aplicabilidad ágil:** compatible con prácticas ágiles si existe un procedimiento claro de hotfix documentado en el Definition of Done del equipo.

---

### 2.4 Feature Toggle (Feature Flag)

**Descripción:** se desactiva la funcionalidad problemática sin redesplegar el código, modificando una variable de configuración.

| Factor | Análisis |
|--------|----------|
| **MTTR** | Muy bajo (1–5 min). Es la acción correctiva más rápida disponible. |
| **Costo operativo** | Muy bajo si ya existe la infraestructura de feature flags. Alto si debe implementarse desde cero. |
| **Disponibilidad** | Sin downtime. El servicio continúa activo con la funcionalidad deshabilitada. |

**Limitaciones técnicas:**
- Requiere que el código esté preparado con feature flags desde el desarrollo.
- No es una solución permanente: solo mitiga el impacto mientras se resuelve la causa raíz.
- La gestión de flags en múltiples servicios puede complejizarse (flag debt).

**Aplicabilidad ágil:** altamente recomendado en entornos ágiles. Permite desplegar código incompleto con la funcionalidad apagada, alineándose con prácticas de trunk-based development.

---

## 3. Tabla Comparativa

| Mecanismo | MTTR | Costo Operativo | Disponibilidad | Limitación Principal | Situación Recomendada |
|-----------|------|-----------------|----------------|----------------------|-----------------------|
| **Rollback** | Bajo (5–15 min) | Bajo | Downtime breve | Incompatibilidad con migraciones de BD | Bug crítico con versión estable previa disponible |
| **Re-despliegue** | Medio (10–20 min) | Bajo | Similar al despliegue | No resuelve bugs de código | Fallas transitorias de infraestructura |
| **Hotfix** | Variable (30 min+) | Alto (trabajo humano) | Degradado mientras dure | Riesgo de nuevos bugs bajo presión | Bug específico sin versión estable que revertir |
| **Feature Toggle** | Muy bajo (1–5 min) | Muy bajo | Sin downtime | Requiere implementación previa | Funcionalidad nueva que falla; control de riesgo en despliegue gradual |

---

## 4. Conclusión

Para el microservicio **TechMarket Orders**, la estrategia óptima combina:
1. **Feature toggles** como primera línea de respuesta (activación inmediata).
2. **Rollback automatizado** como segunda acción si el toggle no es suficiente.
3. **Hotfix** solo cuando no hay versión estable disponible y el bug es específico.

Esta combinación minimiza el MTTR y maximiza la disponibilidad, alineándose con los principios DevOps de reducción del tiempo de recuperación y automatización de respuestas.

---

*Documento elaborado para EV3 - AUY1104 - TechMarket Orders*
