# Solução q22: kubectl debug

```bash
k -n ${NS} debug ${POD} -it --image=busybox:1 --target=${CNAME} -c ${DBG} --profile=sysadmin -- sh
```

Dentro do container efêmero:

```sh
ps                                   # vê os processos do nginx (namespace compartilhado)
cat /proc/1/root${SECRETFILE}        # filesystem do container alvo via /proc/<pid>/root
```

Não interativo (dá para redirecionar direto):

```bash
k -n ${NS} debug ${POD} --image=busybox:1 --target=${CNAME} -c ${DBG} --profile=sysadmin -- sleep 1d
k -n ${NS} exec ${POD} -c ${DBG} -- ps > /opt/course/${NN}/processes.txt
k -n ${NS} exec ${POD} -c ${DBG} -- cat /proc/1/root${SECRETFILE} > /opt/course/${NN}/file.txt
```

- `--profile`: legacy | general (padrão atual, +SYS_PTRACE) | baseline | restricted |
  netadmin | sysadmin (privileged). Para ler `/proc/1/root/...` neste Ubuntu (AppArmor),
  só o sysadmin funciona.
- `--target` é o que compartilha o namespace de processos com o container alvo.
- Containers efêmeros não podem ser removidos; o Pod fica com ele até ser recriado.
- `k debug node/<nome>` e `k debug --copy-to` são outras formas (criam Pod novo).
