#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
new_ns NS
setvar POD "$(rapp)-$(rstr 3)"
setvar C1 "$(pick main web server)"
setvar C2 "$(pick sync loader fetcher)"
setvar TOK1 "c1-$(rstr 8)"
setvar TOK_PREV "first-run-$(rstr 8)"
setvar TOK_CUR "second-run-$(rstr 8)"
kapply <<YAML
apiVersion: v1
kind: Pod
metadata: {name: ${POD}, namespace: ${NS}}
spec:
  volumes: [{name: state, emptyDir: {}}]
  containers:
  - name: ${C1}
    image: busybox:1
    command: ["sh", "-c", "echo ${TOK1}; sleep 1d"]
  - name: ${C2}
    image: busybox:1
    volumeMounts: [{name: state, mountPath: /state}]
    command: ["sh", "-c", "if [ -f /state/ran ]; then echo ${TOK_CUR}; sleep 1d; else touch /state/ran; echo ${TOK_PREV}; echo 'fatal: cannot sync'; exit 1; fi"]
YAML
for _ in $(seq 1 60); do
  [ "$(kubectl -n "$NS" get pod "$POD" -o jsonpath="{.status.containerStatuses[?(@.name=='${C2}')].restartCount}")" -ge 1 ] 2>/dev/null && break; sleep 1
done
course
