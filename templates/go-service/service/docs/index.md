# ${{ values.name }}

Servicio Go generado desde la plataforma interna. La CI publica una imagen por revisión en GHCR. Su despliegue en dev y staging se mantiene en el repositorio de plataforma.

Usa GET / para consultar el entorno y la revisión, y GET /metrics para consultar las métricas Prometheus.
