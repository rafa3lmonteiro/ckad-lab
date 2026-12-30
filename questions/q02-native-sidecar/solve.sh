#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
python3 - "$COURSE/${APP}.yaml" "$OUTFILE" <<'PY'
import sys, os
s = open(sys.argv[1]).read()
side = f"""      initContainers:
      - name: {os.environ['SIDE']}
        image: busybox:1
        restartPolicy: Always
        command: ["sh", "-c", "tail -F {os.environ['LOGDIR']}/{os.environ['LOGFILE']}"]
        volumeMounts:
        - name: logs
          mountPath: {os.environ['LOGDIR']}
      containers:"""
s = s.replace("      containers:", side, 1)
open(sys.argv[2], "w").write(s)
PY
kubectl apply -f "$OUTFILE"
wait_deploy "$NS" "$APP"; sleep 5
