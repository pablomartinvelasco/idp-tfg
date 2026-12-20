# Guía de instalación del laboratorio

Entorno de referencia: Windows 11 + WSL2 (Ubuntu 22.04), 16 GB de RAM. Contribuye a RF-08 y RNF-01.
El estado de validación de cada paso se registra en `docs/seguimiento.md`.

## 0. Requisitos del equipo

- WSL2 con Ubuntu 22.04 o superior (o Linux nativo x86_64).
- 8 GB de RAM como mínimo para fases parciales; recomendado 16 GB con `memory=10GB` para WSL.
- 20 GB libres en disco. Puertos 80 y 443 libres (configurables en `.env`).
- `git`, `curl`, `make`, `tar`, `unzip`, `xz`.

## 1. Memoria de WSL (solo Windows)

`C:\Users\<usuario>\.wslconfig`:

```ini
[wsl2]
memory=10GB
swap=4GB
```

## 2. Docker Engine en WSL (una vez, requiere sudo)

```bash
sudo scripts/host/install-docker-wsl.sh
```

Activa systemd, instala Docker Engine desde el repositorio oficial, añade tu usuario al grupo
`docker` y ajusta límites de inotify. Después, en PowerShell: `wsl --shutdown`, y vuelve a abrir
Ubuntu. Comprueba con `docker run --rm hello-world`.

En Linux nativo basta con tener Docker Engine instalado y el usuario en el grupo `docker`.

## 3. Herramientas del proyecto

```bash
make tools        # kind, kubectl, helm, terraform, shellcheck → .tools/bin (versions.env)
cp .env.example .env   # opcional: ajustar nombre del clúster o puertos
make check        # verificaciones estáticas
make preflight    # requisitos del host
```

## 4. Clúster y plataforma GitOps

```bash
make up           # etapa 1: clúster kind · etapa 2: Argo CD + Application raíz
make verify       # verificación funcional del clúster (PA-01, PA-02) y de la plataforma
eval "$(make -s kubeconfig)"   # usar kubectl en la shell actual
```

`make up` aplica dos *root modules* de Terraform (`infra/terraform/cluster` y
`infra/terraform/bootstrap`) y espera a que Argo CD sincronice `gitops/platform` desde GitHub
(Traefik y los namespaces `apps-dev`/`apps-staging`). Argo CD lee el repositorio configurado en
`LAB_GITOPS_REPO`/`LAB_GITOPS_REVISION` (`.env`; por defecto `main` del repositorio público del
proyecto), por lo que un cambio en `gitops/` solo se aplica cuando está en esa rama.

`make bootstrap` repite solo la etapa 2 (p. ej., tras cambiar la versión de Argo CD en
`versions.env`). `make down` destruye el clúster (pide confirmación) y descarta el estado de la
etapa 2.

## 5. Acceso a Argo CD

- URL: <http://argocd.localtest.me> (desde WSL o desde el navegador de Windows).
- Usuario `admin`; contraseña inicial: `make argocd-password`.

`*.localtest.me` resuelve a `127.0.0.1` mediante DNS público; sin conexión, añade
`127.0.0.1 argocd.localtest.me` al fichero hosts (ADR-0005).

### Perfil de lectura en Argo CD

