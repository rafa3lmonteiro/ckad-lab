#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
ck "PV $PV existe" kubectl get pv "$PV"
ckqty "PV capacity" "$CAP" "$(kubectl get pv "$PV" -o jsonpath='{.spec.capacity.storage}' 2>/dev/null)"
ckeq "PV accessModes" "$MODE" "$(kubectl get pv "$PV" -o jsonpath='{.spec.accessModes[*]}' 2>/dev/null)"
ckeq "PV hostPath" "$HOSTPATH" "$(kubectl get pv "$PV" -o jsonpath='{.spec.hostPath.path}' 2>/dev/null)"
keep ckeq "PV sem storageClassName" "" "$(kubectl get pv "$PV" -o jsonpath='{.spec.storageClassName}' 2>/dev/null)"
ckqty "PVC request" "$REQ" "$(jp "$NS" "pvc/$PVC" '{.spec.resources.requests.storage}')"
keep ckeq "PVC sem storageClassName (\"\")" "" "$(jp "$NS" "pvc/$PVC" '{.spec.storageClassName}')"
ckeq "PVC Bound ao PV $PV" "Bound/$PV" "$(jp "$NS" "pvc/$PVC" '{.status.phase}/{.spec.volumeName}')"
ckeq "Deployment usa o PVC" "$PVC" "$(jp "$NS" "deploy/$APP" '{.spec.template.spec.volumes[*].persistentVolumeClaim.claimName}')"
ckeq "mountPath" "$MOUNT" "$(jp "$NS" "deploy/$APP" '{.spec.template.spec.containers[0].volumeMounts[*].mountPath}')"
ckeq "imagem httpd:2-alpine" "httpd:2-alpine" "$(jp "$NS" "deploy/$APP" '{.spec.template.spec.containers[0].image}')"
ck "Pod pronto" kubectl -n "$NS" rollout status "deploy/$APP" --timeout=5s
finish
