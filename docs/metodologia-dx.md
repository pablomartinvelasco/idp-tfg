# Evaluación de Developer Experience (DX)

**Estado**. Protocolo definido. Pendientes el piloto y las mediciones. Trazabilidad: O5, O6, O8; RF-02, RF-05, RF-06. PA-14 valida la guía breve mediante una ejecución propia.

## Diseño

El mismo evaluador completa cinco pares por escenario, uno por modalidad en cada par. Antes hace un calentamiento por modalidad y escenario con tareas equivalentes que quedan fuera del registro. El orden dentro de los pares alterna manual–IDP e IDP–manual. Alta y métricas empiezan por manual, y diagnóstico por IDP. Se fija la asignación antes de medir. En ambos recorridos se permiten las respectivas guías y recursos de referencia, preparados y revisados durante el calentamiento.

Se mantienen equipo, revisión de plataforma, red, versiones, rama destino, permisos equivalentes, herramientas abiertas y sesiones iniciadas. Las operaciones que requieran aprobación se completan con el mismo procedimiento y responsable en ambos recorridos. Se asigna un identificador distinto a cada alta para evitar colisiones. Entre ejecuciones se restablece el escenario y se comprueba que el resultado anterior queda fuera de las herramientas visibles. Se anotan la revisión, versión de imagen, equipo y cualquier desviación de protocolo.

## Recorridos y criterios

| Escenario | Baseline manual | IDP | Evidencia para cerrar el cronómetro |
|---|---|---|---|
| Alta | Partir del mismo esqueleto versionado, crear repo en GitHub con sus archivos, ejecutar CI, preparar los manifiestos dev/staging y abrir el PR conforme a la guía manual. Completar la aprobación y el registro en el catálogo. | Ejecutar la plantilla del portal con parámetros equivalentes, seguir el enlace al PR y completar la misma aprobación. | Repo con CI verde y SHA desplegada, entidad disponible en el catálogo, dos Applications Synced/Healthy y URL con respuesta correcta en ambos entornos. |
| Diagnóstico | Usar Argo CD y kubectl con acceso de lectura para localizar el entorno afectado y confirmar estado y causa. | Usar la ficha y su pestaña Kubernetes. Se pueden seguir sus enlaces operativos. | Entorno, réplicas listas/deseadas y causa observada coinciden con la preparación. El operador registra el fallo antes de entregar la tarea y comprueba su retirada al acabar. |
| Métricas | Abrir Grafana y localizar el mismo dashboard con los mismos permisos, seleccionar servicio y entorno. | Abrir el enlace de métricas de la ficha. | Registrar las cuatro señales de PA-09 para el objetivo indicado, con el rango temporal y unidades predefinidos. Usar la misma carga y ventana de consulta en el par. |

En diagnóstico se alternan variantes equivalentes de servicio o entorno sin revelar la respuesta al evaluador. Para métricas se fija la ventana de tráfico previamente y se conserva la consulta resultante. En alta no se prepara de antemano ningún artefacto específico del servicio en ninguna modalidad. Las comprobaciones finales emplean las mismas fuentes y lista de criterios en ambos recorridos. Esa verificación común no se suma al conteo de acciones del evaluador.

## Registro y análisis

- **Tiempo total**. Iniciar justo antes de la primera acción. Parar cuando se presenta el resultado completo o se llega al límite de tiempo (15 minutos en alta, 5 en diagnóstico y métricas). Registrar si el resultado cumple todos los criterios con la lista de verificación.
- **Tiempo activo**. Restar del total los intervalos en que el evaluador solo espera al sistema y no puede avanzar. Registrar los segundos de espera de CI, reconciliación u otras dependencias a partir de la grabación. Si varias esperas se solapan, contar el intervalo una sola vez. La consulta de la guía y las comprobaciones del evaluador son tiempo activo.
- **Acciones**. Contar una por clic que ejecuta una acción, comando enviado, guardado de archivo o envío de formulario. La escritura previa se cuenta con su envío. Registrar un cambio de herramienta al pasar entre portal, GitHub, Argo CD, Grafana y terminal, aunque compartan navegador. Un reintento cuenta cuando se repite o deshace una acción por un error. La revisión de la grabación resuelve dudas de conteo.
- **Fallos**. Registrar todos los intentos y la causa en las notas, incluso si se agotó el tiempo. Publicar las tasas de éxito. Para comparar tiempos y acciones, incluir solo pares con éxito en ambas modalidades e informar cuántos quedaron fuera. Reservar la repetición de un par para interrupciones ajenas a la tarea que invaliden el ensayo y documentar el motivo.

Ejecutar `scripts/dx-medir.sh <alta|estado|metricas> <manual|idp> <par>`. El script mide el tiempo total y añade los conteos manuales y el tiempo de espera al registro CSV. Para registrar una repetición invalidada y sustituirla sin borrar datos, guardar las filas invalidadas en un registro de incidencias y usar un identificador nuevo para el par sustituto. Conservar ambos registros junto con las versiones y el índice de evidencias, sin credenciales ni datos personales.

`scripts/dx-analisis.sh [registro.csv]` informa los éxitos por modalidad, los pares comparables, la mediana y el rango del tiempo total y activo, las medianas de acciones, cambios de herramienta y errores, y la diferencia porcentual de las medianas de tiempo cuando el valor manual es mayor que cero. Con cinco pares y un solo evaluador que conoce el sistema, el análisis es descriptivo y se limita a este laboratorio. Ejecutar el piloto cuando estén operativos Scaffolder, la vista Kubernetes y el dashboard enlazado desde Backstage.
