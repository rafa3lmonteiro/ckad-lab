#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
new_ns NS
setvar VARIANT "$(pick labels egress)"
mkdep() { # nome labels-extras imagem
cat <<YAML
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: $1, namespace: ${NS}}
spec:
  replicas: 1
  selector: {matchLabels: {app: $1}}
  template:
    metadata: {labels: {app: $1$2}}
    spec:
      containers:
      - name: $1
        image: $3
        $( [ "$3" = busybox:1 ] && echo 'command: [sleep, 1d]' )
YAML
}
mksvc() { # nome porta
cat <<YAML
---
apiVersion: v1
kind: Service
metadata: {name: $1, namespace: ${NS}}
spec:
  selector: {app: $1}
  ports: [{port: $2, targetPort: 80}]
YAML
}
if [ "$VARIANT" = labels ]; then
  setvar DBPORT "$(pick 3306 5432 6379 27017)"
  setvar ROLE "$(pick db-client database-access backend)"
  setvar TIER "$(pick web frontend ui)"
  setvar NP "allow-db-$(rstr 3)"
  { mkdep database "" nginx:1-alpine; mksvc database "$DBPORT"
    mkdep frontend "" busybox:1
    mkdep other "" busybox:1
    cat <<YAML
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: default-deny-ingress, namespace: ${NS}}
spec:
  podSelector: {}
  policyTypes: [Ingress]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: ${NP}, namespace: ${NS}}
spec:
  podSelector: {matchLabels: {app: database}}
  policyTypes: [Ingress]
  ingress:
  - from:
    - podSelector:
        matchLabels:
          role: ${ROLE}
          tier: ${TIER}
    ports:
    - port: 80
YAML
  } | kapply
  setvar NPRV "$(kubectl -n "$NS" get netpol "$NP" -o jsonpath='{.metadata.resourceVersion}')"
  setvar TASKTEXT "In Namespace \`${NS}\` the Pods of Deployment \`frontend\` must be able to connect to the Pods of Deployment \`database\` (Service \`database\`, port \`${DBPORT}\`). Currently the connection is blocked.

There are NetworkPolicies in the Namespace. **Do not change or create any NetworkPolicy.** Make the connection work by changing only the labels of the \`frontend\` Pods (in the Deployment template). Pods of Deployment \`other\` must stay blocked."
else
  setvar APIPORT "$(pick 8080 8000 3000)"
  setvar NP "frontend-egress-$(rstr 3)"
  { mkdep frontend "" busybox:1; mkdep api "" nginx:1-alpine; mksvc api "$APIPORT"
    mkdep db "" nginx:1-alpine; mksvc db 5432; } | kapply
  setvar TASKTEXT "In Namespace \`${NS}\` there are the Deployments \`frontend\`, \`api\` and \`db\`, with Services \`api\` (port \`${APIPORT}\`) and \`db\` (port \`5432\`).

Create a NetworkPolicy named \`${NP}\` which restricts **outgoing** traffic of the \`frontend\` Pods so that they can only:

- connect to the \`api\` Pods (as reached through Service \`api\`)
- resolve DNS names (port 53, UDP and TCP)

All other outgoing connections of \`frontend\` must be blocked. Traffic of other Pods must not be affected."
fi
for d in $(kubectl -n "$NS" get deploy -o name); do kubectl -n "$NS" rollout status "$d" --timeout=90s >/dev/null; done
course
