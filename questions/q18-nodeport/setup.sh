#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
new_ns NS
setvar APP "$(rapp)-$(rstr 3)"
setvar SVC "$APP-np"
setvar PORT "$(pick 8080 9000 8888 3000)"
setvar NODEPORT "$(rint 30100 32700)"
kubectl -n "$NS" create deploy "$APP" --image=nginx:1-alpine --replicas=2 --port=80 >/dev/null
course
