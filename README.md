# CKAD Home Lab

Simulador local no estilo Killer Shell, rodando em K3s v1.37 nesta VM.

## Primeira vez

```bash
./setup/install.sh     # idempotente; pode rodar de novo se algo quebrar
./setup/verify.sh      # tudo tem que dar PASS
```

Depois faça logout/login uma vez (para o grupo `docker` valer) ou abra um terminal novo
(para o `alias k`, a completion e os atalhos `$do` e `$now`).

## Treino por questão

```bash
./lab list             # questões, tema e peso (* = ativa)
./lab start q05        # limpa, prepara e mostra o enunciado
./lab task q05         # mostra o enunciado de novo
./lab check q05        # corrige: PASS/FAIL por critério
./lab solution q05     # solução comentada (só depois de tentar!)
./lab reset q05        # apaga tudo da questão
./lab reset-all
```

A cada `start`, nomes, namespaces, portas, réplicas e valores são sorteados de novo.
Não adianta decorar: leia o enunciado.

Os arquivos que as questões pedem ficam em `/opt/course/NN/`, como no exame.

## Simulado

```bash
./lab exam                         # 15 questões, 110 minutos
./lab exam --count 10 --minutes 70
./lab exam --topic Deployment      # só questões de um tema
```

1. O lab prepara as questões e grava os enunciados em `/opt/course/exam/questions.md`.
   Abra esse arquivo no VS Code.
2. Pressione Enter para iniciar o cronômetro. Avisos aparecem aos 30, 15 e 5 minutos.
3. Trabalhe em **outro terminal**. Para encerrar antes do tempo, digite `fim` no terminal
   do cronômetro.
4. No fim, a nota sai em %, ponderada pelo peso das questões. Aprovação: 66%.

Se fechar o terminal do cronômetro sem querer, use `./lab timer` para retomar ou
`./lab grade` para corrigir na hora. O `./lab history` mostra as notas anteriores.

## Como a correção funciona

O `check` confere o **estado real do cluster** (kubectl, curl, logs, docker), não o seu YAML.
Critérios do tipo "não altere o Service" só contam pontos se você fez alguma parte da
tarefa, então uma questão em branco vale 0.

## Ambiente

| Item                 | Onde                                                           |
|----------------------|----------------------------------------------------------------|
| Ingress (Traefik)    | `http://<host>` (porta 80) ou `http://<host>:30080`            |
| Hosts de teste       | site/shop/blog/portal/api.company.local, app/web/store.lab.local |
| Registry             | `localhost:5000`                                               |
| Repositório Helm     | `lab` → `http://localhost:8879` (charts webapp, apache, static)  |
| Imagem com kubectl   | `localhost:5000/kubectl:lab`                                   |

Observações:
- **Helm 4**: `helm ls` já mostra todos os status. O `-a` do Helm 3 não existe mais;
  use `--pending` para filtrar.
- Se o IP da VM mudar (DHCP), rode `./setup/install.sh` de novo para atualizar o `/etc/hosts`.
- `./lab selftest [qNN]` testa o próprio lab: resolve a questão sozinho e confere se dá 100%.
  **Isso aplica a solução.** Não use para treinar.
