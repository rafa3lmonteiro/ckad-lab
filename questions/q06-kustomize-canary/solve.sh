#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
canary() { sed -e "0,/name: $2/s//name: $2-canary/" -e "s/version: v1/version: v2/" -e "s#nginx:1-alpine#httpd:2-alpine#" -e "s/replicas: .*/replicas: $3/" "$1"; }
canary "$DIR1/deployment.yaml" "$APP1" "$V2A" > "$DIR1/deployment-canary.yaml"
sed -i "s/replicas: .*/replicas: $V1A/" "$DIR1/deployment.yaml"
sed -i 's/^- deployment.yaml/- deployment.yaml\n- deployment-canary.yaml/' "$DIR1/kustomization.yaml"
kubectl apply -k "$DIR1"
canary "$DIR2/base/deployment.yaml" "$APP2" 1 > "$DIR2/base/deployment-canary.yaml"
sed -i 's/^- deployment.yaml/- deployment.yaml\n- deployment-canary.yaml/' "$DIR2/base/kustomization.yaml"
sed -i "s/count: .*/count: $V1B/" "$DIR2/overlays/prod/kustomization.yaml"
printf -- '- name: %s-canary\n  count: %s\n' "$APP2" "$V2B" >> "$DIR2/overlays/prod/kustomization.yaml"
kubectl apply -k "$DIR2/overlays/prod"
for n in "$NS1 $APP1" "$NS1 $APP1-canary" "$NS2 $APP2" "$NS2 $APP2-canary"; do wait_deploy $n; done
