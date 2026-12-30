#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
new_ns NS1; new_ns NS2
setvar APP1 "$(rapp)"; setvar APP2 "$(rapp)-$(rstr 2)"
setvar TEAM1 "$(pick red blue green)"; setvar TEAM2 "$(pick alpha beta gamma)"
setvar CUR1 "$(rint 3 5)"; setvar CUR2 "$(rint 3 5)"
setvar TOTAL1 10; setvar PCT1 "$(pick 20 30 40)"
setvar TOTAL2 "$(pick 5 10)"; setvar PCT2 "$(pick 20 40)"
setvar V1A $((TOTAL1*(100-PCT1)/100)); setvar V2A $((TOTAL1*PCT1/100))
setvar V1B $((TOTAL2*(100-PCT2)/100)); setvar V2B $((TOTAL2*PCT2/100))
setvar DIR1 "/opt/course/${NN}/simple"; setvar DIR2 "/opt/course/${NN}/app"
course
mkdeploy() { # nome app ns réplicas imagem version
cat <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $1
spec:
  replicas: $4
  selector:
    matchLabels:
      app: $2
      version: $6
  template:
    metadata:
      labels:
        app: $2
        version: $6
    spec:
      containers:
      - name: $2
        image: $5
        ports:
        - containerPort: 80
        resources:
          requests: {cpu: 5m, memory: 8Mi}
YAML
}
mksvc() {
cat <<YAML
apiVersion: v1
kind: Service
metadata:
  name: $1
spec:
  selector:
    app: $1
  ports:
  - port: 80
    targetPort: 80
YAML
}
# --- parte 1: kustomization simples
mkdir -p "$DIR1"
mkdeploy "$APP1" "$APP1" "$NS1" "$CUR1" nginx:1-alpine v1 >"$DIR1/deployment.yaml"
mksvc "$APP1" >"$DIR1/service.yaml"
cat >"$DIR1/kustomization.yaml" <<YAML
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: ${NS1}
labels:
- pairs:
    team: ${TEAM1}
resources:
- deployment.yaml
- service.yaml
YAML
kubectl apply -k "$DIR1" >/dev/null
# --- parte 2: base + overlay prod
mkdir -p "$DIR2/base" "$DIR2/overlays/prod"
mkdeploy "$APP2" "$APP2" "$NS2" 1 nginx:1-alpine v1 >"$DIR2/base/deployment.yaml"
mksvc "$APP2" >"$DIR2/base/service.yaml"
cat >"$DIR2/base/kustomization.yaml" <<YAML
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
labels:
- pairs:
    team: ${TEAM2}
resources:
- deployment.yaml
- service.yaml
YAML
cat >"$DIR2/overlays/prod/kustomization.yaml" <<YAML
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: ${NS2}
resources:
- ../../base
replicas:
- name: ${APP2}
  count: ${CUR2}
YAML
kubectl apply -k "$DIR2/overlays/prod" >/dev/null
wait_deploy "$NS1" "$APP1"; wait_deploy "$NS2" "$APP2"
setvar RV1 "$(kubectl -n "$NS1" get svc "$APP1" -o jsonpath='{.metadata.resourceVersion}')"
setvar RV2 "$(kubectl -n "$NS2" get svc "$APP2" -o jsonpath='{.metadata.resourceVersion}')"
