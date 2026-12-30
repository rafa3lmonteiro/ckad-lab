#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
D="deploy/$APP"
ck "ServiceAccount $SA existe" kubectl -n "$NS" get sa "$SA"
ckeq "Deployment usa a ServiceAccount" "$SA" "$(jp "$NS" "$D" '{.spec.template.spec.serviceAccountName}')"
ckeq "RoleBinding $RB -> Role $ROLE_OK" "Role/$ROLE_OK" "$(jp "$NS" "rolebinding/$RB" '{.roleRef.kind}/{.roleRef.name}')"
ckeq "RoleBinding $RB tem a SA como subject" "ServiceAccount/$SA/$NS" "$(jp "$NS" "rolebinding/$RB" '{.subjects[0].kind}/{.subjects[0].name}/{.subjects[0].namespace}')"
ckeq "auth can-i list pods (como a SA)" "yes" "$(kubectl auth can-i list pods -n "$NS" --as="system:serviceaccount:$NS:$SA" 2>/dev/null)"
keep ckeq "SA sem acesso a secrets (sem permissão a mais)" "no" "$(kubectl auth can-i list secrets -n "$NS" --as="system:serviceaccount:$NS:$SA" 2>/dev/null)"
keep ckeq "nenhuma Role nova criada" "3" "$(kubectl -n "$NS" get roles --no-headers 2>/dev/null | wc -l | tr -d ' ')"
keep ck "rollout concluído" kubectl -n "$NS" rollout status "$D" --timeout=5s
logs=$(kubectl -n "$NS" logs "$(newest_pod "$NS" "app=$APP")" --tail=6 2>&1)
ck "logs sem 'Forbidden'" bash -c "! grep -qi forbidden <<<\"\$1\" && grep -q NAME <<<\"\$1\"" _ "$logs"
finish
