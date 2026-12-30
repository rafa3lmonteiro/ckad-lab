#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
new_ns NS
TYPES=(worker runner api cache web db)
mapfile -t T < <(printf '%s\n' "${TYPES[@]}" | shuf)
setvar TA "${T[0]}"; setvar TB "${T[1]}"
setvar LK "$(pick protected critical tier-1)"
setvar AK "$(pick owner contact escalation)"
setvar AV "$(pick team-$(rword) $(rword)@company.local)"
i=0
for t in "${T[@]}"; do
  for n in 1 2; do
    i=$((i+1))
    kubectl -n "$NS" run "pod$i" --image=busybox:1 --labels="type=$t,id=pod$i" --command -- sleep 1d >/dev/null
  done
done
# um pod "protegido" pré-existente fora dos tipos
kubectl -n "$NS" label pod pod$((i)) "$LK=true" >/dev/null
setvar PREPROT "pod$i"
course
