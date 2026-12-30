#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
[ -n "${CNAME:-}" ] && dk rm -f "$CNAME" >/dev/null 2>&1
[ -n "${IMG:-}" ] && dk rmi "localhost:5000/$IMG:$TAG" "localhost:5000/$IMG:latest" >/dev/null 2>&1
[ -n "${LEGACY:-}" ] && dk rmi "$LEGACY" >/dev/null 2>&1
true
