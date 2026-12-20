# Plan de ejecución del experimento DX

Asignación fijada antes de medir (protocolo en [metodología DX](../metodologia-dx.md)). El evaluador es el autor. Los recorridos manuales siguen la [guía manual](../guia-manual.md) y los del portal, la [guía de uso](../guia-uso.md). Comando por repetición: `scripts/dx-medir.sh <alta|estado|metricas> <manual|idp> <par>`.

## Orden dentro de cada par

| Par | Alta | Diagnóstico (`estado`) | Métricas |
|---|---|---|---|
| 1 | manual → IDP | IDP → manual | manual → IDP |
| 2 | IDP → manual | manual → IDP | IDP → manual |
| 3 | manual → IDP | IDP → manual | manual → IDP |
| 4 | IDP → manual | manual → IDP | IDP → manual |
| 5 | manual → IDP | IDP → manual | manual → IDP |

## Preparación por escenario

- **Alta.** Identificadores nuevos por ejecución: `svc-dx1m`, `svc-dx1i`, … `svc-dx5m`, `svc-dx5i` (m = manual, i = IDP). Un calentamiento previo con `svc-calentamiento-m` y `svc-calentamiento-i` fuera del registro. Tras cada ejecución, retirar el directorio `gitops/apps/<svc>/` por PR y archivar o borrar el repositorio para que el resultado no sea visible en la siguiente.
- **Diagnóstico.** Un asistente (o el autor antes de empezar, sin mirar) fija un fallo en una variante distinta cada vez: cambiar en un PR la etiqueta de imagen del overlay de un servicio y entorno a un SHA inexistente (Argo CD deja la Application `Degraded` y el pod en `ImagePullBackOff`; un `kubectl` manual lo revertiría el `selfHeal`). La respuesta correcta es entorno, réplicas listas/deseadas y causa. Restaurar con `git revert` al terminar.
- **Métricas.** Generar la misma carga (`curl` en bucle sobre el servicio y entorno elegidos durante 2 minutos) antes de cada ejecución y fijar el rango temporal de 5 minutos.

## Datos objetivos ya medidos del flujo IDP (independientes del evaluador)

Fuente: PA-08 del 20/12/2026 (`docs/evidencias/2026-12-20_pec3_pa08_alta-svc-demo.txt`).

| Tramo | Duración |
|---|---|
| Tarea de Scaffolder (4 pasos: código, repo, GitOps, PR) | ≈ 11 s |
| CI del repositorio de servicio (test + imagen) | 99 s |
| PR abierto → fusionado (revisión y espera de la CI) | 117 s |
| Fusión → Applications `Synced`/`Healthy` | < 90 s |
| Reconstrucción completa (`make up`) | 260 s (con imágenes en caché) |

Estas esperas son comunes a las dos modalidades (la CI y la reconciliación no dependen del recorrido) y por eso el protocolo las registra aparte del tiempo activo.
