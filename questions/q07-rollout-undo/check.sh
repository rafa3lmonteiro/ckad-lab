#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
D="deploy/$APP"
ckeq "template da revisão $GOOD (imagem + env RELEASE)" "nginx:1-alpine $GOODREL" "$(jp "$NS" "$D" '{.spec.template.spec.containers[0].image} {.spec.template.spec.containers[0].env[?(@.name=="RELEASE")].value}')"
ckeq "3/3 réplicas prontas e atualizadas" "3/3/3" "$(jp "$NS" "$D" '{.spec.replicas}/{.status.readyReplicas}/{.status.updatedReplicas}')"
keep ck "nenhum Pod com erro de imagem" bash -c "! kubectl -n '$NS' get pods -l app='$APP' --no-headers | grep -Eq 'ImagePull|ErrImage'"
ckeq "revision.txt" "$GOOD" "$(tr -d '[:space:]' < "$COURSE/revision.txt" 2>/dev/null)"
finish
