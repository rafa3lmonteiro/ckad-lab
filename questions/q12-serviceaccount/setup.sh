#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
new_ns NS
setvar APP "$(pick pod-watcher inventory-agent cluster-scanner health-reporter)"
setvar SA "$(pick sa watcher agent scanner)-$(rstr 4)"
setvar RB "$(pick binding rb access)-$(rstr 4)"
mapfile -t R < <(printf '%s\n' observer monitor auditor inspector | shuf | head -3)
for i in 0 1 2; do R[$i]="${R[$i]}-$(rstr 3)"; done
setvar ROLE_OK "${R[0]}"
setvar ROLE_D1 "${R[1]}"
setvar ROLE_D2 "${R[2]}"
kubectl -n "$NS" create role "$ROLE_OK" --verb=get,list,watch --resource=pods >/dev/null
kubectl -n "$NS" create role "$ROLE_D1" --verb=get,list --resource=secrets,configmaps >/dev/null
kubectl -n "$NS" create role "$ROLE_D2" --verb=get,list,watch --resource=deployments,services >/dev/null
kapply <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ${APP}
  namespace: ${NS}
spec:
  replicas: 1
  selector:
    matchLabels: {app: ${APP}}
  template:
    metadata:
      labels: {app: ${APP}}
    spec:
      containers:
      - name: ${APP}
        image: localhost:5000/kubectl:lab
        command: ["bash", "-c", "while true; do date; kubectl get pods -n ${NS}; sleep 5; done"]
YAML
course
