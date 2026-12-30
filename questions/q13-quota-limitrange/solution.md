# Solução q13: ResourceQuota + LimitRange

Valores atuais: requests ${CPU_REQ}/${MEM_REQ}, limits ${CPU_LIM}/${MEM_LIM}.
Dobrando: requests **${NEW_CPU_REQ}/${NEW_MEM_REQ}**, limits **${NEW_CPU_LIM}/${NEW_MEM_LIM}**.

Quota para exatamente ${N} Pods = ${N} × valores por Pod:

| campo           | conta                     | valor          |
|-----------------|---------------------------|----------------|
| pods            | ${N}                      | ${N}           |
| requests.cpu    | ${N} × ${NEW_CPU_REQ}     | ${Q_CPU_REQ}   |
| requests.memory | ${N} × ${NEW_MEM_REQ}     | ${Q_MEM_REQ}   |
| limits.cpu      | ${N} × ${NEW_CPU_LIM}     | ${Q_CPU_LIM}   |
| limits.memory   | ${N} × ${NEW_MEM_LIM}     | ${Q_MEM_LIM}   |

Ordem que evita Pods rejeitados: primeiro LimitRange e Quota, depois o Deployment.

```bash
k -n ${NS} edit limitrange ${LR}     # max.cpu: ${NEW_CPU_LIM}  max.memory: ${NEW_MEM_LIM}
k -n ${NS} edit quota ${RQ}          # valores da tabela
k -n ${NS} set resources deploy ${APP} \
  --requests=cpu=${NEW_CPU_REQ},memory=${NEW_MEM_REQ} --limits=cpu=${NEW_CPU_LIM},memory=${NEW_MEM_LIM}
k -n ${NS} scale deploy ${APP} --replicas ${N}
```

Confira:

```bash
k -n ${NS} describe quota ${RQ}      # Used == Hard
k -n ${NS} get deploy ${APP}
k -n ${NS} get events --sort-by=.lastTimestamp | tail   # "exceeded quota" se algo não coube
```

O Deployment usa `maxSurge: 0`, então o rolling update não precisa de Pod extra.
Num Deployment com maxSurge padrão (25%) e quota exata, o Pod extra do rollout seria
rejeitado ("exceeded quota"); repare nisso se um rollout travar no exame.
