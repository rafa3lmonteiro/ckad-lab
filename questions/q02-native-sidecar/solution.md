# Solução q02: sidecar nativo

Desde o Kubernetes 1.29 (GA na 1.33), um **sidecar nativo** é um `initContainer` com
`restartPolicy: Always`: ele sobe antes dos containers normais e continua rodando.

```bash
cp /opt/course/${NN}/${APP}.yaml ${OUTFILE}
```

Acrescente em `spec.template.spec`:

```yaml
      initContainers:
      - name: ${SIDE}
        image: busybox:1
        restartPolicy: Always
        command: ["sh", "-c", "tail -f ${LOGDIR}/${LOGFILE}"]
        volumeMounts:
        - name: logs
          mountPath: ${LOGDIR}
```

```bash
k apply -f ${OUTFILE}
k -n ${NS} rollout status deploy ${APP}
k -n ${NS} logs deploy/${APP} -c ${SIDE} --tail=5
```

O Pod mostra `2/2` em READY (o sidecar nativo conta). Se o arquivo ainda não existir
quando o tail começa, use `tail -F` (maiúsculo), que espera o arquivo aparecer.
