#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
eps=$(kubectl -n "$NS" get endpointslice -l "kubernetes.io/service-name=$APP" -o json 2>/dev/null | jq '[.items[].endpoints[]? | select(.conditions.ready==true)] | length')
ckeq "Service $APP com $REPL endpoints" "$REPL" "$eps"
keep ckeq "porta do Service mantida" "$PORT" "$(jp "$NS" "svc/$APP" '{.spec.ports[0].port}')"
keep ckeq "Deployment inalterado" "1" "$(jp "$NS" "deploy/$APP" '{.metadata.generation}')"
ck "tester alcança http://$APP.$NS:$PORT" kubectl -n "$NS" exec tester -- wget -qO- -T 3 "http://$APP.$NS:$PORT"
ck "response.html contém a página do httpd" grep -q "It works" "$COURSE/response.html"
finish
