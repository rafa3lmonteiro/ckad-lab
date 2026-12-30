#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
new_ns NS
setvar APP "$(rapp)-$(rstr 3)"
setvar SIDE "$(pick log-tailer logger log-shipper tail)-$(rstr 3)"
setvar LOGDIR "/var/log/$(pick app service data)"
setvar LOGFILE "$(pick app access events output).log"
setvar TOKEN "event-$(rstr 6)"
setvar OUTFILE "/opt/course/${NN}/${APP}-sidecar.yaml"
course
cat >"$COURSE/${APP}.yaml" <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ${APP}
  namespace: ${NS}
spec:
  replicas: 1
  selector:
    matchLabels:
      app: ${APP}
  template:
    metadata:
      labels:
        app: ${APP}
    spec:
      containers:
      - name: ${APP}
        image: busybox:1
        command: ["sh", "-c", "i=0; while true; do i=\$((i+1)); echo \"\$(date) ${TOKEN} \$i\" >> ${LOGDIR}/${LOGFILE}; sleep 2; done"]
        volumeMounts:
        - name: logs
          mountPath: ${LOGDIR}
      volumes:
      - name: logs
        emptyDir: {}
YAML
kubectl apply -f "$COURSE/${APP}.yaml" >/dev/null
