#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
new_ns NS
setvar APP "$(rapp)-$(rstr 3)"
setvar REPL "$(rint 2 3)"
setvar PORT "$(pick 80 8080 3333)"
kapply <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ${APP}
  namespace: ${NS}
  labels: {id: ${APP}-deployment}
spec:
  replicas: ${REPL}
  selector: {matchLabels: {id: ${APP}-pod}}
  template:
    metadata: {labels: {id: ${APP}-pod}}
    spec:
      containers:
      - name: httpd
        image: httpd:2-alpine
        ports: [{containerPort: 80}]
---
apiVersion: v1
kind: Service
metadata: {name: ${APP}, namespace: ${NS}}
spec:
  selector: {id: ${APP}-deployment}
  ports: [{port: ${PORT}, targetPort: 80}]
---
apiVersion: v1
kind: Pod
metadata: {name: tester, namespace: ${NS}}
spec:
  containers: [{name: tester, image: busybox:1, command: [sleep, 1d]}]
YAML
course
