#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
helm -n "$NS" uninstall "$REL_DEL"
helm repo update >/dev/null
helm -n "$NS" upgrade "$REL_UP" lab/webapp
helm -n "$NS" install "$REL_NEW" lab/apache --set replicaCount="$NREP"
helm -n "$NS" uninstall "$REL_PEND"
kubectl -n "$NS" rollout status deploy -l app.kubernetes.io/instance="$REL_NEW" --timeout=120s
