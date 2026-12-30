# Solução q10: valores fixos → Secret

Veja os valores atuais:

```bash
k -n ${NS} get deploy ${APP} -o yaml | grep -A1 -E 'name: [A-Z_]+$'
# ou
k -n ${NS} set env deploy/${APP} --list
```

Crie a Secret (chaves em minúsculas, valores atuais):

```bash
k -n ${NS} create secret generic ${SECRET} \
  --from-literal=${KEY1}=${VAL1} \
  --from-literal=${KEY2}=${VAL2} \
  --from-literal=${KEY3}=${VAL3}    # ...e a 4ª, se houver
```

Edite o Deployment (`k -n ${NS} edit deploy ${APP}`) trocando cada `value:` por:

```yaml
        - name: ${VAR1}
          valueFrom:
            secretKeyRef:
              name: ${SECRET}
              key: ${KEY1}
```

Atenção:
- **Não** use `envFrom`: ele criaria variáveis com o nome das chaves (minúsculas),
  e o enunciado pede para manter os nomes em MAIÚSCULAS.
- Deixe `LOG_LEVEL` como está.

Confira:

```bash
k -n ${NS} rollout status deploy ${APP}
k -n ${NS} exec deploy/${APP} -- printenv ${VAR1}
```
