#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
new_ns NS
setvar APP "$(rapp)"
setvar CUR "$(rint 4 7)"
setvar TOTAL "$(pick 10 10 20)"
setvar PCT "$(pick 10 20 30 40)"
setvar V1N $(( TOTAL * (100 - PCT) / 100 ))
setvar V2N $(( TOTAL * PCT / 100 ))
setvar CANARY "${APP}-canary"
course
cat >"$COURSE/${APP}-v1.yaml" <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ${APP}-v1
  namespace: ${NS}
  labels:
    app: ${APP}
    version: v1
spec:
  replicas: ${CUR}
  selector:
    matchLabels:
      app: ${APP}
      version: v1
  template:
    metadata:
      labels:
        app: ${APP}
        version: v1
    spec:
      containers:
      - name: ${APP}
        image: nginx:1-alpine
        ports:
        - containerPort: 80
        resources:
          requests:
            cpu: 5m
            memory: 8Mi
YAML
kubectl apply -f "$COURSE/${APP}-v1.yaml" >/dev/null
# selector só por app=$APP (canary clássico)
kubectl -n "$NS" create service clusterip "$APP" --tcp=80:80 >/dev/null
wait_deploy "$NS" "${APP}-v1"
setvar SVC_RV "$(kubectl -n "$NS" get svc "$APP" -o jsonpath='{.metadata.resourceVersion}')"
