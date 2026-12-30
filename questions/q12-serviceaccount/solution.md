# Solução q12: ServiceAccount

```bash
k -n ${NS} logs deploy/${APP}
# Error from server (Forbidden): pods is forbidden: User "system:serviceaccount:${NS}:default"
#   cannot list resource "pods" ...
```

O Pod precisa de **list pods**. Veja qual Role existente dá isso:

```bash
k -n ${NS} get role
k -n ${NS} describe role       # ${ROLE_OK} tem get/list/watch em pods
```

```bash
k -n ${NS} create sa ${SA}
k -n ${NS} set serviceaccount deploy ${APP} ${SA}
#   (ou k edit: spec.template.spec.serviceAccountName: ${SA})
k -n ${NS} create rolebinding ${RB} --role=${ROLE_OK} --serviceaccount=${NS}:${SA}
```

Confira:

```bash
k auth can-i list pods -n ${NS} --as=system:serviceaccount:${NS}:${SA}   # yes
k -n ${NS} rollout status deploy ${APP}
k -n ${NS} logs deploy/${APP} --tail=5
```

Lembre: o formato do `--serviceaccount` é `namespace:nome`. E `serviceAccount`
(sem Name) é o campo antigo/deprecado; use `serviceAccountName`.
