#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
S="svc/$SVC"
ckeq "tipo NodePort" "NodePort" "$(jp "$NS" "$S" '{.spec.type}')"
ckeq "port/targetPort/nodePort" "$PORT/80/$NODEPORT" "$(jp "$NS" "$S" '{.spec.ports[0].port}/{.spec.ports[0].targetPort}/{.spec.ports[0].nodePort}')"
eps=$(kubectl -n "$NS" get endpointslice -l "kubernetes.io/service-name=$SVC" -o json 2>/dev/null | jq '[.items[].endpoints[]? | select(.conditions.ready==true)] | length')
ckeq "2 endpoints" "2" "$eps"
ck "curl http://<node-ip>:$NODEPORT responde" bash -c "for i in 1 2 3 4 5; do curl -s -m 2 http://$(node_ip):$NODEPORT | grep -q nginx && exit 0; sleep 2; done; exit 1"
ck "curl.sh contém o comando com a porta $NODEPORT" grep -q "curl.*:$NODEPORT" "$COURSE/curl.sh"
finish
