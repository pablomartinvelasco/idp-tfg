# Architecture Decision Records

Formato breve (contexto, decisión, alternativas, consecuencias). Un ADR aceptado no se edita: se
sustituye por otro que lo referencie.

| ADR | Título | Estado | Fecha |
|---|---|---|---|
| [0001](0001-estructura-repositorios.md) | Monorepo de plataforma y repositorios por servicio | Aceptado | 12/10/2026 |
| [0002](0002-laboratorio-kind-docker-engine.md) | kind sobre Docker Engine en WSL2, Kubernetes 1.35 | Aceptado | 12/10/2026 |
| [0003](0003-bootstrap-y-propiedad-recursos.md) | Bootstrap en dos etapas de Terraform y propiedad única de recursos | Aceptado | 12/10/2026 |
| [0004](0004-estrategia-gitops.md) | App-of-apps, ApplicationSet y overlays por entorno | Aceptado | 12/10/2026 |
| [0005](0005-ingress-traefik.md) | Traefik como ingress y dominios `*.localtest.me` | Aceptado | 12/10/2026 |
| [0006](0006-servicios-ejemplo-go.md) | Servicios de ejemplo en Go con imagen distroless y CI hacia GHCR | Aceptado | 12/10/2026 |
| [0007](0007-autenticacion-permisos-portal.md) | Autenticación del portal con GitHub y perfiles en el catálogo | Aceptado | 12/10/2026 |
| [0008](0008-backstage-frente-a-alternativas.md) | Backstage frente a portal propio o solución gestionada | Aceptado | 15/11/2026 |
| [0009](0009-acceso-kubernetes-solo-lectura.md) | Acceso de solo lectura del portal a Kubernetes | Aceptado | 15/11/2026 |
| [0010](0010-alta-y-permisos-del-catalogo.md) | Alta por PR y autorización del catálogo | Aceptado | 17/12/2026 |
