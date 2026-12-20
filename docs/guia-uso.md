# Guía de uso del portal (una página)

Público: desarrollador con una cuenta de GitHub dada de alta en `catalog/org.yaml`. Cubre RF-02, RF-05, RF-06 y RNF-05. La prueba PA-14 consiste en que una persona complete esta guía solo desde el navegador.

**Requisito previo.** El administrador ha levantado el laboratorio ([instalación](instalacion.md)) y ha dado de alta tu usuario en el catálogo. La primera vez que crees un servicio, GitHub te pedirá autorizar los permisos `public_repo` y `workflow` para la aplicación «IDP TFG»; solo se piden esos dos.

## 1. Entrar y consultar el catálogo
1. Abre <http://portal.localtest.me> y pulsa **Sign in** (GitHub).
2. En **Catalog** elige el filtro *All*. Abre la ficha de un servicio: descripción, propietario, repositorio, enlaces a dev, staging y Argo CD.

## 2. Crear un servicio
1. **Create** → **Crear servicio Go**.
2. Rellena el identificador (`svc-` + minúsculas, p. ej. `svc-pagos`), el equipo propietario y, en *Repositorio público de código*, tu usuario de GitHub como *Owner* y el mismo identificador como *Repository*. Pulsa **Review** y **Create**.
3. La tarea muestra cuatro pasos. Al terminar, abre el enlace al **PR de alta** (repositorio de plataforma).
4. Espera a que la CI del repositorio nuevo termine en verde y pide la aprobación del PR al administrador de plataforma. Si GHCR dejó el paquete privado, su propietario lo cambia a público antes de fusionar.
5. Fusionado el PR, Argo CD despliega en dev y staging y, en unos minutos, la ficha aparece en el catálogo.

## 3. Comprobar el estado
- Ficha → pestaña **Kubernetes**: pods, Deployments, Services e Ingress de dev y staging.
- Ficha → **Overview** → enlace «Servicio en dev/staging» (muestra entorno y versión) o «Argo CD».

## 4. Consultar las métricas
Ficha → pestaña **Métricas** → «Abrir métricas de dev/staging en Grafana». El dashboard *Servicios IDP* muestra pods listos, CPU, memoria y peticiones HTTP por segundo del servicio y entorno elegidos.

## Si algo falla
| Síntoma | Qué hacer |
|---|---|
| La tarea falla en «Crear repositorio» con *Not Found* | Autoriza los permisos que pide GitHub; cierra sesión en el portal y vuelve a entrar. |
| Falla después de crear el repositorio | Repite la plantilla con el mismo identificador y rellena *SHA inicial para retomar un alta*. |
| La ficha no aparece tras fusionar | El catálogo se refresca cada pocos minutos; espera y recarga. |
| Un botón de administración no responde | Tu perfil es *developer*: el backend deniega esas acciones (403). |
