#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
D="deploy/$APP"; C='{.spec.template.spec.containers[0]'
ckeq "readinessProbe httpGet / na porta 80" "/ 80" "$(jp "$NS" "$D" "$C.readinessProbe.httpGet.path} $C.readinessProbe.httpGet.port}")"
ckeq "livenessProbe tcpSocket porta 80" "80" "$(jp "$NS" "$D" "$C.livenessProbe.tcpSocket.port}")"
ckeq "liveness initialDelaySeconds" "$DELAY" "$(jp "$NS" "$D" "$C.livenessProbe.initialDelaySeconds}")"
ckeq "liveness periodSeconds" "$PERIOD" "$(jp "$NS" "$D" "$C.livenessProbe.periodSeconds}")"
ckeq "2/2 Pods prontos" "2/2" "$(jp "$NS" "$D" '{.spec.replicas}/{.status.readyReplicas}')"
finish
