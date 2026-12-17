# IDP TFG — Internal Developer Platform sobre Kubernetes, GitOps e IaC

Trabajo Final de Grado, Ingeniería Informática (UOC). Autor: Pablo Martín Velasco.

*Diseño e implementación de una Internal Developer Platform (IDP) basada en Kubernetes, GitOps e
infraestructura como código.*

La plataforma ofrece a los desarrolladores un portal (Backstage) para consultar el catálogo de
servicios, crear servicios nuevos desde una plantilla y ver su estado y métricas, mientras Argo CD
despliega desde Git sobre un clúster Kubernetes local creado con Terraform.

## Estado

PEC3 en validación. El clúster, Argo CD, Traefik y Backstage constituyen la base verificada en PEC2. La revisión de trabajo incorpora una plantilla Go, autorización de catálogo por perfil y un dashboard de servicio en Grafana. El detalle de las pruebas realizadas y pendientes está en el [seguimiento](docs/seguimiento.md) y el [borrador de memoria de PEC3](docs/pec3.md).

## Inicio rápido

```bash
sudo scripts/host/install-docker-wsl.sh   # una vez; después: wsl --shutdown
make tools        # CLIs fijadas en versions.env → .tools/bin
make preflight    # requisitos del host
make up           # clúster kind + Argo CD (Terraform); Argo CD despliega gitops/platform
make verify       # verificación funcional (clúster y plataforma GitOps)
make argocd-password   # contraseña inicial de admin para http://argocd.localtest.me
curl http://svc-catalogo.dev.localtest.me/api/productos   # servicio de ejemplo en dev
```

`make help` lista todos los objetivos. Guía completa: [`docs/instalacion.md`](docs/instalacion.md).

## Estructura

```text
.
├── Makefile                 # punto de entrada; delega en scripts/
├── versions.env             # versiones fijadas de todas las herramientas
├── .env.example             # configuración local (copiar a .env, no versionado)
├── scripts/                 # automatización: herramientas, preflight, clúster, verificación
│   └── host/                # preparación del host WSL (requiere sudo)
├── infra/terraform/
│   ├── cluster/             # etapa 1: clúster kind
│   └── bootstrap/           # etapa 2: Argo CD, AppProjects y Application raíz
├── gitops/                  # estado deseado que reconcilia Argo CD
│   ├── platform/
│   │   ├── apps/            # app-of-apps: Traefik, namespaces, ApplicationSet de servicios
│   │   └── namespaces/      # entornos apps-dev y apps-staging
│   └── apps/<svc>/          # despliegue de cada servicio: base + overlays dev/staging
└── docs/                    # memoria técnica: arquitectura, requisitos, ADRs, pruebas
```

El código de Backstage está en `portal/` y la plantilla Go en `templates/go-service/`. El código de cada servicio vive en su
propio repositorio `svc-<nombre>` (ADR-0001).

## Documentación

| Documento | Contenido |
|---|---|
| [Arquitectura](docs/arquitectura.md) | Componentes, propiedad de recursos, bootstrap, GitOps, entornos, riesgos |
| [Requisitos](docs/requisitos.md) | RF-01–RF-08, RNF-01–RNF-05, casos de uso, trazabilidad con O1–O8 |
| [ADRs](docs/adr/README.md) | Decisiones de arquitectura |
| [Instalación](docs/instalacion.md) | Reconstrucción del laboratorio desde cero |
| [Pruebas](docs/pruebas.md) | Plan y registro de pruebas de aceptación |
| [Seguridad](docs/seguridad.md) | Controles y limitaciones |
| [Seguimiento](docs/seguimiento.md) | Estado, decisiones e incidencias por sesión |
