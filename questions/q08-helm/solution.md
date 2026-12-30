# Solução q08: Helm

```bash
helm version --short        # este lab usa Helm 4
helm -n ${NS} ls            # Helm 4: já mostra TODOS os status
helm -n ${NS} ls --pending  # só os pending-*
# Helm 3: 'ls' esconde pending; é preciso 'helm ls -a' (no Helm 4 o -a não existe mais)
```

1. Remover:

```bash
helm -n ${NS} uninstall ${REL_DEL}
```

2. Upgrade para a versão mais nova:

```bash
helm repo update
helm search repo lab/webapp --versions     # mais nova: ${NEWVER}
helm -n ${NS} upgrade ${REL_UP} lab/webapp            # sem --version = a mais nova
helm -n ${NS} ls
```

3. Install com `--set`:

```bash
helm show values lab/apache | grep -i replica
helm -n ${NS} install ${REL_NEW} lab/apache --set replicaCount=${NREP}
```

4. Release travado: STATUS `pending-install` (no Helm 3 só aparece com `-a`):

```bash
helm -n ${NS} ls --pending
helm -n ${NS} uninstall ${REL_PEND}
```

Em versões antigas do Helm podia ser preciso apagar o Secret `sh.helm.release.v1.${REL_PEND}.v1`
manualmente. Com o Helm atual o `uninstall` resolve.
