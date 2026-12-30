#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
new_ns NS
setvar APP "$(rapp)-$(rstr 3)"
setvar LR "limits-$(rstr 3)"
setvar RQ "quota-$(rstr 3)"
A=$(pick 20 25 40 50); Bm=$(pick 16 24 32)
REPL=2; N=$(rint 3 5)
setvar REPL $REPL; setvar N $N
setvar CPU_REQ "${A}m";            setvar MEM_REQ "${Bm}Mi"
setvar CPU_LIM "$((2*A))m";        setvar MEM_LIM "$((2*Bm))Mi"
setvar NEW_CPU_REQ "$((2*A))m";    setvar NEW_MEM_REQ "$((2*Bm))Mi"
setvar NEW_CPU_LIM "$((4*A))m";    setvar NEW_MEM_LIM "$((4*Bm))Mi"
setvar Q_CPU_REQ "$((N*2*A))m";    setvar Q_MEM_REQ "$((N*2*Bm))Mi"
setvar Q_CPU_LIM "$((N*4*A))m";    setvar Q_MEM_LIM "$((N*4*Bm))Mi"
kapply <<YAML
apiVersion: v1
kind: LimitRange
metadata:
  name: ${LR}
  namespace: ${NS}
spec:
  limits:
  - type: Container
    max:
      cpu: ${CPU_LIM}
      memory: ${MEM_LIM}
    min:
      cpu: 5m
      memory: 4Mi
---
apiVersion: v1
kind: ResourceQuota
metadata:
  name: ${RQ}
  namespace: ${NS}
spec:
  hard:
    pods: "${REPL}"
    requests.cpu: $((REPL*A))m
    requests.memory: $((REPL*Bm))Mi
    limits.cpu: $((REPL*2*A))m
    limits.memory: $((REPL*2*Bm))Mi
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ${APP}
  namespace: ${NS}
spec:
  replicas: ${REPL}
  strategy:
    rollingUpdate: {maxSurge: 0, maxUnavailable: 1}
  selector:
    matchLabels: {app: ${APP}}
  template:
    metadata:
      labels: {app: ${APP}}
    spec:
      containers:
      - name: ${APP}
        image: nginx:1-alpine
        resources:
          requests:
            cpu: ${A}m
            memory: ${Bm}Mi
          limits:
            cpu: $((2*A))m
            memory: $((2*Bm))Mi
YAML
wait_deploy "$NS" "$APP"
course
