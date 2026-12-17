# ${{ values.name }}

Servicio Go generado desde el portal IDP. Ejecuta `go test ./...` y `go run .` para probarlo localmente. El proceso escucha en el puerto 8080. Expone su versión y entorno en `GET /` y métricas en `GET /metrics`.

La CI publica la imagen en GHCR con el SHA del commit. Si GHCR asignó visibilidad privada al paquete nuevo, su propietario debe permitir la descarga pública antes de fusionar el PR de alta de GitOps.
