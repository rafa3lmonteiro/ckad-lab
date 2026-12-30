#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
new_ns NS
setvar APP "$(rapp)"
setvar SVC "${APP}-svc"
setvar ING "${APP}-$(pick ingress ing web)"
setvar HOST "$(pick site.company.local shop.company.local blog.company.local portal.company.local)"
setvar TOKEN "hello-from-$(rstr 8)"
kapply <<YAML
apiVersion: v1
kind: ConfigMap
metadata: {name: ${APP}-html, namespace: ${NS}}
data:
  index.html: "${TOKEN}\n"
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: ${APP}, namespace: ${NS}}
spec:
  replicas: 1
  selector: {matchLabels: {app: ${APP}}}
  template:
    metadata: {labels: {app: ${APP}}}
    spec:
      containers:
      - name: nginx
        image: nginx:1-alpine
        ports: [{containerPort: 80}]
        volumeMounts: [{name: html, mountPath: /usr/share/nginx/html}]
      volumes: [{name: html, configMap: {name: ${APP}-html}}]
---
apiVersion: v1
kind: Service
metadata: {name: ${SVC}, namespace: ${NS}}
spec:
  selector: {app: ${APP}}
  ports: [{port: 80, targetPort: 80}]
YAML
course
