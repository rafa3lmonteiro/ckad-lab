#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
D="deploy/$APP"; C='{.spec.template.spec.containers[0].resources'
ckqty "requests.cpu dobrado ($NEW_CPU_REQ)" "$NEW_CPU_REQ" "$(jp "$NS" "$D" "$C.requests.cpu}")"
ckqty "requests.memory dobrado ($NEW_MEM_REQ)" "$NEW_MEM_REQ" "$(jp "$NS" "$D" "$C.requests.memory}")"
ckqty "limits.cpu dobrado ($NEW_CPU_LIM)" "$NEW_CPU_LIM" "$(jp "$NS" "$D" "$C.limits.cpu}")"
ckqty "limits.memory dobrado ($NEW_MEM_LIM)" "$NEW_MEM_LIM" "$(jp "$NS" "$D" "$C.limits.memory}")"
ckeq "Deployment com $N réplicas" "$N" "$(jp "$NS" "$D" '{.spec.replicas}')"
ckeq "$N Pods prontos" "$N" "$(jp "$NS" "$D" '{.status.readyReplicas}')"
ckqty "LimitRange max.cpu" "$NEW_CPU_LIM" "$(jp "$NS" "limitrange/$LR" '{.spec.limits[?(@.type=="Container")].max.cpu}')"
ckqty "LimitRange max.memory" "$NEW_MEM_LIM" "$(jp "$NS" "limitrange/$LR" '{.spec.limits[?(@.type=="Container")].max.memory}')"
ckeq "ResourceQuota pods" "$N" "$(jp "$NS" "quota/$RQ" '{.spec.hard.pods}')"
ckqty "ResourceQuota requests.cpu" "$Q_CPU_REQ" "$(jp "$NS" "quota/$RQ" '{.spec.hard.requests\.cpu}')"
ckqty "ResourceQuota requests.memory" "$Q_MEM_REQ" "$(jp "$NS" "quota/$RQ" '{.spec.hard.requests\.memory}')"
ckqty "ResourceQuota limits.cpu" "$Q_CPU_LIM" "$(jp "$NS" "quota/$RQ" '{.spec.hard.limits\.cpu}')"
ckqty "ResourceQuota limits.memory" "$Q_MEM_LIM" "$(jp "$NS" "quota/$RQ" '{.spec.hard.limits\.memory}')"
finish
