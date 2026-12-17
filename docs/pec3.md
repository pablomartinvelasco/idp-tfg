# PEC3 · Diseño e implementación de una Internal Developer Platform

Pablo Martín Velasco · Grado en Ingeniería Informática · UOC

## Alcance e hitos

La PEC1 fijó como hito de S12 la integración del autoservicio, la observabilidad y los permisos dentro del prototipo. S13 quedó reservado para la reconstrucción en limpio y la recogida de resultados. La PEC2 aportó la infraestructura como código, la reconciliación GitOps, el portal con el catálogo y su vista de Kubernetes. La matriz conserva las nueve pruebas de aceptación superadas entonces, siete de ellas críticas. Esa cobertura mide las pruebas ejecutadas y se registra de forma independiente del avance de la planificación.

## Implementación

**Alta por autoservicio.** Scaffolder prepara un servicio Go con CI, imagen distroless, ficha y documentación. La tarea crea el repositorio de servicio en GitHub con la identidad delegada del usuario y propone un PR con la base y los overlays de dev y staging. La referencia de imagen queda fijada al SHA del código publicado. GitHub Actions construye la imagen después de las pruebas. Antes de fusionar el PR, la revisión de plataforma verifica que el paquete está disponible en GHCR. Si la primera publicación dejó el paquete privado, el propietario cambia su visibilidad para permitir la descarga desde el laboratorio.

Cada PR introduce un directorio de servicio en GitOps. Al fusionarlo, el ApplicationSet descubre los overlays y Backstage lee el descriptor del mismo directorio. Este diseño evita que altas simultáneas de servicios distintos editen un índice común y permite rastrear el código, el catálogo y los manifiestos hasta el PR. Si la tarea se interrumpe tras crear el repositorio, se puede retomar la propuesta con el SHA inicial. [ADR-0010](adr/0010-alta-y-permisos-del-catalogo.md).

**Observabilidad.** Argo CD gestiona Prometheus y Grafana como componentes de plataforma. Terraform mantiene el bootstrap y declara el origen del chart en el AppProject. El ServiceMonitor selecciona servicios identificados en los namespaces de dev y staging. Grafana presenta pods listos, consumo de CPU y memoria, y tasa de peticiones HTTP. La ficha de Backstage añade enlaces al dashboard con el servicio y el entorno preseleccionados. Grafana ofrece acceso de lectura desde el Ingress local. [Guía de instalación y uso](instalacion.md).

**Autorización.** Backstage obtiene el perfil a partir de los grupos de rol del catálogo y aplica la decisión en su API. Los administradores pueden gestionar ubicaciones y entidades. El desarrollador consulta el catálogo y solicita altas con la plantilla. El PR sigue siendo el control de aprobación del despliegue. En Argo CD, la cuenta local de desarrollador puede leer las Applications del proyecto services. La prueba PA-11 compara una operación administrativa autorizada con la misma operación solicitada por un desarrollador. [Procedimiento PA-11](pruebas.md#procedimiento-de-pec3-para-pa-11).

## Evidencias y validación pendiente

| Comprobación | Resultado en esta revisión de trabajo |
|---|---|
| Regresión de la plataforma PEC2 | make verify completado en el laboratorio existente antes de incorporar las funciones de PEC3. |
| Manifiestos, Terraform y scripts | make check completado. Kustomize renderiza los dos overlays generados con una SHA de prueba, el host y los selectores esperados. |
| Esqueleto Go | go vet y go test superados en el contenedor fijado para el esqueleto. Las expresiones de alta y recuperación de Scaffolder se evaluaron localmente. |
| RBAC de Argo CD | El evaluador de Argo CD permite leer Applications de services y deniega sincronizar, crear y leer Applications de plataforma. |
| Backstage | Instalación de dependencias con lockfile inmutable y verificación TypeScript superadas. |
| S9 · PA-08 | Pendiente validar un alta completa con cuentas reales de GitHub, CI de servicio, PR fusionado, descubrimiento y HTTP en ambos entornos. |
| S10 · PA-09 | Helm ha renderizado de forma determinista el ServiceMonitor, dashboard e Ingress. En kind arrancaron el operador y kube-state-metrics. Grafana y Prometheus seguían iniciándose cuando se agotó la espera del ensayo. La prueba desde la ficha con las cuatro series reales queda pendiente. |
| S11 · PA-11 | Política implementada. Pendiente conservar las respuestas de las dos cuentas sobre la imagen del portal que incluya el cambio. |
| S13 · PA-12 y PA-14 | Pendientes la reconstrucción completa desde un clon nuevo y la prueba de uso de la guía. |

## Evaluación de experiencia de desarrollo

El experimento compara alta, diagnóstico y consulta de métricas mediante herramientas directas y mediante la IDP. Cada par mantiene la tarea, los permisos y el resultado final. El protocolo separa tiempo activo de esperas de CI o reconciliación, cuenta acciones y cambios de herramienta y conserva los fallos en el registro. Las diferencias de medianas se calculan sobre pares exitosos en ambos recorridos y se informa también la tasa de éxito. Los scripts se han comprobado con datos sintéticos. Las mediciones reales siguen pendientes. [Protocolo DX](metodologia-dx.md).

El marco de evaluación se apoya en la literatura sobre plataformas internas, SPACE y Developer Experience, y sitúa los mecanismos de reconciliación y deriva en la literatura de GitOps. [Estado del arte](estado-del-arte.md).
