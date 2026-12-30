#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
new_ns NS
setvar APP "$(rapp)-$(rstr 3)"
G=$(rint 2 4)                 # revisões boas
setvar GOOD "$G"
setvar GOODREL "r$G-$(rstr 4)"
BAD=(ngnix:1-alpine nginx:1-alpinee nginx:1-alpine-fixed nginx:alpine-1 nignx:1-alpine)
mapfile -t BADS < <(printf '%s\n' "${BAD[@]}" | shuf | head -2)
cat <<YAML | kapply
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ${APP}
  namespace: ${NS}
  annotations:
    kubernetes.io/change-cause: initial release
spec:
  replicas: 3
  selector: {matchLabels: {app: ${APP}}}
  template:
    metadata: {labels: {app: ${APP}}}
    spec:
      containers:
      - name: ${APP}
        image: nginx:1-alpine
        env: [{name: RELEASE, value: r1-$(rstr 4)}]
        resources: {requests: {cpu: 5m, memory: 8Mi}}
YAML
wait_deploy "$NS" "$APP"
rev() { # espera a revisão N existir
  for _ in $(seq 1 30); do
    [ "$(kubectl -n "$NS" get deploy "$APP" -o jsonpath='{.metadata.annotations.deployment\.kubernetes\.io/revision}')" = "$1" ] && return; sleep 1
  done
}
CAUSES=("update configuration" "change release settings" "tune runtime" "rollout new build" "apply hotfix" "update image")
for r in $(seq 2 "$G"); do
  val="r$r-$(rstr 4)"; [ "$r" = "$G" ] && val="$GOODREL"
  kubectl -n "$NS" set env deploy/"$APP" RELEASE="$val" >/dev/null
  kubectl -n "$NS" annotate deploy/"$APP" kubernetes.io/change-cause="$(pick "${CAUSES[@]}")" --overwrite >/dev/null
  rev "$r"; wait_deploy "$NS" "$APP"
done
r=$G
for img in "${BADS[@]}"; do
  r=$((r+1))
  kubectl -n "$NS" set image deploy/"$APP" "$APP=$img" >/dev/null
  kubectl -n "$NS" annotate deploy/"$APP" kubernetes.io/change-cause="$(pick "${CAUSES[@]}")" --overwrite >/dev/null
  rev "$r"; sleep 2
done
setvar LAST "$r"
course
