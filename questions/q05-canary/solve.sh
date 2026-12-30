#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
sed -e "s/name: ${APP}-v1/name: ${CANARY}/" -e "s/version: v1/version: v2/" \
    -e "s#image: nginx:1-alpine#image: httpd:2-alpine#" -e "s/replicas: .*/replicas: ${V2N}/" \
    "$COURSE/${APP}-v1.yaml" | kubectl apply -f -
kubectl -n "$NS" scale deploy "${APP}-v1" --replicas "$V1N"
wait_deploy "$NS" "$CANARY"; wait_deploy "$NS" "${APP}-v1"
