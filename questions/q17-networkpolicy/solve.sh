#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
if [ "$VARIANT" = labels ]; then
  kubectl -n "$NS" patch deploy frontend --type=merge -p "{\"spec\":{\"template\":{\"metadata\":{\"labels\":{\"role\":\"$ROLE\",\"tier\":\"$TIER\"}}}}}"
  wait_deploy "$NS" frontend
else
  kapply <<YAML
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: $NP, namespace: $NS}
spec:
  podSelector: {matchLabels: {app: frontend}}
  policyTypes: [Egress]
  egress:
  - to: [{podSelector: {matchLabels: {app: api}}}]
    ports: [{port: 80, protocol: TCP}]
  - ports: [{port: 53, protocol: UDP}, {port: 53, protocol: TCP}]
YAML
fi
sleep 5
