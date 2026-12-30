#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
x() { local p; p=$(newest_pod "$NS" "app=$1"); kubectl -n "$NS" exec "$p" -- wget -qO- -T 3 "$2" >/dev/null 2>&1; }
if [ "$VARIANT" = labels ]; then
  keep ckeq "NetworkPolicy $NP não foi alterada" "$NPRV" "$(jp "$NS" "netpol/$NP" '{.metadata.resourceVersion}')"
  keep ckeq "nenhuma NetworkPolicy criada" "2" "$(kubectl -n "$NS" get netpol --no-headers 2>/dev/null | wc -l | tr -d ' ')"
  ckeq "template do frontend com role=$ROLE,tier=$TIER" "$ROLE/$TIER" "$(jp "$NS" deploy/frontend '{.spec.template.metadata.labels.role}/{.spec.template.metadata.labels.tier}')"
  ck "rollout do frontend concluído" kubectl -n "$NS" rollout status deploy/frontend --timeout=5s
  ck "frontend conecta em database:$DBPORT" x frontend "http://database:$DBPORT"
  keep ck "other continua bloqueado" bash -c "$(declare -f x newest_pod); NS=$NS; ! x other http://database:$DBPORT"
else
  N="netpol/$NP"
  ckeq "podSelector app=frontend" "frontend" "$(jp "$NS" "$N" '{.spec.podSelector.matchLabels.app}')"
  ck "policyTypes inclui Egress" bash -c "kubectl -n $NS get $N -o jsonpath='{.spec.policyTypes}' | grep -q Egress"
  ck "frontend -> api:$APIPORT funciona (com DNS)" x frontend "http://api:$APIPORT"
  ck "frontend -> db:5432 bloqueado" bash -c "$(declare -f x newest_pod); NS=$NS; ! x frontend http://db:5432"
  keep ck "api -> db:5432 continua funcionando" x api "http://db:5432"
fi
finish
