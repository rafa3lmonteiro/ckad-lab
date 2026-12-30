#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
new_ns NS
helm repo add lab http://localhost:8879 --force-update >/dev/null
helm repo update lab >/dev/null
setvar REL_DEL "internal-$(pick issue-report legacy-api old-portal)"
setvar REL_UP "$(pick web shop front)-$(rstr 3)"
setvar REL_NEW "$(pick apache httpd www)-$(rstr 3)"
setvar REL_PEND "$(pick cache metrics jobs)-$(rstr 3)"
setvar NREP "$(rint 2 4)"
setvar NEWVER "2.0.0"
helm -n "$NS" install "$REL_DEL" lab/apache --version 0.1.0 >/dev/null
helm -n "$NS" install "$REL_UP" lab/webapp --version 1.0.0 >/dev/null
# release preso em pending-install: helm morto no meio do --wait
helm -n "$NS" install "$REL_PEND" lab/webapp --version 1.1.0 --set image.tag=does-not-exist --wait --timeout 10m >/dev/null 2>&1 &
HP=$!
for _ in $(seq 1 30); do
  helm -n "$NS" status "$REL_PEND" 2>/dev/null | grep -q 'pending-install' && break; sleep 1
done
sleep 1; kill -9 "$HP" 2>/dev/null || true; wait "$HP" 2>/dev/null || true
helm -n "$NS" status "$REL_PEND" | grep -q pending-install
course
