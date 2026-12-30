# Solução q05: Canary sem Kustomize

Conta: total ${TOTAL} Pods, ${PCT}% no canary → canary = ${V2N}, v1 = ${V1N}.
O Service seleciona só `app: ${APP}`, então basta o canary ter esse label para receber tráfego
(proporcional ao número de Pods).

```bash
cd /opt/course/${NN}
k -n ${NS} get svc ${APP} -o yaml | grep -A3 selector   # confira o seletor
cp ${APP}-v1.yaml ${CANARY}.yaml
```

Edite `${CANARY}.yaml`:
- `metadata.name: ${CANARY}`
- `version: v2` nos labels (metadata, selector.matchLabels e template.metadata.labels)
- `image: httpd:2-alpine`
- `replicas: ${V2N}`

> O selector precisa ser diferente do v1 (version: v2), senão os dois Deployments
> "brigam" pelos mesmos Pods.

```bash
k apply -f ${CANARY}.yaml
k -n ${NS} scale deploy ${APP}-v1 --replicas ${V1N}
k -n ${NS} get pods -l app=${APP} -L version
k -n ${NS} get endpointslice -l kubernetes.io/service-name=${APP}
```

Não use `k edit svc` nem `k apply` no Service: o check compara o resourceVersion.
