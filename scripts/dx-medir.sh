#!/usr/bin/env bash
# Cronometra una repetición del experimento de Developer Experience (docs/metodologia-dx.md) y
# añade una fila a docs/dx/registro.csv. No mide nada por sí mismo: el evaluador introduce los
# conteos al terminar. Uso: scripts/dx-medir.sh <escenario> <manual|idp> <repeticion>
#   escenario: alta | estado | metricas

source "$(dirname "$0")/lib.sh"
export LC_ALL=C
require flock

scenario="${1:-}"; mode="${2:-}"; rep="${3:-}"
[[ "${scenario}" =~ ^(alta|estado|metricas)$ ]] || die "escenario: alta | estado | metricas"
[[ "${mode}" =~ ^(manual|idp)$ ]] || die "modalidad: manual | idp"
[[ "${rep}" =~ ^[1-9][0-9]*$ ]] || die "par: entero positivo sin ceros iniciales"

out="${REPO_ROOT}/docs/dx/registro.csv"

read -r -p "Pulsa Enter para INICIAR el cronómetro (${scenario}/${mode}/rep ${rep})... " _
start_ns="$(date +%s%N)"; start_iso="$(date -u +%FT%TZ)"
read -r -p "Pulsa Enter al presentar el resultado o agotar el tiempo... " _
end_ns="$(date +%s%N)"; end_iso="$(date -u +%FT%TZ)"
seconds="$(awk -v a="${start_ns}" -v b="${end_ns}" 'BEGIN { printf "%.1f", (b - a) / 1e9 }')"

read -r -p "Acciones manuales (clics, comandos, ediciones): " actions
read -r -p "Cambios de herramienta (ventana/aplicación): " switches
read -r -p "Errores o reintentos: " errors
read -r -p "¿Estado final verificado según el criterio del escenario? (si/no): " verified
read -r -p "Segundos de espera sin trabajo activo (punto decimal): " wait_seconds
read -r -p "Notas (sin comas ni datos sensibles): " notes

for count in "${actions}" "${switches}" "${errors}"; do
  [[ "${count}" =~ ^[0-9]+$ ]] || die "los conteos deben ser números enteros"
done
[[ "${verified}" =~ ^(si|no)$ ]] || die "estado final: si | no"
[[ "${wait_seconds}" =~ ^[0-9]+([.][0-9]+)?$ ]] || die "espera: segundos no negativos"
awk -v wait="${wait_seconds}" -v total="${seconds}" 'BEGIN { exit !(wait <= total) }' ||
  die "la espera no puede superar el tiempo total"

# El descriptor en modo append mantiene el bloqueo durante la lectura y la escritura.
# shellcheck disable=SC2094
(
  flock -x 9
  if [[ ! -s "${out}" ]]; then
    cat "${REPO_ROOT}/docs/dx/registro-plantilla.csv" >&9
  fi
  IFS= read -r header < "${out}"
  [[ "${header}" == *,segundos_espera ]] || die "archiva el registro anterior antes de medir con el nuevo protocolo"
  if awk -F, -v s="${scenario}" -v m="${mode}" -v r="${rep}" '$1 == s && $2 == m && $3 == r { found=1 } END { exit !found }' "${out}"; then
    die "ya existe esta combinación de escenario, modalidad y par"
  fi
  printf '%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s\n' "${scenario}" "${mode}" "${rep}" "${start_iso}" \
    "${end_iso}" "${seconds}" "${actions}" "${switches}" "${errors}" "${verified}" "${notes//,/;}" "${wait_seconds}" >&9
) 9>> "${out}"
ok "registrado en docs/dx/registro.csv (${seconds} s)"
