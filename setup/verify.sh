#!/usr/bin/env bash
# Confere se o ambiente do CKAD lab está OK. Não precisa de sudo.
set -uo pipefail
export KUBECONFIG="${KUBECONFIG:-$HOME/.kube/config}"
NS=lab-verify
P=0; F=0
pass() { printf '  \033[32m[PASS]\033[0m %s\n' "$*"; P=$((P+1)); }
fail() { printf '  \033[31m[FAIL]\033[0m %s\n' "$*"; F=$((F+1)); }
t() { local d=$1; shift; if "$@" >/dev/null 2>&1; then pass "$d"; else fail "$d"; fi; }
dk() { if docker info >/dev/null 2>&1; then docker "$@"; else sg docker -c "docker $(printf '%q ' "$@")"; fi; }
node_ip() { ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src"){print $(i+1); exit}}'; }

echo "== Cluster"
t "serviço k3s ativo" systemctl is-active --quiet k3s
t "kubectl usa ~/.kube/config" test -r "$HOME/.kube/config"
t "node Ready" bash -c "kubectl get nodes --no-headers | grep -q ' Ready '"
echo "     versão: $(kubectl version -o json 2>/dev/null | jq -r .serverVersion.gitVersion)"
t "alias k e completion no ~/.bashrc" grep -q 'complete -o default -F __start_kubectl k' "$HOME/.bashrc"
t "CoreDNS pronto" kubectl -n kube-system rollout status deploy/coredns --timeout=60s
t "metrics-server pronto" kubectl -n kube-system rollout status deploy/metrics-server --timeout=60s
for i in $(seq 1 30); do kubectl top nodes >/dev/null 2>&1 && break; sleep 3; done
t "kubectl top nodes (métricas para HPA)" kubectl top nodes
t "Traefik pronto" kubectl -n kube-system rollout status deploy/traefik --timeout=120s
t "IngressClass traefik existe" kubectl get ingressclass traefik
t "Traefik exposto em NodePort 30080" bash -c "kubectl -n kube-system get svc traefik -o jsonpath='{.spec.ports[?(@.name==\"web\")].nodePort}' | grep -qx 30080"
t "StorageClass local-path (padrão) existe" kubectl get sc local-path

echo "== Ferramentas"
t "helm instalado" helm version --short
t "repo helm 'lab' responde" curl -fs http://localhost:8879/index.yaml
helm repo update lab >/dev/null 2>&1
t "chart lab/webapp com 3 versões" bash -c "[ \$(helm search repo lab/webapp --versions | tail -n +2 | wc -l) -ge 3 ]"
if docker info >/dev/null 2>&1; then pass "docker acessível pelo usuário (grupo docker)"
else printf '  \033[33m[WARN]\033[0m docker só via "sg docker": faça logout/login para o grupo docker valer\n'; fi
t "docker acessível (via sg docker)" dk info
t "registry localhost:5000 responde" curl -fs http://localhost:5000/v2/_catalog
t "imagem localhost:5000/kubectl:lab no registry" bash -c "curl -fs http://localhost:5000/v2/kubectl/tags/list | grep -q lab"
for i in $(seq 1 12); do
  IMGS="$(kubectl get node -o jsonpath='{.items[0].status.images[*].names}')"
  grep -q 'kubectl:lab' <<<"$IMGS" && break; sleep 5
done
for img in busybox:1 nginx:1-alpine httpd:2-alpine bash:5 registry:2 localhost:5000/kubectl:lab; do
  t "imagem no containerd do k3s: $img" grep -q "$img" <<<"$IMGS"
done
t "/opt/course gravável" test -w /opt/course

echo "== Testes funcionais (namespace $NS)"
kubectl delete ns $NS --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create ns $NS >/dev/null
kubectl -n $NS run regtest --image=localhost:5000/kubectl:lab --image-pull-policy=Always --command -- sleep 3600 >/dev/null
kubectl -n $NS create deploy web --image=nginx:1-alpine --port=80 >/dev/null
kubectl -n $NS expose deploy web --port=80 >/dev/null
kubectl -n $NS run client --image=busybox:1 --command -- sleep 3600 >/dev/null
kubectl -n $NS create ingress web --rule="site.company.local/*=web:80" >/dev/null
kubectl -n $NS wait --for=condition=Ready pod --all --timeout=120s >/dev/null 2>&1
t "k3s puxa imagem do registry local (pull Always)" bash -c "kubectl -n $NS get pod regtest -o jsonpath='{.status.phase}' | grep -qx Running"

IP="$(node_ip)"
t "/etc/hosts: site.company.local -> $IP" bash -c "getent hosts site.company.local | grep -q '^$IP '"
t "/etc/hosts: app.lab.local -> $IP" bash -c "getent hosts app.lab.local | grep -q '^$IP '"
ok80=1; ok30080=1
for i in $(seq 1 20); do
  curl -fs -m 3 http://site.company.local/ 2>/dev/null | grep -q nginx && ok80=0 && break; sleep 2
done
t "Ingress: curl http://site.company.local" test $ok80 -eq 0
for i in $(seq 1 10); do
  curl -fs -m 3 http://site.company.local:30080/ 2>/dev/null | grep -q nginx && ok30080=0 && break; sleep 2
done
t "Ingress: curl http://site.company.local:30080" test $ok30080 -eq 0

t "DNS + Service antes da NetworkPolicy" kubectl -n $NS exec client -- wget -qO- -T 3 http://web
kubectl -n $NS apply -f - >/dev/null <<'EOF'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: deny-web
spec:
  podSelector:
    matchLabels:
      app: web
  policyTypes: [Ingress]
EOF
blocked=1
for i in $(seq 1 10); do
  if ! kubectl -n $NS exec client -- wget -qO- -T 2 http://web >/dev/null 2>&1; then blocked=0; break; fi
  sleep 2
done
t "NetworkPolicy é aplicada (tráfego bloqueado)" test $blocked -eq 0

kubectl delete ns $NS --wait=false >/dev/null 2>&1

echo
if [ $F -eq 0 ]; then
  printf '\033[32mTudo OK: %d verificações passaram.\033[0m\n' "$P"
else
  printf '\033[31m%d falharam, %d passaram.\033[0m\n' "$F" "$P"
  exit 1
fi
