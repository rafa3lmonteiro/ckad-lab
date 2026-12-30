#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
new_ns NS
setvar APP "$(rapp)-$(rstr 3)"
setvar TIER "$(pick frontend backend cache worker)"
setvar REPL "$(rint 2 4)"
setvar SURGE "$(pick 1 2 25%)"
setvar UNAVAIL "$(pick 0 1)"
setvar CPU_REQ "$(pick 10m 20m 25m)"
setvar MEM_REQ "$(pick 16Mi 24Mi 32Mi)"
setvar HPA_MIN "$(rint 2 3)"
setvar HPA_MAX "$(rint 5 8)"
setvar CPU_UTIL "$(pick 50 60 70 75 80)"
setvar MEM_UTIL "$(pick 55 65 70 80 85)"
course
cat >"$COURSE/deployment-old.yaml" <<YAML
apiVersion: extensions/v1beta1
kind: Deployment
metadata:
  name: ${APP}
  namespace: ${NS}
spec:
  replicas: ${REPL}
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: ${SURGE}
      maxUnavailable: ${UNAVAIL}
  template:
    metadata:
      labels:
        app: ${APP}
        tier: ${TIER}
    spec:
      containers:
      - name: ${APP}
        image: nginx:1-alpine
        ports:
        - containerPort: 80
        resources:
          requests:
            cpu: ${CPU_REQ}
            memory: ${MEM_REQ}
YAML
cat >"$COURSE/hpa-old.yaml" <<YAML
apiVersion: autoscaling/v2beta2
kind: HorizontalPodAutoscaler
metadata:
  name: ${APP}
  namespace: ${NS}
spec:
  scaleTargetRef:
    apiVersion: extensions/v1beta1
    kind: Deployment
    name: ${APP}
  minReplicas: ${HPA_MIN}
  maxReplicas: ${HPA_MAX}
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: ${CPU_UTIL}
YAML
