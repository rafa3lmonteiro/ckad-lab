#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
kubectl -n "$NS" logs "$POD" -c "$C1" > "$COURSE/$C1.log"
kubectl -n "$NS" logs "$POD" -c "$C2" --previous > "$COURSE/crash.log"
