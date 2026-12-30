# Solução q06: canary com Kustomize

Contas: parte 1 → v1 = ${V1A}, canary = ${V2A}. Parte 2 → v1 = ${V1B}, canary = ${V2B}.

## Parte 1 (${DIR1})

```bash
cd ${DIR1}
cp deployment.yaml deployment-canary.yaml
```

Em `deployment-canary.yaml`: `name: ${APP1}-canary`, `version: v2` (selector e template),
`image: httpd:2-alpine`, `replicas: ${V2A}`. Em `deployment.yaml`: `replicas: ${V1A}`.

```yaml
# kustomization.yaml
resources:
- deployment.yaml
- deployment-canary.yaml      # novo
- service.yaml
```

```bash
k kustomize .          # confira o resultado antes
k apply -k .
```

## Parte 2 (${DIR2})

```bash
cd ${DIR2}/base
cp deployment.yaml deployment-canary.yaml   # mesmas mudanças (name, version: v2, imagem)
```

Acrescente `deployment-canary.yaml` em `base/kustomization.yaml` e as réplicas no overlay:

```yaml
# overlays/prod/kustomization.yaml
replicas:
- name: ${APP2}
  count: ${V1B}
- name: ${APP2}-canary
  count: ${V2B}
```

```bash
k kustomize ${DIR2}/overlays/prod
k apply -k ${DIR2}/overlays/prod
k -n ${NS2} get pods -L version
```

O `team` vem do `labels:` da kustomization: é por ele que dá para saber que o canary
foi aplicado via Kustomize. Não altere o Service (`k apply -k` de um Service igual não muda nada).
