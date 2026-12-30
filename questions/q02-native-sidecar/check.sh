#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
D="deploy/$APP"; I='{.spec.template.spec.initContainers[?(@.name=="'"$SIDE"'")]'
ck "$OUTFILE existe" test -s "$OUTFILE"
ckeq "initContainer $SIDE existe" "$SIDE" "$(jp "$NS" "$D" "$I.name}")"
ckeq "initContainer com restartPolicy: Always (sidecar nativo)" "Always" "$(jp "$NS" "$D" "$I.restartPolicy}")"
ckeq "imagem busybox:1" "busybox:1" "$(jp "$NS" "$D" "$I.image}")"
ckeq "sidecar monta o volume logs" "logs" "$(jp "$NS" "$D" "$I.volumeMounts[0].name}")"
keep ckeq "container principal inalterado" "$APP busybox:1" "$(jp "$NS" "$D" '{.spec.template.spec.containers[0].name} {.spec.template.spec.containers[0].image}')"
keep ck "rollout concluído" kubectl -n "$NS" rollout status "$D" --timeout=5s
pod=$(newest_pod "$NS" "app=$APP")
ck "kubectl logs -c $SIDE mostra o log da aplicação" bash -c "kubectl -n '$NS' logs '$pod' -c '$SIDE' --tail=5 | grep -q '$TOKEN'"
finish
