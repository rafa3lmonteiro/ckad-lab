#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
kubectl -n "$NS" patch ingress "$ING" --type=json -p "[
 {\"op\":\"replace\",\"path\":\"/spec/ingressClassName\",\"value\":\"traefik\"},
 {\"op\":\"replace\",\"path\":\"/spec/rules/0/host\",\"value\":\"$HOST\"},
 {\"op\":\"replace\",\"path\":\"/spec/rules/0/http/paths/0/pathType\",\"value\":\"Prefix\"},
 {\"op\":\"replace\",\"path\":\"/spec/rules/0/http/paths/0/backend/service/port/number\",\"value\":$SVCPORT}]"
wait_deploy "$NS" "$APP"; sleep 3
