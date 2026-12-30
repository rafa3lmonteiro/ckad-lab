#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
kubectl -n "$NS" debug "$POD" --image=busybox:1 --target="$CNAME" -c "$DBG" --profile=sysadmin -- sleep 1d
for i in $(seq 1 30); do
  [ "$(kubectl -n "$NS" get pod "$POD" -o jsonpath='{.status.ephemeralContainerStatuses[0].state.running}')" != "" ] && break; sleep 1
done
kubectl -n "$NS" exec "$POD" -c "$DBG" -- ps > "$COURSE/processes.txt"
kubectl -n "$NS" exec "$POD" -c "$DBG" -- cat "/proc/1/root$SECRETFILE" > "$COURSE/file.txt"
