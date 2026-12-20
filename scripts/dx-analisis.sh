#!/usr/bin/env bash
# Resume los éxitos y compara pares completos del experimento DX.
source "$(dirname "$0")/lib.sh"
export LC_ALL=C

csv="${1:-${REPO_ROOT}/docs/dx/registro.csv}"
[[ -f "${csv}" ]] || die "no existe ${csv}"

awk -F, '
function describe(s, mode, column, n, range,    i, j, x, values, mid) {
  for (i = 1; i <= n; i++) {
    x = data[s, mode, column, i]
    for (j = i - 1; j >= 1 && values[j] > x; j--) values[j + 1] = values[j]
    values[j + 1] = x
  }
  mid = int((n + 1) / 2)
  med = n % 2 ? values[mid] : (values[mid] + values[mid + 1]) / 2
  if (range) printf "  %.1f [%.1f, %.1f]", med, values[1], values[n]
  else printf "  %.1f", med
  return med
}
NR == 1 { next }
NF {
  key = $1 SUBSEP $3
  scenarios[$1] = 1
  pairs[key] = 1
  attempts[$1, $2]++
  if ($10 == "si") {
    successes[$1, $2]++
    total[key, $2] = $6 + 0
    if (NF >= 12 && $12 != "") active[key, $2] = $6 - $12
    for (i = 7; i <= 9; i++) counts[key, $2, i] = $i + 0
  }
}
END {
  for (key in pairs) {
    if (!((key SUBSEP "manual") in total && (key SUBSEP "idp") in total)) continue
    split(key, pair, SUBSEP)
    s = pair[1]
    n = ++paired[s]
    for (m = 1; m <= 2; m++) {
      mode = m == 1 ? "manual" : "idp"
      data[s, mode, 6, n] = total[key, mode]
      for (i = 7; i <= 9; i++) data[s, mode, i, n] = counts[key, mode, i]
    }
    if ((key SUBSEP "manual") in active && (key SUBSEP "idp") in active) {
      a = ++active_pairs[s]
      data[s, "manual", 12, a] = active[key, "manual"]
      data[s, "idp", 12, a] = active[key, "idp"]
    }
  }

  split("alta estado metricas", order, " ")
  for (o = 1; o <= 3; o++) {
    s = order[o]
    if (!(s in scenarios)) continue
    printf "%s: pares con éxito en ambas modalidades: %d\n", s, paired[s]
    print "  modo: éxitos/intentos | total (s) | activo (s) | acciones | cambios | errores"
    for (m = 1; m <= 2; m++) {
      mode = m == 1 ? "manual" : "idp"
      printf "  %s: %d/%d", mode, successes[s, mode], attempts[s, mode]
      if (paired[s]) {
        med_total[m] = describe(s, mode, 6, paired[s], 1)
        if (active_pairs[s]) med_active[m] = describe(s, mode, 12, active_pairs[s], 1)
        else printf "  —"
        for (i = 7; i <= 9; i++) describe(s, mode, i, paired[s], 0)
      }
      print ""
    }
    if (paired[s] && med_total[1] > 0) printf "  Variación IDP del tiempo total: %+.1f %%\n", 100 * (med_total[2] / med_total[1] - 1)
    if (active_pairs[s]) {
      printf "  Pares con tiempo activo registrado: %d\n", active_pairs[s]
      if (med_active[1] > 0) printf "  Variación IDP del tiempo activo: %+.1f %%\n", 100 * (med_active[2] / med_active[1] - 1)
    }
  }
  if (!NR || NR == 1) print "Sin mediciones en el registro."
}' "${csv}"
