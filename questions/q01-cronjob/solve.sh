#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
kapply <<YAML
apiVersion: batch/v1
kind: CronJob
metadata: {name: $CJ, namespace: $NS}
spec:
  schedule: "$SCHEDULE"
  jobTemplate:
    spec:
      completions: $COMPLETIONS
      parallelism: $PARALLELISM
      backoffLimit: $BACKOFF
      activeDeadlineSeconds: $DEADLINE
      template:
        spec:
          restartPolicy: OnFailure
          securityContext: {runAsUser: $UID_, runAsNonRoot: true}
          containers:
          - name: $CNAME
            image: busybox:1
            command: ["sh", "-c", "echo $TOKEN; sleep 2"]
            securityContext: {allowPrivilegeEscalation: false, readOnlyRootFilesystem: true}
YAML
kubectl -n "$NS" create job "$JOB" --from=cronjob/"$CJ"
kubectl -n "$NS" wait --for=condition=complete job/"$JOB" --timeout=90s
kubectl -n "$NS" logs job/"$JOB" > "$COURSE/job.log"
