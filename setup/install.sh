#!/usr/bin/env bash
# CKAD home lab - instalação idempotente do ambiente base.
# Rode como SEU usuário (não como root): ./setup/install.sh
# O script chama sudo quando precisa.
set -euo pipefail

LAB_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
USER_NAME="$(id -un)"
USER_HOME="$HOME"
K3S_CHANNEL="${K3S_CHANNEL:-stable}"
HELM_REPO_DIR="/opt/lab-helm-repo"
HELM_REPO_PORT=8879
REGISTRY_PORT=5000
KUBECTL_IMAGE="localhost:${REGISTRY_PORT}/kubectl:lab"
LAB_HOSTS="site.company.local app.lab.local shop.company.local api.company.local blog.company.local web.lab.local store.lab.local portal.company.local"
PULL_IMAGES="busybox:1 nginx:1-alpine httpd:2-alpine bash:5 registry:2"

log()  { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
ok()   { printf '    \033[32mOK\033[0m %s\n' "$*"; }
warn() { printf '    \033[33m!!\033[0m %s\n' "$*"; }

if [[ $EUID -eq 0 ]]; then
  echo "Rode como seu usuário normal (o script usa sudo quando precisa)." >&2
  exit 1
fi
sudo -n true || { echo "sudo sem senha necessário (ou rode num terminal)"; sudo true; }

# docker sem precisar relogar depois de entrar no grupo docker
dk() { if docker info >/dev/null 2>&1; then docker "$@"; else sudo docker "$@"; fi; }

node_ip() { ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src"){print $(i+1); exit}}'; }

# ---------------------------------------------------------------- pacotes
log "Pacotes do sistema (docker, buildx, jq, curl, bash-completion)"
PKGS="docker.io docker-buildx curl jq gettext-base bash-completion ca-certificates libnotify-bin"
missing=""
for p in $PKGS; do dpkg -s "$p" >/dev/null 2>&1 || missing="$missing $p"; done
if [[ -n "$missing" ]]; then
  sudo apt-get update -qq
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq $missing
fi
sudo systemctl enable --now docker >/dev/null 2>&1
ok "pacotes instalados"

if ! id -nG "$USER_NAME" | grep -qw docker; then
  sudo usermod -aG docker "$USER_NAME"
  warn "usuário adicionado ao grupo docker: faça logout/login (ou 'newgrp docker') depois"
else
  ok "usuário já está no grupo docker"
fi

# ---------------------------------------------------------------- registry local
log "Registry local em localhost:${REGISTRY_PORT}"
if dk ps -a --format '{{.Names}}' | grep -qx registry; then
  dk start registry >/dev/null
else
  dk run -d --restart=always --name registry -p ${REGISTRY_PORT}:5000 registry:2 >/dev/null
fi
ok "container 'registry' rodando"

# ---------------------------------------------------------------- k3s
log "K3s (canal ${K3S_CHANNEL})"
sudo mkdir -p /etc/rancher/k3s /var/lib/rancher/k3s/server/manifests

sudo tee /etc/rancher/k3s/registries.yaml >/dev/null <<EOF
mirrors:
  "localhost:${REGISTRY_PORT}":
    endpoint:
      - "http://localhost:${REGISTRY_PORT}"
EOF

sudo tee /etc/rancher/k3s/config.yaml >/dev/null <<EOF
write-kubeconfig-mode: "0644"
EOF

# Traefik padrão do K3s, também exposto por NodePort 30080/30443
sudo tee /var/lib/rancher/k3s/server/manifests/traefik-lab-config.yaml >/dev/null <<'EOF'
apiVersion: helm.cattle.io/v1
kind: HelmChartConfig
metadata:
  name: traefik
  namespace: kube-system
spec:
  valuesContent: |-
    ports:
      web:
        nodePort: 30080
      websecure:
        nodePort: 30443
EOF

if ! command -v k3s >/dev/null 2>&1; then
  curl -sfL https://get.k3s.io | sudo INSTALL_K3S_CHANNEL="$K3S_CHANNEL" sh -
else
  ok "k3s já instalado: $(k3s --version | head -1)"
  # garante que registries.yaml/config.yaml novos sejam lidos
  sudo systemctl restart k3s
fi

export KUBECONFIG="$USER_HOME/.kube/config"
mkdir -p "$USER_HOME/.kube"
for i in $(seq 1 60); do sudo test -s /etc/rancher/k3s/k3s.yaml && break; sleep 2; done
sudo cp /etc/rancher/k3s/k3s.yaml "$KUBECONFIG"
sudo chown "$USER_NAME:$USER_NAME" "$KUBECONFIG"
chmod 600 "$KUBECONFIG"

echo "    aguardando node Ready..."
for i in $(seq 1 90); do
  kubectl get nodes 2>/dev/null | grep -q ' Ready' && break; sleep 2
done
kubectl wait --for=condition=Ready node --all --timeout=180s >/dev/null
ok "node Ready: $(kubectl get nodes --no-headers | awk '{print $1, $5}')"

# ---------------------------------------------------------------- bashrc
log "kubeconfig, alias k e completion no ~/.bashrc"
BASHRC="$USER_HOME/.bashrc"
sed -i '/# >>> ckad-lab >>>/,/# <<< ckad-lab <<</d' "$BASHRC"
cat >>"$BASHRC" <<'EOF'
# >>> ckad-lab >>>
export KUBECONFIG="$HOME/.kube/config"
alias k=kubectl
if command -v kubectl >/dev/null 2>&1; then
  source <(kubectl completion bash)
  complete -o default -F __start_kubectl k
fi
command -v helm >/dev/null 2>&1 && source <(helm completion bash)
export do="--dry-run=client -o yaml"
export now="--force --grace-period 0"
# <<< ckad-lab <<<
EOF
ok "bloco ckad-lab gravado (abra um terminal novo ou 'source ~/.bashrc')"

# ---------------------------------------------------------------- helm
log "Helm"
if ! command -v helm >/dev/null 2>&1; then
  HELM_VER="$(curl -fsSL https://get.helm.sh/helm-latest-version)"
  tmp="$(mktemp -d)"
  curl -fsSL "https://get.helm.sh/helm-${HELM_VER}-linux-amd64.tar.gz" | tar -xz -C "$tmp"
  sudo install -m 0755 "$tmp/linux-amd64/helm" /usr/local/bin/helm
  rm -rf "$tmp"
fi
ok "$(helm version --short)"

# ---------------------------------------------------------------- repositório helm local
log "Repositório Helm local em http://localhost:${HELM_REPO_PORT}"
sudo mkdir -p "$HELM_REPO_DIR"
sudo chown "$USER_NAME:$USER_NAME" "$HELM_REPO_DIR"
tmp="$(mktemp -d)"
"$LAB_ROOT/setup/make-charts.sh" "$tmp"
rm -f "$HELM_REPO_DIR"/*.tgz
for c in "$tmp"/*/; do helm package "$c" -d "$HELM_REPO_DIR" >/dev/null; done
helm repo index "$HELM_REPO_DIR" --url "http://localhost:${HELM_REPO_PORT}"
rm -rf "$tmp"
if dk ps -a --format '{{.Names}}' | grep -qx helm-repo; then
  dk start helm-repo >/dev/null
else
  dk run -d --restart=always --name helm-repo -p ${HELM_REPO_PORT}:80 \
    -v "$HELM_REPO_DIR":/usr/share/nginx/html:ro nginx:1-alpine >/dev/null
fi
sleep 1
helm repo add lab "http://localhost:${HELM_REPO_PORT}" --force-update >/dev/null
helm repo update >/dev/null
ok "charts: $(ls "$HELM_REPO_DIR" | grep -c tgz) pacotes; repo 'lab' adicionado"

# ---------------------------------------------------------------- imagens
log "Pré-baixando imagens (docker e containerd do k3s)"
for img in $PULL_IMAGES; do
  dk pull -q "$img" >/dev/null && ok "docker: $img"
  sudo k3s crictl pull "docker.io/library/$img" >/dev/null && ok "k3s:    $img"
done

KVER="$(kubectl version -o json | jq -r .serverVersion.gitVersion | sed 's/+.*//')"
if ! curl -fs "http://localhost:${REGISTRY_PORT}/v2/kubectl/tags/list" | grep -q '"lab"'; then
  tmp="$(mktemp -d)"
  curl -fsSL -o "$tmp/kubectl" "https://dl.k8s.io/release/${KVER}/bin/linux/amd64/kubectl"
  chmod +x "$tmp/kubectl"
  cat >"$tmp/Dockerfile" <<'EOF'
FROM bash:5
COPY kubectl /usr/local/bin/kubectl
ENTRYPOINT []
CMD ["bash"]
EOF
  dk build -q -t "$KUBECTL_IMAGE" "$tmp" >/dev/null
  dk push -q "$KUBECTL_IMAGE" >/dev/null
  rm -rf "$tmp"
fi
sudo k3s crictl pull "$KUBECTL_IMAGE" >/dev/null && ok "k3s:    $KUBECTL_IMAGE (via registry local)"

# ---------------------------------------------------------------- /etc/hosts
log "/etc/hosts"
IP="$(node_ip)"
sudo sed -i '/# >>> ckad-lab >>>/,/# <<< ckad-lab <<</d' /etc/hosts
{
  echo "# >>> ckad-lab >>>"
  for h in $LAB_HOSTS; do echo "$IP $h"; done
  echo "# <<< ckad-lab <<<"
} | sudo tee -a /etc/hosts >/dev/null
ok "$IP -> $LAB_HOSTS"

# ---------------------------------------------------------------- /opt/course
log "/opt/course"
sudo mkdir -p /opt/course
sudo chown "$USER_NAME:$USER_NAME" /opt/course
ok "/opt/course pertence a $USER_NAME"

log "Pronto. Agora rode: ./setup/verify.sh"
