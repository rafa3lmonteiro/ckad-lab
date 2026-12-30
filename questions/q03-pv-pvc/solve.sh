#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
kapply <<YAML
apiVersion: v1
kind: PersistentVolume
metadata: {name: $PV}
spec:
  capacity: {storage: $CAP}
  accessModes: [$MODE]
  hostPath: {path: $HOSTPATH}
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: $PVC, namespace: $NS}
spec:
  storageClassName: ""
  accessModes: [$MODE]
  resources: {requests: {storage: $REQ}}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: $APP, namespace: $NS}
spec:
  selector: {matchLabels: {app: $APP}}
  template:
    metadata: {labels: {app: $APP}}
    spec:
      volumes: [{name: data, persistentVolumeClaim: {claimName: $PVC}}]
      containers:
      - name: httpd
        image: httpd:2-alpine
        volumeMounts: [{name: data, mountPath: $MOUNT}]
YAML
wait_deploy "$NS" "$APP"
