#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
ckeq "$APP-v1 com $V1N réplicas" "$V1N" "$(jp "$NS" "deploy/$APP-v1" '{.spec.replicas}')"
ckeq "$APP-v1 com $V1N réplicas prontas" "$V1N" "$(jp "$NS" "deploy/$APP-v1" '{.status.readyReplicas}')"
keep ckeq "$APP-v1 ainda usa nginx:1-alpine" "nginx:1-alpine" "$(jp "$NS" "deploy/$APP-v1" '{.spec.template.spec.containers[0].image}')"
ck "Deployment $CANARY existe" kubectl -n "$NS" get deploy "$CANARY"
ckeq "$CANARY com $V2N réplicas" "$V2N" "$(jp "$NS" "deploy/$CANARY" '{.spec.replicas}')"
ckeq "$CANARY com $V2N réplicas prontas" "$V2N" "$(jp "$NS" "deploy/$CANARY" '{.status.readyReplicas}')"
ckeq "$CANARY usa httpd:2-alpine" "httpd:2-alpine" "$(jp "$NS" "deploy/$CANARY" '{.spec.template.spec.containers[0].image}')"
ckeq "Pods do canary com label app=$APP,version=v2" "$APP/v2" "$(jp "$NS" "deploy/$CANARY" '{.spec.template.metadata.labels.app}/{.spec.template.metadata.labels.version}')"
keep ckeq "Service $APP não foi alterado" "$SVC_RV" "$(jp "$NS" "svc/$APP" '{.metadata.resourceVersion}')"
eps=$(kubectl -n "$NS" get endpointslice -l "kubernetes.io/service-name=$APP" -o json 2>/dev/null \
  | jq '[.items[].endpoints[]? | select(.conditions.ready==true)] | length')
ckeq "Service $APP tem $TOTAL endpoints prontos" "$TOTAL" "$eps"
canary_ips=$(kubectl -n "$NS" get pods -l "app=$APP,version=v2" -o jsonpath='{.items[*].status.podIP}')
ep_ips=$(kubectl -n "$NS" get endpointslice -l "kubernetes.io/service-name=$APP" -o jsonpath='{.items[*].endpoints[*].addresses[*]}')
n=0; for ip in $canary_ips; do grep -qw "$ip" <<<"$ep_ips" && n=$((n+1)); done
ckeq "Pods do canary são endpoints do Service" "$V2N" "$n"
finish
