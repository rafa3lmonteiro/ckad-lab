# Solução q15: Ingress quebrado

Defeito sorteado nesta rodada: **${FAULT}** (host | port | pathtype | class).

Roteiro de diagnóstico (serve para qualquer um dos defeitos):

```bash
k -n ${NS} get ingress ${ING} -o yaml
k get ingressclass                       # existe só "traefik"
k -n ${NS} get svc ${SVC}                # porta ${SVCPORT}
k -n ${NS} describe ingress ${ING}       # backend: endpoints ou "<error: ...>"
curl -v http://${HOST}/api/v1/status
```

| defeito  | sintoma                                   | correção                        |
|----------|-------------------------------------------|---------------------------------|
| host     | 404 do Traefik para ${HOST}               | `host: ${HOST}`                 |
| port     | 404/502; describe mostra porta errada     | `port.number: ${SVCPORT}` (porta do **Service**, não do container) |
| pathtype | `/` funciona, `/api/...` dá 404           | `pathType: Prefix`              |
| class    | nenhum controller atende (404 em tudo)    | `ingressClassName: traefik`     |

```bash
k -n ${NS} edit ingress ${ING}
```
