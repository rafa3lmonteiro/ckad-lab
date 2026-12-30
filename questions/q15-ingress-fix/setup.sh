#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
new_ns NS
setvar APP "$(rapp)"
setvar SVC "$APP-service"
setvar ING "$APP-$(rstr 3)"
setvar HOST "$(pick app.lab.local web.lab.local store.lab.local api.company.local)"
setvar SVCPORT "$(pick 8080 8000 9090 3000)"
setvar TOKEN "served-by-$(rstr 6)"
setvar FAULT "${FORCE_FAULT:-$(pick host port pathtype class)}"
H=$HOST; P=$SVCPORT; PT=Prefix; CL=traefik
case $FAULT in
  host) H="$(echo "$HOST" | sed 's/\.local$/.locla/')" ;;
  port) P=80 ;;
  pathtype) PT=Exact ;;
  class) CL=nginx ;;
esac
kapply <<YAML
apiVersion: v1
kind: ConfigMap
metadata: {name: ${APP}-conf, namespace: ${NS}}
data:
  default.conf: |
    server {
      listen 80;
      location / { default_type text/plain; return 200 "${TOKEN} \$uri\n"; }
    }
---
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
      - name: nginx
        image: nginx:1-alpine
        ports: [{containerPort: 80}]
        volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
      volumes: [{name: conf, configMap: {name: ${APP}-conf}}]
---
apiVersion: v1
kind: Service
metadata: {name: ${SVC}, namespace: ${NS}}
spec:
  selector: {app: ${APP}}
  ports: [{port: ${SVCPORT}, targetPort: 80}]
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata: {name: ${ING}, namespace: ${NS}}
spec:
  ingressClassName: ${CL}
  rules:
  - host: ${H}
    http:
      paths:
      - path: /
        pathType: ${PT}
        backend:
          service:
            name: ${SVC}
            port: {number: ${P}}
YAML
course
