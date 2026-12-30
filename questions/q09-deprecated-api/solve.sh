#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
cd "$COURSE"
sed -e 's#^apiVersion: extensions/v1beta1#apiVersion: apps/v1#' \
    -e "s#^  strategy:#  selector:\n    matchLabels:\n      app: ${APP}\n      tier: ${TIER}\n  strategy:#" \
    deployment-old.yaml > deployment.yaml
kubectl apply -f deployment.yaml
sed -e 's#^apiVersion: autoscaling/v2beta2#apiVersion: autoscaling/v2#' \
    -e 's#apiVersion: extensions/v1beta1#apiVersion: apps/v1#' hpa-old.yaml > hpa.yaml
cat >> hpa.yaml <<YAML
  - type: Resource
    resource:
      name: memory
      target:
        type: Utilization
        averageUtilization: ${MEM_UTIL}
YAML
kubectl apply -f hpa.yaml
wait_deploy "$NS" "$APP"
