#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
kubectl -n "$NS" patch deploy "$APP" --type=json -p "[
 {\"op\":\"replace\",\"path\":\"/spec/template/spec/containers/0/readinessProbe/httpGet/port\",\"value\":80},
 {\"op\":\"add\",\"path\":\"/spec/template/spec/containers/0/livenessProbe\",\"value\":{\"tcpSocket\":{\"port\":80},\"initialDelaySeconds\":$DELAY,\"periodSeconds\":$PERIOD}}]"
wait_deploy "$NS" "$APP"
