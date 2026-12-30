#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
C="cm/$CM"
ckeq "ConfigMap: $KEY=$VAL" "$VAL" "$(jp "$NS" "$C" "{.data.$KEY}")"
ck "ConfigMap: chave $FILE com o conteúdo do arquivo" bash -c "diff <(kubectl -n '$NS' get '$C' -o json | jq -j '.data[\"$FILE\"]') '$COURSE/$FILE'"
ckeq "annotation $ANNK" "$ANNV" "$(kubectl -n "$NS" get "$C" -o json 2>/dev/null | jq -r --arg k "$ANNK" '.metadata.annotations[$k] // ""')"
ckeq "Pod $POD Running" "Running" "$(jp "$NS" "pod/$POD" '{.status.phase}')"
ckeq "env $ENVNAME vem do ConfigMap" "$CM/$KEY" "$(jp "$NS" "pod/$POD" "{.spec.containers[0].env[?(@.name==\"$ENVNAME\")].valueFrom.configMapKeyRef.name}/{.spec.containers[0].env[?(@.name==\"$ENVNAME\")].valueFrom.configMapKeyRef.key}")"
ckeq "printenv $ENVNAME no container" "$VAL" "$(kubectl -n "$NS" exec "$POD" -- printenv "$ENVNAME" 2>/dev/null)"
ck "arquivo $MOUNT/$FILE no container" bash -c "kubectl -n '$NS' exec '$POD' -- cat '$MOUNT/$FILE' | grep -q 'build=$TOKEN'"
finish
