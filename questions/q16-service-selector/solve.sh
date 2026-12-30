#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
kubectl -n "$NS" patch svc "$APP" --type=json -p "[{\"op\":\"replace\",\"path\":\"/spec/selector\",\"value\":{\"id\":\"$APP-pod\"}}]"
wait_deploy "$NS" "$APP"
kubectl -n "$NS" wait --for=condition=Ready pod/tester --timeout=60s
for i in $(seq 1 10); do kubectl -n "$NS" exec tester -- wget -qO- -T 3 "http://$APP.$NS:$PORT" > "$COURSE/response.html" && break; sleep 2; done
