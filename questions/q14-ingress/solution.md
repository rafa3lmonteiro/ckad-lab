# Solução q14: Ingress do zero

```bash
k get ingressclass            # -> traefik
k -n ${NS} get svc ${SVC}     # porta 80
```

Imperativo (rápido):

```bash
k -n ${NS} create ingress ${ING} --class=traefik \
  --rule="${HOST}/*=${SVC}:80"
```

`/*` no `--rule` gera `path: /` com `pathType: Prefix` (sem o `*` seria `Exact`).

Declarativo:

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: ${ING}
  namespace: ${NS}
spec:
  ingressClassName: traefik
  rules:
  - host: ${HOST}
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: ${SVC}
            port:
              number: 80
```

```bash
curl -s http://${HOST}/ | tee /opt/course/${NN}/response.txt
curl -s http://${HOST}:30080/      # mesmo resultado pelo NodePort do Traefik
```

Se não responder: `k -n ${NS} describe ingress ${ING}` e `k -n ${NS} get endpointslice`.
