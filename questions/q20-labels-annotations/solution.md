# Solução q20: labels/annotations com seletores

```bash
k -n ${NS} get pods --show-labels
k -n ${NS} label pod -l "type in (${TA},${TB})" ${LK}=true
k -n ${NS} annotate pod -l ${LK}=true ${AK}="${AV}"
k -n ${NS} get pods -L type,${LK}
```

Repare que o ${PREPROT} já tinha `${LK}=true` antes: o passo 2 pede **todos** os Pods com
esse label, então ele também recebe a annotation.

Outras formas de seletor: `-l type=${TA}`, `-l 'type notin (db)'`, `-l '!${LK}'`, `-l type`.