El bootstrap crea la cuenta local developer y le asigna lectura de Applications del proyecto services. El administrador configura su contraseña con argocd account update-password --account developer antes del primer acceso. Para comprobar un permiso, inicia sesión con esa cuenta y usa argocd account can-i get applications services/svc-catalogo-dev. La misma consulta con sync debe denegarse. La cuenta y la política se versionan. Las contraseñas y los tokens se administran fuera de Git. [Configuración de RBAC de Argo CD](https://argo-cd.readthedocs.io/en/stable/operator-manual/rbac/).

## 6. Servicios de ejemplo

Argo CD despliega `svc-catalogo` y `svc-pedidos` en los dos entornos a partir de `gitops/apps`
(ApplicationSet `services`). Las imágenes son públicas en GHCR: no se necesita ninguna credencial.

| Servicio | dev | staging |
|---|---|---|
| svc-catalogo | <http://svc-catalogo.dev.localtest.me/api/productos> | <http://svc-catalogo.staging.localtest.me/api/productos> |
| svc-pedidos | <http://svc-pedidos.dev.localtest.me/api/pedidos> | <http://svc-pedidos.staging.localtest.me/api/pedidos> |

`GET /` en cada URL muestra el entorno y la versión (SHA) desplegados; `/metrics`, las métricas.

## 7. Portal (Backstage)

El portal necesita un Secret `backstage-secrets` que **no está en Git**. Sin él, los pods
`backstage` y `postgres` quedan en `CreateContainerConfigError` (Argo CD marca la Application
`backstage` como `Degraded`).

1. Crear una *OAuth App* de GitHub (Settings → Developer settings → OAuth Apps) con
   *Homepage URL* `http://portal.localtest.me` y *Authorization callback URL*
   `http://portal.localtest.me/api/auth/github/handler/frame`.
2. Crear un token *fine-grained* de solo lectura de repositorios públicos (para el catálogo y TechDocs).
3. Copiar `.env.example` a `.env` y rellenar `AUTH_GITHUB_CLIENT_ID`, `AUTH_GITHUB_CLIENT_SECRET`
   y `GITHUB_TOKEN`. El fichero está excluido de Git; no lo compartas.
4. `make secrets`: crea el Secret (la contraseña de PostgreSQL se genera sola la primera vez) y,
   si cambia, reinicia el portal. Los valores no se muestran.
5. `make verify`: debe dar OK el bloque *Portal*, y *Portal → Kubernetes (solo lectura)*.
6. Abrir <http://portal.localtest.me> e iniciar sesión con la cuenta de GitHub dada de alta como
   `User` en `catalog/org.yaml`.

Cambios en `portal/` se publican con la CI `portal` (imagen etiquetada con el SHA); el despliegue
solo cambia al actualizar `newTag` en `gitops/platform/backstage/kustomization.yaml` mediante PR.

## 8. Observabilidad

Terraform autoriza el repositorio Helm de Prometheus Community en el AppProject de plataforma. Al actualizar una instalación anterior, ejecuta make bootstrap con la revisión GitOps que contiene la Application observability. Argo CD sincroniza el chart fijado en el namespace monitoring y aprovisiona el ServiceMonitor, Prometheus y Grafana.

El ServiceMonitor selecciona servicios de apps-dev y apps-staging con la etiqueta backstage.io/kubernetes-id. Prometheus consulta el puerto http y la ruta /metrics. El dashboard **Servicios IDP** combina el estado de pods de kube-state-metrics, CPU y memoria del kubelet y el contador HTTP de la aplicación. La ficha de un servicio en Backstage incluye una pestaña **Métricas** con un enlace filtrado por entorno. Tras publicar una imagen de Backstage con el cambio, actualiza su SHA en GitOps. También se puede elegir el servicio y el entorno en el [dashboard de Grafana](http://grafana.localtest.me/d/idp-servicios/servicios-idp).

Grafana concede acceso de lectura anónimo a los usuarios del laboratorio con acceso a su Ingress de loopback. Prometheus queda en la red del clúster. La retención del prototipo es de 24 horas, con un objetivo de tamaño de 1 GB y almacenamiento efímero. El chart prescinde de Alertmanager y de paneles y reglas preinstalados. [Chart de kube-prometheus-stack](https://artifacthub.io/packages/helm/prometheus-community/kube-prometheus-stack/93.4.0).

Para PA-09, genera varias solicitudes al servicio elegido, abre el enlace desde su ficha y comprueba que cada panel contiene datos de ese servicio y entorno. Registra la revisión de GitOps, el SHA de la imagen del portal y una captura con los filtros y los cuatro indicadores visibles. make verify comprueba la sincronización y disponibilidad del dashboard.

## 9. Alta con la plantilla de Go

Con la imagen actualizada de Backstage y la plantilla visible en **Crear**, selecciona **Crear servicio Go**. Elige un identificador libre con prefijo svc-, el equipo propietario y un repositorio público que puedas crear. Autoriza los permisos de GitHub que solicita Backstage para crear ese repositorio con un workflow y para proponer el PR de alta en el repositorio de plataforma.

El resultado de la tarea enlaza el nuevo repositorio y el PR. Comprueba que la CI publica el SHA inicial y que GHCR permite descargar la imagen sin credenciales. Si el primer paquete quedó privado, su propietario debe cambiar su visibilidad antes de fusionar. Tras la revisión y fusión, el ApplicationSet despliega ambos entornos y el catálogo importa la ficha del directorio GitOps. Los enlaces a cada entorno y a Argo CD aparecen en la ficha cuando termina el refresco. La pestaña Métricas usa el mismo identificador que Kubernetes.

Si GitHub falla después de crear el repositorio, conserva su URL y el SHA publicado. Si todavía falta el PR, vuelve a ejecutar la plantilla con el mismo identificador y repositorio y rellena **SHA inicial para retomar un alta**. La plantilla usa el repositorio existente y reintenta solo la propuesta GitOps.

Para PA-08, conserva la tarea completada, la ejecución de CI, el PR fusionado, la ficha y las respuestas de ambos entornos con su SHA. Para PA-14, registra aparte si un usuario pudo completar la guía desde la interfaz.
