#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
kubectl -n "$NS" create configmap "$CM" --from-literal="$KEY=$VAL" --from-file="$COURSE/$FILE"
kubectl -n "$NS" annotate configmap "$CM" "$ANNK=$ANNV"
kapply <<YAML
apiVersion: v1
kind: Pod
metadata: {name: $POD, namespace: $NS}
spec:
  volumes: [{name: config, configMap: {name: $CM}}]
  containers:
  - name: $POD
    image: busybox:1
    command: [sleep, 1d]
    env: [{name: $ENVNAME, valueFrom: {configMapKeyRef: {name: $CM, key: $KEY}}}]
    volumeMounts: [{name: config, mountPath: $MOUNT}]
YAML
kubectl -n "$NS" wait --for=condition=Ready pod/"$POD" --timeout=60s
