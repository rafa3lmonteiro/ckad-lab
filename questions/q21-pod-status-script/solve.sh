#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
kubectl -n "$NS" run "$POD" --image=httpd:2-alpine --dry-run=client -o yaml | sed "s/^  - image: httpd:2-alpine/  - image: httpd:2-alpine/; s/    name: $POD$/    name: $CNAME/" | kubectl apply -f -
echo "kubectl -n $NS get pod $POD -o jsonpath=\"{.status.phase}\"" > "$COURSE/pod-status.sh"
kubectl -n "$NS" wait --for=condition=Ready pod/"$POD" --timeout=60s
