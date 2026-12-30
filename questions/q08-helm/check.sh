#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
J=$(helm -n "$NS" list -o json 2>/dev/null)
st() { jq -r --arg n "$1" '.[] | select(.name==$n) | "\(.status) \(.chart)"' <<<"$J"; }
ckeq "release $REL_DEL removido" "" "$(st "$REL_DEL")"
ckeq "release $REL_UP em webapp-$NEWVER" "deployed webapp-$NEWVER" "$(st "$REL_UP")"
ckeq "release $REL_NEW instalado (lab/apache)" "deployed apache-0.2.0" "$(st "$REL_NEW")"
ckeq "$REL_NEW com replicaCount=$NREP (--set)" "$NREP" "$(helm -n "$NS" get values "$REL_NEW" -o json 2>/dev/null | jq -r .replicaCount)"
ckeq "Deployment de $REL_NEW com $NREP réplicas prontas" "$NREP" "$(kubectl -n "$NS" get deploy -l app.kubernetes.io/instance="$REL_NEW" -o jsonpath='{.items[0].status.readyReplicas}' 2>/dev/null)"
ckeq "release travado ($REL_PEND) removido" "" "$(st "$REL_PEND")"
ckeq "nenhum release pending no namespace" "0" "$(jq '[.[] | select(.status|startswith("pending"))] | length' <<<"$J")"
finish
