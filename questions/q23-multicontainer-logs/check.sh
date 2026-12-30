#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
ck "$C1.log tem os logs de $C1" grep -qx "$TOK1" "$COURSE/$C1.log"
ck "crash.log tem os logs da instância que caiu" grep -q "$TOK_PREV" "$COURSE/crash.log"
keep ck "crash.log não tem os logs da instância atual" bash -c "! grep -q '$TOK_CUR' '$COURSE/crash.log'"
finish
