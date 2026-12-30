#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
new_ns NS
setvar POD "$(rapp)-$(rstr 3)"
setvar CNAME "app"
setvar DBG "debugger-$(rstr 3)"
setvar SECRETFILE "/tmp/$(rstr 6).conf"
setvar TOKEN "$(rstr 12)"
kapply <<YAML
apiVersion: v1
kind: Pod
metadata: {name: ${POD}, namespace: ${NS}}
spec:
  containers:
  - name: ${CNAME}
    image: nginx:1-alpine
    command: ["sh", "-c", "echo ${TOKEN} > ${SECRETFILE}; exec nginx -g 'daemon off;'"]
YAML
kubectl -n "$NS" wait --for=condition=Ready pod/"$POD" --timeout=60s >/dev/null
course
