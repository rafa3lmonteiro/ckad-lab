#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
[ -n "${PV:-}" ] && kubectl delete pv "$PV" --wait=false >/dev/null 2>&1
true
