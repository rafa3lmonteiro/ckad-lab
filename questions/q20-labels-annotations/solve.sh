#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
kubectl -n "$NS" label pod -l "type in ($TA,$TB)" "$LK=true"
kubectl -n "$NS" annotate pod -l "$LK=true" "$AK=$AV"
