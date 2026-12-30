# Solução q23: logs multi-container

```bash
k -n ${NS} get pod ${POD}                       # RESTARTS 1
k -n ${NS} get pod ${POD} -o jsonpath='{.spec.containers[*].name}'
k -n ${NS} describe pod ${POD} | grep -B2 -A8 'Last State'   # qual container reiniciou
```

```bash
k -n ${NS} logs ${POD} -c ${C1} > /opt/course/${NN}/${C1}.log
k -n ${NS} logs ${POD} -c ${C2} --previous > /opt/course/${NN}/crash.log
```

`--previous` (`-p`) mostra a instância anterior do container. Sem `-c`, com vários
containers, o kubectl usa o container padrão (anotação `kubectl.kubernetes.io/default-container`)
ou o primeiro. Para ver todos: `k logs ${POD} --all-containers --prefix`.
