#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
new_ns NS
setvar CJ "$(pick backup cleanup report sync export audit)-$(rstr 3)"
setvar CNAME "$(pick worker runner task collector)-$(rstr 3)"
setvar SCHEDULE "$(pick '*/5 * * * *' '*/10 * * * *' '*/15 * * * *' '0 */2 * * *' '30 * * * *' '*/20 * * * *' '0 3 * * *')"
C=$(rint 2 4)
setvar COMPLETIONS "$C"
setvar PARALLELISM "$(rint 1 $((C-1)))"
setvar BACKOFF "$(rint 2 6)"
setvar DEADLINE "$(pick 30 40 45 60)"
setvar UID_ "$(pick 1000 1001 2000 2500 3000)"
setvar TOKEN "ckad-$(rstr 8)"
setvar JOB "$(pick manual adhoc test oneshot)-$(rstr 3)"
course
