#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
ckeq "Pod $POD com container $CNAME e httpd:2-alpine" "$CNAME httpd:2-alpine" "$(jp "$NS" "pod/$POD" '{.spec.containers[0].name} {.spec.containers[0].image}')"
ckeq "Pod Running" "Running" "$(jp "$NS" "pod/$POD" '{.status.phase}')"
ck "pod-status.sh usa kubectl" grep -q kubectl "$COURSE/pod-status.sh"
ckeq "sh pod-status.sh imprime só a fase" "Running" "$(sh "$COURSE/pod-status.sh" 2>/dev/null | tr -d '[:space:]')"
finish
