#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
D="deploy/$APP"
ck "Secret $SECRET existe" kubectl -n "$NS" get secret "$SECRET"
pod=$(kubectl -n "$NS" get pods -l "app=$APP" --field-selector=status.phase=Running -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
for i in $(seq 1 "$NVARS"); do
  v="VAR$i"; k="KEY$i"; val="VAL$i"
  v=${!v}; k=${!k}; val=${!val}
  ckeq "Secret: chave $k com o valor original" "$val" "$(jp "$NS" "secret/$SECRET" "{.data.$k}" | base64 -d 2>/dev/null)"
  ckeq "$v vem de secretKeyRef $SECRET/$k" "$SECRET/$k" "$(jp "$NS" "$D" "{.spec.template.spec.containers[0].env[?(@.name==\"$v\")].valueFrom.secretKeyRef.name}/{.spec.template.spec.containers[0].env[?(@.name==\"$v\")].valueFrom.secretKeyRef.key}")"
  keep ckeq "$v no container em execução" "$val" "$(kubectl -n "$NS" exec "$pod" -- printenv "$v" 2>/dev/null)"
done
keep ckeq "LOG_LEVEL não foi alterada" "info" "$(jp "$NS" "$D" '{.spec.template.spec.containers[0].env[?(@.name=="LOG_LEVEL")].value}')"
keep ckeq "réplicas mantidas" "$REPL" "$(jp "$NS" "$D" '{.spec.replicas}')"
keep ck "rollout concluído" kubectl -n "$NS" rollout status "$D" --timeout=5s
finish
