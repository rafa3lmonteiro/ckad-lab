#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
new_ns NS
setvar CM "$(rapp)-config-$(rstr 3)"
setvar POD "$(rapp)-$(rstr 3)"
setvar KEY "$(pick mode tier region profile)"
setvar VAL "$(pick production staging blue green eu-west us-east)-$(rstr 3)"
setvar ENVNAME "APP_$(echo "$KEY" | tr a-z A-Z)"
setvar FILE "$(pick app.properties settings.conf config.ini)"
setvar MOUNT "/etc/$(pick app config myapp)"
setvar ANNK "$(pick owner contact managed-by)"
setvar ANNV "$(pick team-$(rword) ops-$(rword))"
setvar TOKEN "$(rstr 10)"
course
cat >"$COURSE/$FILE" <<CFG
# application settings
max_connections=$(rint 10 200)
timeout=$(rint 5 60)
build=${TOKEN}
CFG
