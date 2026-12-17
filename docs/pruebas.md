# Plan y matriz de pruebas de aceptación (O8)

Criterio de la PEC1: **100 % de las pruebas críticas** y **≥ 90 % del total** superadas.
Una prueba solo se marca como superada tras ejecutarla y registrar su evidencia en el
[registro de ejecuciones](#registro-de-ejecuciones). Estados: *No ejecutada*, *Superada*,
*Fallida*, *Bloqueada*.

## Matriz

| ID | Prueba | Crítica | Objetivo / Req. | Procedimiento resumido | Resultado esperado | Estado |
|---|---|---|---|---|---|---|
| PA-01 | Creación del clúster desde código | Sí | O2 · RF-07, RNF-01 | `make tools && make up` en equipo con Docker | Clúster kind creado por Terraform sin pasos manuales | Superada |
| PA-02 | Verificación funcional del clúster y entornos | Sí | O2, O3 · RF-04 | `make verify` | Todas las comprobaciones OK (nodo, sistema, namespaces, cuotas, pod de humo) | Superada |
| PA-03 | Despliegue GitOps de 2 servicios en dev y staging | Sí | O3 · RF-03, RF-04 | Bootstrap de Argo CD; revisar Applications | 4 Applications `Synced`/`Healthy` en `apps-dev` y `apps-staging` | Superada |
| PA-04 | Propagación de un cambio desde Git | Sí | O3 · RF-03, RNF-02 | Cambiar réplicas/etiqueta en un overlay y hacer push | Argo CD aplica el cambio sin intervención | Superada |
| PA-05 | Rollback por Git | Sí | O3 · RNF-02 | `git revert` del cambio de PA-04 | El entorno vuelve a la revisión anterior | Superada |
| PA-06 | Catálogo con ≥ 2 servicios y metadatos completos | Sí | O4 · RF-01 | Abrir catálogo y fichas | Nombre, descripción, propietario, repo, entorno, docs, estado y enlaces visibles | Superada |
| PA-07 | Estado operativo en la ficha del servicio | No | O4 · RF-05 | Abrir pestañas Kubernetes / despliegue | Pods y estado de sync reales del clúster | Superada |
| PA-08 | Alta de servicio de extremo a extremo con plantilla | Sí | O5 · RF-02 | Ejecutar plantilla, fusionar PR | Repo creado, servicio en catálogo y desplegado en ambos entornos sin editar configuración central | No ejecutada |
| PA-09 | Cuatro indicadores de observabilidad desde el portal | Sí | O6 · RF-06 | Desde la ficha abrir el dashboard | Estado de pods, CPU, memoria y peticiones con datos reales | No ejecutada |
| PA-10 | Ausencia de credenciales en Git | Sí | O7 · RNF-04 | `make check` + revisión del historial | Ningún patrón de credencial; `.env` y kubeconfig no versionados | Superada |
| PA-11 | Separación de perfiles verificada en backend | Sí | O7 | Llamada a la API del portal / Argo CD como desarrollador a una acción de admin | Respuesta 403/denegación del backend | No ejecutada |
| PA-12 | Reconstrucción desde entorno limpio | Sí | O2 · RNF-01, RF-08 | Clon nuevo + guía de instalación | Plataforma operativa siguiendo solo la documentación | No ejecutada |
| PA-13 | Corrección de deriva (self-heal) | No | O3 · RNF-02 | `kubectl scale` manual de un servicio | Argo CD restablece el estado de Git | Superada |
| PA-14 | Flujo principal siguiendo la guía breve | No | RNF-05 | Usuario sigue la guía de uso | Completa alta y consulta sin usar CLIs internas | No ejecutada |

Totales: 14 pruebas, 11 críticas. Superadas a 15/11/2026: 9 de 14 (64,3 %), 7 de 11 críticas (PA-01 a PA-06 y PA-10).

## Procedimiento de PEC3 para PA-11

1. Desplegar la imagen del portal que incluya la política y registrar el SHA de la imagen y la revisión GitOps.
2. Añadir por PR una cuenta de prueba real al grupo directo developers en catalog/org.yaml, esperar a que el catálogo la procese e iniciar sesión con ella. Usar cuentas y sesiones distintas para desarrollador y administrador.
3. En ambas sesiones, comprobar que el catálogo se abre y devuelve 200 en la API de lectura. Desde la importación de catálogo, probar la validación previa del mismo catalog-info.yaml accesible en GitHub. Revisar la respuesta del backend a POST /api/catalog/locations?dryRun=true en las herramientas de red del navegador. Se espera 403 para el desarrollador y 2xx para el administrador. El modo dryRun mantiene intacto el catálogo.
4. Si el formulario para el desarrollador está oculto, usar la API autenticada con su sesión para enviar esa misma solicitud de validación. Guardar método, ruta, código, perfil y fecha en la evidencia. Excluir las cabeceras de autenticación y las cookies.
5. Conservar evidencia del permiso efectivo del desarrollador para consultar el catálogo y ejecutar la plantilla. Verificar por separado el acceso de solo lectura que se haya concedido en Argo CD si se usa una cuenta de ese perfil.

## Procedimiento de S13 para PA-12

1. Reservar un host de laboratorio aislado, con Docker y los puertos del dominio de prueba libres. Registrar sistema, recursos, revisión GitOps publicada y SHA de la imagen del portal. Partir de un clon nuevo sin kubeconfig, estado Terraform ni datos de PostgreSQL del laboratorio anterior.
2. Seguir la [guía de instalación](instalacion.md) y crear los secretos mediante su procedimiento documentado. Usar cuentas y valores del entorno de prueba. Registrar tiempos, resultados de los comandos y cualquier paso adicional necesario.
3. Ejecutar make verify y conservar el código de salida, la lista de Applications Synced/Healthy y la evidencia del acceso al portal, catálogo, endpoints de dev/staging y dashboard. Volver a ejecutar el bootstrap y anotar si Terraform converge sin cambios. Los resultados de la plantilla y de los permisos de usuario se contrastan con sus respectivas pruebas de aceptación.
4. Si el arranque falla, indicar en qué paso y si la causa pertenece al host, a una dependencia externa o al repositorio. Registrar cualquier corrección y repetir desde un entorno limpio para cerrar PA-12.

## Registro de ejecuciones

| Fecha | Prueba | Resultado | Evidencia | Incidencias / correcciones |
|---|---|---|---|---|
| 12/10/2026 | PA-01 | Superada | `make preflight` correcto (Docker 29.9.0, 9,7 GiB, 12 CPU); `make up`: `terraform apply` 1 recurso añadido, `kind_cluster.lab` creado en 50 s con `kindest/node:v1.35.0`; namespaces `apps-dev`/`apps-staging` con ResourceQuota y LimitRange aplicados | Puerto 80 ocupado por Apache del host; el autor lo desactivó (`systemctl disable --now apache2`) antes de crear el clúster |
| 12/10/2026 | PA-02 | Superada | `make verify` (exit 0): 13/13 comprobaciones OK — clúster y kubeconfig (600), `/readyz`, nodo Ready con `ingress-ready=true`, kube-system y CoreDNS listos, versión v1.35.0, namespaces con etiqueta de entorno, cuota y LimitRange, pod de humo con DNS interno | — |
| 12/10/2026 | PA-03 | Superada | `make verify` (exit 0) tres veces seguidas: plataforma 37/37 OK. `svc-catalogo-dev`, `svc-catalogo-staging`, `svc-pedidos-dev` y `svc-pedidos-staging` `Synced`/`Healthy`; cada URL `http://<svc>.<entorno>.localtest.me/` informa su entorno y el SHA desplegado (`70363c4`, `38196b8`) y `/metrics` publica `app_build_info` | Ejecutada con la Application raíz y el ApplicationSet en la rama desechable `s6-prueba-argocd` (contenido del PR de S6 con la revisión de GitOps apuntando a esa rama); repetir `make verify` tras fusionar |
| 12/10/2026 | PA-04 | Superada | Commit `1ac4d87` (réplicas de `svc-pedidos` en dev 1 → 2) subido a las 18:32:12 UTC; sin refresco manual, `svc-pedidos-dev` queda `Synced`/`Healthy` en `1ac4d87` con 2/2 réplicas listas 304 s después | Misma rama desechable. El tiempo lo marca el sondeo de Git de Argo CD (120 s + hasta 60 s de *jitter*), sin webhook |
| 12/10/2026 | PA-05 | Superada | `git revert` → commit `5161f99` subido a las 18:37:32 UTC; sin intervención, `svc-pedidos-dev` vuelve a 1/1 réplica en `5161f99` tras 184 s | Misma rama desechable |
| 12/10/2026 | PA-13 | Superada | `kubectl scale deployment/svc-catalogo -n apps-dev --replicas=3` → Argo CD (`selfHeal`) lo devuelve a 1 réplica en 2 s; la Application sigue `Synced`/`Healthy` | — |

## Verificaciones técnicas

Comprobaciones de cada fase que no sustituyen a ninguna prueba de aceptación de la matriz (no
computan en el criterio de la PEC1), pero dejan evidencia del funcionamiento de cada pieza.

| Fecha | Verificación | Resultado | Evidencia |
|---|---|---|---|
| 17/12/2026 | S9 · Validación local de la plantilla | Correcta | go vet y go test del esqueleto Go. Evaluadas expresiones de alta y recuperación de Scaffolder. Ambos overlays renderizan el hostname, selector e imagen fijada por SHA. | La ejecución de las acciones reales de GitHub queda pendiente para PA-08. |
| 17/12/2026 | S10 · Observabilidad en kind temporal | Parcial | Dos renders idénticos de Helm para el chart 93.4.0. En kind arrancaron Prometheus Operator y kube-state-metrics. | Grafana seguía descargando la imagen y Prometheus estaba en Init:0/1 al vencer el plazo de 7 minutos. El ensayo se limpió sin cambios en el laboratorio principal. |
| 17/12/2026 | S11 · Política de Argo CD | Correcta en el evaluador de Argo CD | Perfil developer: get en services/svc-catalogo-dev permitido. sync, create y get en platform/root denegados. | Las peticiones de API con una sesión real de cada perfil quedan pendientes para PA-11. |
| 12/10/2026 | S4 · Bootstrap de Argo CD (`make bootstrap`, revisión de la rama de trabajo) | Correcta | `terraform apply`: 2 recursos (`helm_release.argocd` en 31 s, `helm_release.argocd_apps` en 1 s); Argo CD v3.5.5; Applications `root`, `env-namespaces` y `traefik` en `Synced`/`Healthy` |
| 12/10/2026 | S4 · Idempotencia del bootstrap | Correcta | Segundo `make bootstrap`: `No changes`, 0 añadidos/cambiados/destruidos |
| 12/10/2026 | S4 · Verificación funcional (`make verify`) | Correcta | Clúster 13/13 OK; plataforma 20/20 OK (Argo CD disponible, AppProjects, 3 Applications sincronizadas y sanas, namespaces adoptados por `env-namespaces`, Traefik en el nodo `ingress-ready`, Ingress publicado en 127.0.0.1, `http://argocd.localtest.me` sirve la interfaz) |
| 12/10/2026 | S4 · Autorreparación de un recurso de plataforma | Correcta | `kubectl delete resourcequota/env-quota -n apps-dev` → Argo CD la restaura en 2 s con los mismos límites |
| 12/10/2026 | S4 · API de Argo CD a través de Traefik | Correcta | Login de `admin` en `/api/v1/session` → token; `/api/v1/applications` lista las 3 Applications del proyecto `platform`; sin token → HTTP 401 |
| 12/10/2026 | S4 · Consumo de memoria | Medido | `docker stats` del nodo `idp-lab-control-plane`: 1,41 GiB (clúster + Argo CD + Traefik) |
| 12/10/2026 | S6 · Pruebas unitarias de los servicios | Correcta | `go vet` y `go test` (Go 1.27.2): `svc-catalogo` 6/6 y `svc-pedidos` 7/7 en local; en CI con `-race` |
| 12/10/2026 | S6 · Imagen y ejecución endurecida | Correcta | Imágenes de 19,6 MB; contenedor con `--read-only --cap-drop ALL --security-opt no-new-privileges`: API, 404, `POST` (201 + `Location`) y `/metrics` correctos; 3,5 MiB de RAM |
| 12/10/2026 | S6 · CI de los servicios | Correcta | GitHub Actions: `svc-catalogo` run 38290239967 y `svc-pedidos` run 38290284910, *test* (~1 min) e *image* (~45 s) en verde; imágenes `ghcr.io/pablomartinvelasco/<svc>:<sha>` |
| 12/10/2026 | S6 · Descarga anónima desde GHCR | Correcta | Token anónimo + `GET /v2/<svc>/manifests/<sha>` → HTTP 200 en ambas imágenes: el clúster no necesita credenciales |
| 12/10/2026 | S6 · Validación de overlays contra el API server | Correcta | `kubectl apply --dry-run=server -k` de los 4 overlays: creados sin avisos de Pod Security `restricted` |
| 12/10/2026 | S6 · Reglas de `make check` para servicios | Correcta | Prueba negativa: overlay temporal `prod` con `newTag: latest` → 2 FAIL ("entorno dev o staging", "imagen fijada por SHA") y `make check` sale con error |
| 12/10/2026 | S6 · Frontera del AppProject `services` | Correcta | Application de prueba en `services` con destino `traefik` → `InvalidSpecError: ... do not match any of the allowed destinations in project 'services'`; 0 recursos creados; eliminada |
| 12/10/2026 | S6 · Propagación de un cambio de manifiestos | Correcta | Commit `d785a09` (etiquetas en los pods): las 4 Applications en `d785a09` y `Healthy` tras 205 s, sin refresco manual |
| 12/10/2026 | S6 · Consumo de memoria | Medido | Nodo `idp-lab-control-plane` con 6 pods de servicios (1 + 2 por servicio): 1,56 GiB; cuota usada: dev 2 pods / 32 Mi req., staging 4 pods / 64 Mi req. |
| 15/11/2026 | PA-06 | Superada | Portal con imagen `639714d` sobre `bff74c8`, sesión iniciada con GitHub (`pablomartinvelasco`). Catálogo (filtro *All*) con 3 componentes: `Portal IDP`, `Catálogo de productos` y `Pedidos`. Cada ficha de servicio muestra descripción, propietario (`Equipo Catálogo` / `Equipo Pedidos`), sistema `tienda-demo`, tipo, ciclo de vida, etiquetas, botones de repositorio y TechDocs, y enlaces a dev, staging y GitOps; los enlaces abren la URL correcta (dev/staging responden con su entorno y la versión `70363c4…`) y TechDocs genera y muestra la documentación de ambos servicios. Capturas: `docs/evidencias/2026-11-15_bff74c8_pa06_*.png` | Ejecutada por el autor desde el navegador; capturas aportadas por él. El estado en vivo (pods) corresponde a PA-07. La vista *Owned* solo muestra lo que posee el usuario (`platform-admins`); los servicios se ven en *All*. Secret creado antes con `make secrets` |
| 15/11/2026 | PA-10 | Superada | Revisión sobre la revisión `525016c` (32 commits, todas las ramas): 0 coincidencias de patrones de credenciales (`ghp_`, `github_pat_`, `AKIA`, claves privadas) en el historial, excluidos el binario minificado de yarn (falsos positivos del patrón) y `scripts/check.sh` (que define los patrones); 0 ficheros `.env`, `*.tfstate*` o kubeconfig versionados alguna vez; `.env`, `.kube/` y `*.tfstate` ignorados (`git check-ignore`); `make check` OK («.env no versionado», «sin patrones de credenciales») | Revisión hecha con `git log --all -p` y `git log --all --name-only`. No sustituye a un escáner de secretos dedicado (no se añadió ninguna herramienta nueva) |
| 15/11/2026 | PA-07 | Superada | Portal con imagen `5de35b7` sobre `main` `f3ac349`, sesión iniciada con GitHub. Pestaña *Kubernetes* de cada servicio, abierta desde el navegador: clúster `idp-lab`, 3 pods por servicio (1 en `apps-dev`, 2 en `apps-staging`), Deployments, Services e Ingress de ambos namespaces, y avisos reales de reinicios (`container=app restarted 8 times`). Los nombres de pod coinciden uno a uno con `kubectl get pods -l app.kubernetes.io/part-of=tienda-demo` (6 pods) y no aparece ningún objeto del otro servicio. Backend: `/api/kubernetes/services/<svc>` 200 con `clusterDetails=[idp-lab]`. `make verify`: 0 fallos, incluido el bloque de RBAC de solo lectura. Capturas: `docs/evidencias/2026-11-15_f3ac349_pa07_*.jpg` | Capturas hechas por Claude con el navegador, sesión del autor. Dos incidencias resueltas en origen: (1) la pestaña mostraba «Permission required» porque `crypto.randomUUID` no existe en HTTP no seguro; se añadió un polyfill (`portal/packages/app/src/randomUuidPolyfill.ts`); (2) `make verify` interpretaba `pods/log` como un pod llamado `log`; se usa `--subresource`. La vista no muestra el estado de sync de Argo CD (no hay plugin; el enlace a la Application queda pendiente) |
| 15/11/2026 | S7/S8 · Estado de partida (`bff74c8`) | Portal **no operativo** | `make verify`: 28 OK, 11 FALLIDAS (todas del portal): `backstage` `Degraded`, PostgreSQL no listo, sin respuesta del frontend. Causa: `Error: secret "backstage-secrets" not found` en ambos pods (`CreateContainerConfigError`, 12 431 reintentos en 3 días); no existe `.env` en el equipo Requiere credenciales del autor (OAuth App y token de GitHub): ver `docs/instalacion.md` §7. |
| 15/11/2026 | S8 · Comprobaciones estáticas del acceso a Kubernetes | Correcta | `make check` OK; `kubectl apply --dry-run=server` del overlay del portal acepta ServiceAccount, ClusterRole y ClusterRoleBinding; pruebas negativas: añadir `delete` o `secrets` al ClusterRole hace fallar `make check`. No es evidencia de PA-07: nada se ha ejecutado aún desde Backstage. |
| 15/11/2026 | Estado de los servicios | Correcta | 4 Applications de servicios `Synced`/`Healthy` en `bff74c8`; 6 pods `Running` (`docs/evidencias/2026-11-15_bff74c8_applications.txt`) |
| 15/11/2026 | S8 · Permisos efectivos de la ServiceAccount del portal | Correcta | `make verify` (0 fallos): puede listar pods de `apps-dev`/`apps-staging` y leer deployments; **no** puede leer Secrets ni logs, ejecutar comandos, borrar pods, modificar deployments ni actuar como administrador (`kubectl auth can-i --as system:serviceaccount:backstage:backstage`) |
| 15/11/2026 | Test E2E del portal (Playwright 1.64, imagen `mcr.microsoft.com/playwright:v1.64.0-noble`, contra `http://portal.localtest.me`) | Correcta tras corregirla | Primera ejecución: **falló** porque la aserción esperaba un texto que la página no muestra; la captura confirmó que la página era correcta (cabecera «Portal IDP», tarjeta de GitHub, sin invitado). Test corregido y repetido: 1 de 1 superado. Comprueba solo el estado sin sesión; el flujo con OAuth no se automatiza | `docs/evidencias/2026-11-15_2f610c0_e2e-playwright-login.png`. Se ejecutó con una configuración mínima porque `playwright.config.ts` del portal exige `yarn install` |
| 15/11/2026 | RF-05 · Enlaces a Argo CD en las fichas | Correcta | PR `svc-catalogo#1` y `svc-pedidos#1` (CI en verde, fusionados) añaden «Argo CD (dev)» y «Argo CD (staging)» a `catalog-info.yaml`; la ficha de `svc-catalogo` los muestra tras la resincronización del catálogo. La apertura de la interfaz de Argo CD desde el navegador automatizado no se pudo comprobar | `docs/evidencias/2026-11-15_2f610c0_enlaces-argocd-ficha-svc-catalogo.jpg` |
| 15/11/2026 | Cierre · `make verify` completo | Correcta | 69 comprobaciones OK, 0 fallos; 8 Applications `Synced`/`Healthy`; nodo `Ready` v1.35.0; los 4 endpoints informan entorno y versión | `docs/evidencias/2026-11-15_2f610c0_make-verify.txt`, `…_nodos-y-applications.txt`, `…_endpoints.txt` |
