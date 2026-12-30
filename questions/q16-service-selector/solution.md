# Solução q16: Service sem endpoints

```bash
k -n ${NS} get svc,endpointslice           # endpoints vazios
k -n ${NS} describe svc ${APP} | grep -i selector     # id=${APP}-deployment
k -n ${NS} get pods --show-labels                     # id=${APP}-pod
```

O Service está selecionando o label do **Deployment** (metadata.labels), mas precisa
selecionar o label dos **Pods** (spec.template.metadata.labels).

```bash
k -n ${NS} edit svc ${APP}       # selector: id: ${APP}-pod
k -n ${NS} get endpointslice -l kubernetes.io/service-name=${APP}
k -n ${NS} exec tester -- wget -qO- http://${APP}.${NS}:${PORT} > /opt/course/${NN}/response.html
```
