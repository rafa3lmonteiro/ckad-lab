#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
kubectl -n "$NS" create sa "$SA"
kubectl -n "$NS" set serviceaccount deploy "$APP" "$SA"
kubectl -n "$NS" create rolebinding "$RB" --role="$ROLE_OK" --serviceaccount="$NS:$SA"
wait_deploy "$NS" "$APP"
sleep 8
