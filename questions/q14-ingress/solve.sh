#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
kubectl -n "$NS" create ingress "$ING" --class=traefik --rule="${HOST}/*=${SVC}:80"
wait_deploy "$NS" "$APP"
for i in $(seq 1 20); do
  curl -fs --resolve "$HOST:80:$(node_ip)" "http://$HOST/" > "$COURSE/response.txt" && break; sleep 2
done
