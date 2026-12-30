# Solução q11: ConfigMap

```bash
k -n ${NS} create configmap ${CM} \
  --from-literal=${KEY}=${VAL} \
  --from-file=/opt/course/${NN}/${FILE}          # chave = nome do arquivo
k -n ${NS} annotate configmap ${CM} ${ANNK}=${ANNV}
k -n ${NS} run ${POD} --image=busybox:1 $do --command -- sleep 1d > /opt/course/${NN}/pod.yaml
```

```yaml
spec:
  volumes:
  - name: config
    configMap:
      name: ${CM}
  containers:
  - name: ${POD}
    image: busybox:1
    command: ["sleep", "1d"]
    env:
    - name: ${ENVNAME}
      valueFrom:
        configMapKeyRef:
          name: ${CM}
          key: ${KEY}
    volumeMounts:
    - name: config
      mountPath: ${MOUNT}
```

```bash
k apply -f /opt/course/${NN}/pod.yaml
k -n ${NS} exec ${POD} -- printenv ${ENVNAME}
k -n ${NS} exec ${POD} -- ls ${MOUNT}
```

Montado como volume, **cada chave** vira um arquivo (aqui `${KEY}` e `${FILE}`).
Para montar só uma chave, use `items:` ou `subPath`.
