# Solução q01: CronJob

Gere o esqueleto com o kubectl e edite:

```bash
k -n ${NS} create cronjob ${CJ} --image=busybox:1 --schedule='${SCHEDULE}' \
  $do -- sh -c 'echo ${TOKEN}; sleep 2' > /opt/course/${NN}/cj.yaml
```

Edite o arquivo. Atenção: `activeDeadlineSeconds` vai no **spec do Job**
(`jobTemplate.spec`), não no do CronJob. "Terminated if it runs longer than N seconds"
é o prazo do Job, não o intervalo do schedule.

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: ${CJ}
  namespace: ${NS}
spec:
  schedule: "${SCHEDULE}"
  jobTemplate:
    spec:
      completions: ${COMPLETIONS}
      parallelism: ${PARALLELISM}
      backoffLimit: ${BACKOFF}
      activeDeadlineSeconds: ${DEADLINE}
      template:
        spec:
          restartPolicy: OnFailure
          securityContext:            # nível Pod
            runAsUser: ${UID_}
            runAsNonRoot: true
          containers:
          - name: ${CNAME}             # o create gera o nome igual ao CronJob: troque!
            image: busybox:1
            command: ["sh", "-c", "echo ${TOKEN}; sleep 2"]
            securityContext:          # nível container
              allowPrivilegeEscalation: false
              readOnlyRootFilesystem: true
```

```bash
k apply -f /opt/course/${NN}/cj.yaml
k -n ${NS} create job ${JOB} --from=cronjob/${CJ}
k -n ${NS} get pods -l job-name=${JOB}      # espere Completed
k -n ${NS} logs job/${JOB} > /opt/course/${NN}/job.log
cat /opt/course/${NN}/job.log
```

Lembretes:
- `runAsNonRoot` e `runAsUser` podem ir no Pod ou no container; `allowPrivilegeEscalation`
  e `readOnlyRootFilesystem` **só existem** no securityContext do container.
- `k explain cronjob.spec.jobTemplate.spec --recursive | less` ajuda a achar os campos.
