# Solução q19: probes

```bash
k -n ${NS} get pods                         # Running, READY 0/1
k -n ${NS} describe pod -l app=${APP} | grep -A3 -i readiness
# Readiness probe failed: ... connect: connection refused  (porta ${BADPORT})
```

O nginx escuta na **80**. Edite o Deployment (`k -n ${NS} edit deploy ${APP}`):

```yaml
        readinessProbe:
          httpGet:
            path: /
            port: 80
          periodSeconds: 5
        livenessProbe:
          tcpSocket:
            port: 80
          initialDelaySeconds: ${DELAY}
          periodSeconds: ${PERIOD}
```

```bash
k -n ${NS} rollout status deploy ${APP}
```

Pod Running mas 0/1 = readiness falhando (não reinicia). RESTARTS subindo = liveness falhando.
