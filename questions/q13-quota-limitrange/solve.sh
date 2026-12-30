#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
kubectl -n "$NS" patch limitrange "$LR" --type=json -p "[{\"op\":\"replace\",\"path\":\"/spec/limits/0/max\",\"value\":{\"cpu\":\"$NEW_CPU_LIM\",\"memory\":\"$NEW_MEM_LIM\"}}]"
kubectl -n "$NS" patch quota "$RQ" --type=merge -p "{\"spec\":{\"hard\":{\"pods\":\"$N\",\"requests.cpu\":\"$Q_CPU_REQ\",\"requests.memory\":\"$Q_MEM_REQ\",\"limits.cpu\":\"$Q_CPU_LIM\",\"limits.memory\":\"$Q_MEM_LIM\"}}}"
kubectl -n "$NS" set resources deploy "$APP" --requests=cpu=$NEW_CPU_REQ,memory=$NEW_MEM_REQ --limits=cpu=$NEW_CPU_LIM,memory=$NEW_MEM_LIM
kubectl -n "$NS" scale deploy "$APP" --replicas "$N"
wait_deploy "$NS" "$APP" 180s
