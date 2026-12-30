# Solução q17: NetworkPolicy

Variante sorteada nesta rodada: **${VARIANT}**

## Variante "labels"

```bash
k -n ${NS} get netpol
k -n ${NS} describe netpol ${NP}
#   PodSelector: app=database
#   Allowing ingress traffic: From PodSelector: role=${ROLE},tier=${TIER}  To Port: 80
```

O `from` com **um** podSelector e dois labels exige que o Pod tenha **os dois** (AND).
Acrescente no template do Deployment frontend (não no metadata do Deployment):

```bash
k -n ${NS} edit deploy frontend
```
```yaml
  template:
    metadata:
      labels:
        app: frontend
        role: ${ROLE}
        tier: ${TIER}
```

```bash
k -n ${NS} exec deploy/frontend -- wget -qO- -T 3 http://database:${DBPORT}
```

Repare que a policy libera a porta **80** (a do container). A NetworkPolicy atua depois
do Service, então sempre vale a porta do Pod (targetPort), não a do Service.

## Variante "egress"

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: ${NP}
  namespace: ${NS}
spec:
  podSelector:
    matchLabels:
      app: frontend
  policyTypes:
  - Egress
  egress:
  - to:                          # regra 1: api, na porta do CONTAINER (80)
    - podSelector:
        matchLabels:
          app: api
    ports:
    - port: 80
      protocol: TCP
  - ports:                       # regra 2: DNS para qualquer destino
    - port: 53
      protocol: UDP
    - port: 53
      protocol: TCP
```

Pegadinhas:
- A porta é a **targetPort** (80), não a do Service (${APIPORT}).
- `to` e `ports` no **mesmo** item = AND. Se você colocar a porta 53 dentro do item que
  tem `to: podSelector app=api`, o DNS só fica liberado para os Pods do api, que não são
  o DNS. A regra do DNS precisa ser um item separado, sem `to`.
- Sem a regra de DNS, `wget http://api:...` falha por não resolver o nome.

```bash
k -n ${NS} exec deploy/frontend -- wget -qO- -T 3 http://api:${APIPORT}   # ok
k -n ${NS} exec deploy/frontend -- wget -qO- -T 3 http://db:5432         # timeout
```
