# Solução q21

```bash
k -n ${NS} run ${POD} --image=httpd:2-alpine $do > /opt/course/${NN}/pod.yaml
# troque containers[0].name para ${CNAME}
k apply -f /opt/course/${NN}/pod.yaml
```

```bash
echo 'kubectl -n ${NS} get pod ${POD} -o jsonpath="{.status.phase}"' > /opt/course/${NN}/pod-status.sh
sh /opt/course/${NN}/pod-status.sh
```

Use `kubectl`, não o alias `k`: o script roda num shell novo, sem o alias.
