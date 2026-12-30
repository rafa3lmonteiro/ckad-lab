#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
IP=$(node_ip)
keep ck "Ingress $ING existe" kubectl -n "$NS" get ingress "$ING"
ckeq "curl http://$HOST/" "$TOKEN /" "$(curl -s -m 5 --resolve "$HOST:80:$IP" "http://$HOST/" 2>/dev/null)"
ckeq "curl http://$HOST/api/v1/status" "$TOKEN /api/v1/status" "$(curl -s -m 5 --resolve "$HOST:80:$IP" "http://$HOST/api/v1/status" 2>/dev/null)"
keep ckeq "Service $SVC inalterado (porta $SVCPORT)" "$SVCPORT" "$(jp "$NS" "svc/$SVC" '{.spec.ports[0].port}')"
keep ckeq "Deployment inalterado" "1" "$(jp "$NS" "deploy/$APP" '{.metadata.generation}')"
finish
