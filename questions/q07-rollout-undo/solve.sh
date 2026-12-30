#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
echo "$GOOD" > "$COURSE/revision.txt"
kubectl -n "$NS" rollout undo deploy "$APP" --to-revision="$GOOD"
wait_deploy "$NS" "$APP"; sleep 3
