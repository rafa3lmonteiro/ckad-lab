#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
new_ns NS
setvar APP "$(rapp)-$(rstr 3)"
setvar BADPORT "$(pick 8080 8000 81 3000)"
setvar DELAY "$(rint 5 15)"
setvar PERIOD "$(pick 10 15 20)"
kapply <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: ${APP}, namespace: ${NS}}
spec:
  replicas: 2
  selector: {matchLabels: {app: ${APP}}}
  template:
    metadata: {labels: {app: ${APP}}}
    spec:
      containers:
      - name: web
        image: nginx:1-alpine
        ports: [{containerPort: 80}]
        readinessProbe:
          httpGet: {path: /, port: ${BADPORT}}
          periodSeconds: 5
YAML
course
