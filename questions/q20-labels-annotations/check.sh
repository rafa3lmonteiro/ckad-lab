#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
J=$(kubectl -n "$NS" get pods -o json 2>/dev/null)
exp_lab=$(jq -r --arg a "$TA" --arg b "$TB" --arg p "$PREPROT" '[.items[] | select(.metadata.labels.type==$a or .metadata.labels.type==$b or .metadata.name==$p) | .metadata.name] | sort | join(",")' <<<"$J")
got_lab=$(jq -r --arg k "$LK" '[.items[] | select(.metadata.labels[$k]=="true") | .metadata.name] | sort | join(",")' <<<"$J")
ckeq "label $LK=true exatamente nos Pods certos" "$exp_lab" "$got_lab"
got_ann=$(jq -r --arg k "$AK" --arg v "$AV" '[.items[] | select(.metadata.annotations[$k]==$v) | .metadata.name] | sort | join(",")' <<<"$J")
ckeq "annotation $AK nos Pods com $LK=true" "$exp_lab" "$got_ann"
keep ck "nenhum Pod perdeu o label type" bash -c "[ \$(kubectl -n $NS get pods -l type --no-headers | wc -l) -eq 12 ]"
finish
