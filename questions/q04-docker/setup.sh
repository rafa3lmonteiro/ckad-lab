#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
setvar IMG "$(pick sun-cipher moon-relay star-agent comet-proxy)"
setvar TAG "v$(rint 1 4).$(rint 0 9).$(rint 0 9)"
setvar ENVNAME "$(pick CIPHER_ID RELAY_KEY AGENT_ID PROXY_SECRET)"
setvar ENVVAL "$(rstr 4)-$(rint 1000 9999)-$(rstr 4)"
setvar CNAME "$(pick runner app tester)-$(rstr 3)"
setvar LEGACY "lab/legacy-$(rstr 4):$(rint 1 9).$(rint 0 9)"
course
mkdir -p "$COURSE/image"
cat >"$COURSE/image/Dockerfile" <<DF
FROM busybox:1
ENV ${ENVNAME}=changeme
COPY run.sh /run.sh
RUN chmod +x /run.sh
CMD ["/run.sh"]
DF
cat >"$COURSE/image/run.sh" <<'SH'
#!/bin/sh
while true; do
  echo "$(date) running with VAR_PLACEHOLDER=${VAR_PLACEHOLDER}"
  sleep 3
done
SH
sed -i "s/VAR_PLACEHOLDER/${ENVNAME}/g" "$COURSE/image/run.sh"
# imagem "legada" para carregar
dk tag busybox:1 "$LEGACY"
dk save "$LEGACY" | gzip > "$COURSE/legacy.tar.gz"
dk rmi "$LEGACY" >/dev/null
