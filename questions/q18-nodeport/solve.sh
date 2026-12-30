#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
kubectl -n "$NS" expose deploy "$APP" --name "$SVC" --type NodePort --port "$PORT" --target-port 80 --dry-run=client -o yaml \
  | sed "s/targetPort: 80/targetPort: 80\n    nodePort: $NODEPORT/" | kubectl apply -f -
echo "curl http://$(node_ip):$NODEPORT" > "$COURSE/curl.sh"
wait_deploy "$NS" "$APP"; sleep 2
