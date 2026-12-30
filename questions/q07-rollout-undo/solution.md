# Solução q07: rollout undo

```bash
k -n ${NS} get pods                                # ImagePullBackOff nos novos
k -n ${NS} rollout history deploy ${APP}
k -n ${NS} rollout history deploy ${APP} --revision=${LAST}   # imagem quebrada
k -n ${NS} rollout history deploy ${APP} --revision=$((LAST-1))
k -n ${NS} rollout history deploy ${APP} --revision=${GOOD}   # nginx:1-alpine: a última boa
```

As **duas** últimas revisões estão quebradas. Um `rollout undo` simples voltaria para
a penúltima, que também está quebrada. Por isso:

```bash
echo ${GOOD} > /opt/course/${NN}/revision.txt
k -n ${NS} rollout undo deploy ${APP} --to-revision=${GOOD}
k -n ${NS} rollout status deploy ${APP}
```

Depois do undo, a revisão ${GOOD} "vira" a revisão ${LAST}+1 no histórico. Por isso o
número tem que ser anotado **antes**.
