# CKAD Home Lab – instruções para o Claude Code

## Contexto

Sou o Rafael. Vou refazer o exame CKAD (Kubernetes 1.37) no domingo, 27/12/2026, e é minha última tentativa.
Na primeira fiz 65% (precisava de 66%). Os temas mais fracos foram:

- Application Design and Build
- Application Deployment
- Application Environment, Configuration and Security

Quero um **simulador local parecido com o Killer Shell**, rodando nesta VM, para treinar todos os dias sem pagar por sessão.
Tempo é curto: priorize algo que funcione logo (fase 1) e depois amplie (fase 2).

## Máquina

- VM VirtualBox, Kubuntu 25.04, cerca de 6 GB de RAM. Confira os recursos reais antes de começar.
- Tenho sudo. Pode instalar o que precisar.
- Eu edito os manifestos no VS Code ou VSCodium, como no exame. Não preciso de configuração de vim.

## O que montar

### 1. Ambiente base (script idempotente `setup/install.sh`)

- **K3s** de um único node, mantendo o **Traefik** padrão (o exame usou Traefik como IngressClass) e o metrics-server (para HPA).
  Confirme que o K3s aplica NetworkPolicy; se não aplicar, ajuste para aplicar.
- kubeconfig em `~/.kube/config` para o meu usuário, `alias k=kubectl` e bash completion para `k`.
- **Helm** e **Docker** (meu usuário no grupo docker).
- **Registry local** em `localhost:5000` (container `registry:2`) e K3s configurado para conseguir puxar imagens dele (`registries.yaml`).
- Entradas em `/etc/hosts` apontando para o IP do node, para testar Ingress por nome, por exemplo `site.company.local` e `app.lab.local`.
- Se der, exponha o Traefik também por NodePort **30080**, como no simulado do Killer Shell.
- Um **repositório Helm local** com 2 ou 3 charts simples, com versões diferentes do mesmo chart, servido por HTTP no cluster ou num container, para treinar `helm repo add/update`, `search --versions`, `install --set`, `upgrade` e `uninstall`.
- Pré-baixar as imagens usadas: `busybox:1`, `nginx:1-alpine`, `httpd:2-alpine`, `bash:5`, `registry:2`, mais uma imagem com kubectl para as questões de ServiceAccount.
- Um script `setup/verify.sh` que confirme que tudo está OK.

### 2. Estrutura do simulador

```
~/ckad-lab/
  lab                 # CLI principal (bash)
  setup/              # install.sh, verify.sh
  questions/qNN-nome/
    setup.sh          # cria o estado inicial (namespace, recursos, recursos "quebrados", arquivos em /opt/course/NN)
    task.md           # enunciado, em INGLÊS, no estilo do exame
    check.sh          # correção automática: imprime PASS/FAIL por critério e a pontuação
    solution.md       # solução comentada em português (só abro depois)
    meta              # peso da questão e tema do currículo
```

Comandos do `./lab`:

- `./lab list`: lista as questões com tema e peso.
- `./lab start qNN`: limpa o que existir, roda o setup e mostra o enunciado.
- `./lab check qNN`: corrige e mostra o que faltou.
- `./lab solution qNN`: mostra a solução.
- `./lab reset qNN` / `./lab reset-all`: apaga os recursos da questão.
- `./lab exam [--count 15] [--minutes 110]`: sorteia questões, prepara todas, mostra os enunciados numerados, controla o tempo (avisos aos 30, 15 e 5 minutos) e, no fim, roda todos os checks e mostra a **nota em % ponderada pelo peso**, com aprovação em 66%.

Regras importantes:

- **Valores aleatórios a cada execução**: nomes, réplicas, portas, namespaces, chaves e valores. Isso evita que eu responda de memória.
  Guarde os valores sorteados num arquivo de estado que o `task.md` gerado e o `check.sh` usam.
- Cada questão no seu próprio namespace, para o reset ser simples.
- Arquivos que a questão pede para salvar ficam em `/opt/course/NN/`, como no exame.
- O `check.sh` confere o **estado real do cluster** (kubectl com jsonpath, curl e logs), não o texto do meu YAML.
  Onde fizer sentido, confira também se eu **não mexi** no que não devia, como o Service no canary.

### 3. Banco de questões

Fase 1 é a prioridade: faça estas primeiro e teste cada uma (start, aplicar a solução, check = 100%, reset).

