#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
part() { # ns app total v1 v2 team rv
  local ns=$1 app=$2 total=$3 n1=$4 n2=$5 team=$6 rv=$7 c="$2-canary"
  ckeq "[$ns] $app com $n1 réplicas prontas" "$n1/$n1" "$(jp "$ns" "deploy/$app" '{.spec.replicas}/{.status.readyReplicas}')"
  ckeq "[$ns] $c com $n2 réplicas prontas" "$n2/$n2" "$(jp "$ns" "deploy/$c" '{.spec.replicas}/{.status.readyReplicas}')"
  ckeq "[$ns] $c: imagem httpd:2-alpine e label version=v2" "httpd:2-alpine v2" "$(jp "$ns" "deploy/$c" '{.spec.template.spec.containers[0].image} {.spec.template.metadata.labels.version}')"
  ckeq "[$ns] $c aplicado via Kustomize (label team=$team)" "$team" "$(jp "$ns" "deploy/$c" '{.metadata.labels.team}')"
  keep ckeq "[$ns] Service $app não foi alterado" "$rv" "$(jp "$ns" "svc/$app" '{.metadata.resourceVersion}')"
  local eps
  eps=$(kubectl -n "$ns" get endpointslice -l "kubernetes.io/service-name=$app" -o json 2>/dev/null | jq '[.items[].endpoints[]? | select(.conditions.ready==true)] | length')
  ckeq "[$ns] Service $app com $total endpoints" "$total" "$eps"
}
part "$NS1" "$APP1" "$TOTAL1" "$V1A" "$V2A" "$TEAM1" "$RV1"
ck "[parte 1] canary listado na kustomization" bash -c "kubectl kustomize '$DIR1' | grep -q 'name: $APP1-canary'"
part "$NS2" "$APP2" "$TOTAL2" "$V1B" "$V2B" "$TEAM2" "$RV2"
ck "[parte 2] canary está na base" bash -c "kubectl kustomize '$DIR2/base' | grep -q 'name: $APP2-canary'"
ck "[parte 2] réplicas do canary definidas no overlay prod" bash -c "grep -A1 'name: $APP2-canary' '$DIR2/overlays/prod/kustomization.yaml' | grep -q 'count: $V2B'"
finish
