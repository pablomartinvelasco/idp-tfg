# ADR-0010 — Alta por PR y autorización del catálogo

**Estado**: Aceptado · **Fecha**: 17/12/2026 · **Objetivos**: O5, O7 · **Pruebas**: PA-08, PA-11

## Contexto

El ADR-0007 propone que el desarrollador pueda ejecutar plantillas y que la gestión del catálogo quede reservada a administradores. El alta necesita crear un repositorio, entregar los manifiestos a GitOps y exponer la entidad en el portal. El código vive en repositorios independientes y el estado desplegado en el repositorio de plataforma.

## Decisión

La plantilla crea el repositorio con credenciales GitHub delegadas por el usuario y genera un PR con la ruta del servicio, sus overlays y la ficha de catálogo. Cada alta cambia solo su directorio. Tras fusionar el PR, el ApplicationSet descubre los overlays y el procesador del catálogo descubre los descriptores de esos directorios en la misma revisión. Tanto el estado desplegado como la ficha tienen trazabilidad al PR. Se mantiene la revisión de plataforma antes de desplegar.

El backend resuelve la pertenencia directa a los grupos de rol del catálogo. Los permisos de catálogo de desarrolladores están limitados a los de lectura. Los administradores pueden realizar cambios desde la API. Los usuarios autenticados sin un perfil reconocido reciben una denegación de la política. Se conserva el acceso de desarrolladores a las funciones de otros plugins, incluido Scaffolder. La pertenencia de los usuarios a equipos propietarios y a roles se declara en Git. [Framework de permisos de Backstage](https://backstage.io/docs/permissions/getting-started/).

## Alternativas

- Registrar la entidad desde Scaffolder con una cuenta privilegiada. Añade una identidad con permisos de escritura al portal y desacopla el alta del catálogo de la aprobación de GitOps.
- Modificar el índice del catálogo en cada PR. Introduce un fichero compartido por todas las altas y complica la aprobación concurrente de servicios distintos.
- Alojar código y despliegues en el mismo repositorio. Simplifica el descubrimiento y modifica la propiedad de repositorios acordada en ADR-0001.

## Consecuencias

El PR es el control previo a ambos cambios. El propietario del paquete en GHCR comprueba que la imagen publicada es descargable antes de fusionar. Se declara como dependencia externa la disponibilidad de GitHub, CI, GHCR y el sondeo de Argo CD. Si falla la apertura del PR tras crear el repositorio, ese repositorio queda en GitHub para retomar la operación. El catálogo depende de su ciclo de actualización para mostrar la entidad.
