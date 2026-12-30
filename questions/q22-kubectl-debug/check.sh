#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
E='{.spec.ephemeralContainers[?(@.name=="'"$DBG"'")]'
ckeq "container efêmero $DBG com busybox:1" "$DBG busybox:1" "$(jp "$NS" "pod/$POD" "$E.name} $E.image}")"
ckeq "targetContainerName" "$CNAME" "$(jp "$NS" "pod/$POD" "$E.targetContainerName}")"
ckeq "profile sysadmin (privileged)" "true" "$(jp "$NS" "pod/$POD" "$E.securityContext.privileged}")"
keep ckeq "Pod não foi reiniciado/recriado" "0" "$(jp "$NS" "pod/$POD" '{.status.containerStatuses[0].restartCount}')"
ck "processes.txt mostra o nginx" grep -q "nginx: master process" "$COURSE/processes.txt"
ckeq "file.txt" "$TOKEN" "$(tr -d '[:space:]' < "$COURSE/file.txt" 2>/dev/null)"
finish
