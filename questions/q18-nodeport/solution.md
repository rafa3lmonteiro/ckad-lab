# Solução q18: NodePort

`k expose` não aceita `--node-port`, então gere o YAML e edite:

```bash
k -n ${NS} expose deploy ${APP} --name ${SVC} --type NodePort --port ${PORT} --target-port 80 $do > /opt/course/${NN}/svc.yaml
```

```yaml
  ports:
  - port: ${PORT}
    targetPort: 80
    nodePort: ${NODEPORT}     # acrescente
```

```bash
k apply -f /opt/course/${NN}/svc.yaml
k get nodes -o wide                                 # INTERNAL-IP
echo "curl http://<INTERNAL-IP>:${NODEPORT}" > /opt/course/${NN}/curl.sh
sh /opt/course/${NN}/curl.sh
```

Alternativa: `k -n ${NS} create service nodeport ${SVC} --tcp=${PORT}:80 --node-port=${NODEPORT}`,
mas aí o seletor fica `app=${SVC}`; seria preciso trocar para `app=${APP}`.
