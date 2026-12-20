# Guía del recorrido manual (baseline del experimento DX)

Recorridos equivalentes a los del portal, usando directamente las herramientas. Se usan como baseline en [metodología DX](metodologia-dx.md). Todos parten del mismo equipo, rama destino y permisos.

## Alta de un servicio
1. Copiar el esqueleto versionado (`templates/go-service/service`) a un directorio nuevo y sustituir el identificador del servicio.
2. Crear el repositorio público en GitHub (`gh repo create <usuario>/<svc> --public --source . --push`) y esperar a que la CI publique `ghcr.io/<usuario>/<svc>:<sha>`.
3. Copiar `templates/go-service/gitops` a `gitops/apps/<svc>/` en una rama nueva de la plataforma, sustituyendo nombre, propietario, repositorio, imagen y SHA (base y overlays dev y staging).
4. Abrir el PR contra la rama destino (`gh pr create`), completar la aprobación y fusionar.
5. Comprobar con `kubectl get applications -n argocd` y `curl http://<svc>.<entorno>.localtest.me/` que ambas Applications están `Synced`/`Healthy`; esperar a que la ficha aparezca en el catálogo.

## Diagnóstico de un servicio
1. `argocd app list` o la interfaz de Argo CD: localizar la Application `<svc>-<entorno>` degradada.
2. `kubectl get deploy,pods -n apps-<entorno> -l backstage.io/kubernetes-id=<svc>`: réplicas listas y deseadas.
3. `kubectl describe pod` y `kubectl logs`: causa observada.

## Métricas de un servicio
1. Abrir <http://grafana.localtest.me>, dashboard *Servicios IDP*.
2. Elegir *Entorno* y *Servicio*; fijar el rango temporal de la prueba.
3. Registrar los cuatro paneles (pods listos, CPU, memoria, peticiones por segundo).
