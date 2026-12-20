# PEC3 · Diseño e implementación de una Internal Developer Platform

Pablo Martín Velasco · Grado en Ingeniería Informática · UOC

## Alcance e hitos

La PEC1 fijó como hito de S12 la integración del autoservicio, la observabilidad y los permisos dentro del prototipo. S13 quedó reservado para la reconstrucción en limpio y la recogida de resultados. La PEC2 aportó la infraestructura como código, la reconciliación GitOps, el portal con el catálogo y su vista de Kubernetes. La matriz conserva las nueve pruebas de aceptación superadas entonces, siete de ellas críticas. Esa cobertura mide las pruebas ejecutadas y se registra de forma independiente del avance de la planificación.

## Implementación

**Alta por autoservicio.** Scaffolder prepara un servicio Go con CI, imagen distroless, ficha y documentación. La tarea crea el repositorio de servicio en GitHub con la identidad delegada del usuario y propone un PR con la base y los overlays de dev y staging. La referencia de imagen queda fijada al SHA del código publicado. GitHub Actions construye la imagen después de las pruebas. Antes de fusionar el PR, la revisión de plataforma verifica que el paquete está disponible en GHCR. Si la primera publicación dejó el paquete privado, el propietario cambia su visibilidad para permitir la descarga desde el laboratorio.

Cada PR introduce un directorio de servicio en GitOps. Al fusionarlo, el ApplicationSet descubre los overlays y Backstage lee el descriptor del mismo directorio. Este diseño evita que altas simultáneas de servicios distintos editen un índice común y permite rastrear el código, el catálogo y los manifiestos hasta el PR. Si la tarea se interrumpe tras crear el repositorio, se puede retomar la propuesta con el SHA inicial. [ADR-0010](adr/0010-alta-y-permisos-del-catalogo.md).

**Observabilidad.** Argo CD gestiona Prometheus y Grafana como componentes de plataforma. Terraform mantiene el bootstrap y declara el origen del chart en el AppProject. El ServiceMonitor selecciona servicios identificados en los namespaces de dev y staging. Grafana presenta pods listos, consumo de CPU y memoria, y tasa de peticiones HTTP. La ficha de Backstage añade enlaces al dashboard con el servicio y el entorno preseleccionados. Grafana ofrece acceso de lectura desde el Ingress local. [Guía de instalación y uso](instalacion.md).

**Autorización.** Backstage obtiene el perfil a partir de los grupos de rol del catálogo y aplica la decisión en su API. Los administradores pueden gestionar ubicaciones y entidades. El desarrollador consulta el catálogo y solicita altas con la plantilla. El PR sigue siendo el control de aprobación del despliegue. En Argo CD, la cuenta local de desarrollador puede leer las Applications del proyecto services. La prueba PA-11 compara una operación administrativa autorizada con la misma operación solicitada por un desarrollador. [Procedimiento PA-11](pruebas.md#procedimiento-de-pec3-para-pa-11).

## Evidencias y validación

| Comprobación | Resultado a 20/12/2026 |
|---|---|
| Regresión de la plataforma PEC2 | `make verify` completado en el laboratorio existente antes de incorporar PEC3. |
| Manifiestos, Terraform y scripts | `make check` correcto. |
| S9 · PA-08 | **Superada con salvedad.** Alta real de `svc-demo`: repositorio, CI, PR #10 (solo `gitops/apps/svc-demo/**`), Applications `Synced`/`Healthy` y ficha. La ficha exigió actualizar el SHA fijo del catálogo. |
| S10 · PA-09 | **Superada.** Dashboard con los cuatro indicadores y datos reales desde la ficha. Defecto de provisioning de Grafana corregido. |
| S11 · PA-11 | **Parcial.** Argo CD (200/403) y administrador del portal (200/201) verificados; falta la sesión de `pablomv-uoc`. |
| S13 · PA-12 | **Superada con salvedades.** Segunda ejecución desde clon limpio correcta tras corregir una carrera Backstage/PostgreSQL. |
| S13 · PA-14 | Pendiente: una persona debe seguir [la guía de uso](guia-uso.md). |

Cobertura: 12 de 14 pruebas (85,7 %), 10 de 11 críticas.

## Evaluación de experiencia de desarrollo

El experimento compara alta, diagnóstico y consulta de métricas mediante herramientas directas y mediante la IDP. Cada par mantiene la tarea, los permisos y el resultado final. El protocolo separa tiempo activo de esperas de CI o reconciliación, cuenta acciones y cambios de herramienta y conserva los fallos en el registro. Las diferencias de medianas se calculan sobre pares exitosos en ambos recorridos y se informa también la tasa de éxito. Los scripts se han comprobado con datos sintéticos. Las mediciones reales siguen pendientes. [Protocolo DX](metodologia-dx.md), [plan de ejecución](dx/plan-ejecucion.md) y [guía manual](guia-manual.md).

El marco de evaluación se apoya en la literatura sobre plataformas internas, SPACE y Developer Experience, y sitúa los mecanismos de reconciliación y deriva en la literatura de GitOps. [Estado del arte](estado-del-arte.md).