**Design and Build**
1. CronJob com `schedule`, `completions`, `parallelism`, `backoffLimit` e `activeDeadlineSeconds` (o enunciado fala em "30 seconds" como prazo do Job, não como intervalo), securityContext do Pod (`runAsUser`, `runAsNonRoot`) e do container (`allowPrivilegeEscalation`, `readOnlyRootFilesystem`), nome específico do container. Disparar um Job manual a partir do CronJob e salvar os logs.
2. Sidecar nativo (initContainer com `restartPolicy: Always`) fazendo tail de um log num emptyDir compartilhado; salvar o YAML novo num caminho pedido.
3. PV (hostPath, sem storageClass) + PVC que precisa ficar **Bound** a ele (cuidado com a StorageClass padrão `local-path` do K3s) + Deployment montando o volume.
4. Docker: editar ENV no Dockerfile, build com tag do registry local, push, `docker run -d --name`, salvar logs, `docker save` e `docker load` de um `.tar.gz`.

**Deployment**
5. Canary sem Kustomize: escalar o Deployment atual (ex.: de 8 para 10), criar o canary a partir do manifesto atual com X% do tráfego, **sem alterar o Service**. O check confere que o Service ficou intacto e que os Pods do canary são endpoints.
6. Canary com Kustomize: um namespace com kustomization simples (réplicas nos Deployments) e outro com base + overlay prod (réplicas no overlay). Aplicar com `kubectl apply -k`.
7. Rollout: Deployment com várias revisões, a última quebrada (imagem com nome errado); achar a revisão boa e fazer `rollout undo --to-revision`.
8. Helm: uninstall de um release, upgrade para versão mais nova do chart, install com `--set replicaCount=N`, achar e apagar um release em `pending-install`.
9. API deprecada: manifesto de Deployment em `extensions/v1beta1` (sem `selector`) para converter em `apps/v1`, mantendo as características, e aplicar. E um HPA em `autoscaling/v2beta2` para converter em `v2`, acrescentando métrica de memória.

**Environment, Configuration and Security**
10. Deployment com 3 ou 4 variáveis de senha fixas (nomes em MAIÚSCULAS): criar a Secret com nome e chaves em minúsculas dados no enunciado e trocar para `valueFrom.secretKeyRef`, mantendo os nomes das variáveis.
11. ConfigMap consumido como env e montado como volume; annotation no ConfigMap.
12. ServiceAccount: Pod/Deployment com erro de permissão nos logs (forbidden); criar a SA, colocar no Deployment e criar a RoleBinding para uma Role de leitura **já existente**. Check com `kubectl auth can-i --as=system:serviceaccount:...`.
13. ResourceQuota + LimitRange: escalar e dobrar requests/limits; ajustar o `max` do LimitRange (por container) e a ResourceQuota (soma do namespace) para caber exatamente N Pods.

**Services and Networking** (fui bem, mas quero manter)
14. Ingress do zero com **host completo** (ex.: `site.company.local`), `path: /` Prefix, Service porta 80, usando a IngressClass existente; testar com curl na URL.
15. Ingress quebrado para consertar: erro de host no path, porta do Service errada, pathType ou classe errada (sortear qual).
16. Service sem endpoints por seletor errado (`id: xxx-deployment` vs `id: xxx-pod`).
17. NetworkPolicy já existente: ajustar os labels dos Pods do frontend (no template do Deployment) para encaixarem na política e alcançarem o database. E outra variante: criar uma policy de egress liberando só o api e o DNS (porta 53 UDP e TCP).
18. Service NodePort com porta fixa para um Deployment.

**Fase 2** (se der tempo)
19. Probes: readinessProbe apontando para a porta errada (Pods Running mas 0/1 Ready); liveness `tcpSocket` com initialDelay e period.
20. Labels e annotations em massa com seletores (`-l "type in (a,b)"`).
21. Pod com nome de container específico e um arquivo `.sh` com o comando que mostra o status.
22. `kubectl debug` com container efêmero.
23. Logs de Pods com vários containers (`-c`, `--previous`).

## Como trabalhar

1. Comece pelo `install.sh` e pelo `verify.sh`, rode e me mostre o resultado.
2. Faça as questões 1, 5, 9, 10, 12, 13 e 14 primeiro (meus pontos fracos), testando cada uma de ponta a ponta.
3. Depois complete a fase 1, depois a 2.
4. No fim, escreva um `README.md` curto em português explicando como usar o `./lab`.
5. Os enunciados (`task.md`) ficam em inglês, curtos e diretos como no exame. Não coloque dicas da solução no enunciado.
6. Não me mostre as soluções enquanto eu estiver treinando, a menos que eu peça.
