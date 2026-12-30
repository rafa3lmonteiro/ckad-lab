# shellcheck shell=bash
# Funções comuns para setup.sh e check.sh das questões.
# Variáveis exportadas pelo ./lab: LAB_ROOT QID NN QDIR STATE_FILE COURSE

export KUBECONFIG="${KUBECONFIG:-$HOME/.kube/config}"
LAB_LABEL="ckad-lab/question"
: "${COURSE:=/opt/course/${NN:-00}}"

WORDS=(mars venus pluto saturn jupiter neptune mercury orion vega sirius lyra draco
       phoenix pegasus apollo gemini atlas titan nova comet nebula quasar luna terra
       polaris andromeda cassini hubble kepler sol io europa ganymede callisto rhea
       triton oberon ariel umbriel deimos phobos ceres eris haumea makemake sedna)
APPS=(api web shop cart billing auth search payment orders users catalog report
      checkout invoice inventory notify gateway profile ledger stream)

# ------------------------------------------------------------------ aleatórios
pick() { local a=("$@"); printf '%s' "${a[RANDOM % ${#a[@]}]}"; }
rint() { printf '%s' $(( $1 + RANDOM % ($2 - $1 + 1) )); }
rstr() { LC_ALL=C tr -dc 'a-z0-9' </dev/urandom | head -c "${1:-5}"; }
rword() { pick "${WORDS[@]}"; }
rapp() { pick "${APPS[@]}"; }

# setvar NOME valor -> grava no estado e exporta
setvar() {
  local n=$1; shift
  local v="$*"
  printf '%s=%q\n' "$n" "$v" >>"$STATE_FILE"
  printf -v "$n" '%s' "$v"
  export "${n?}"
}

# new_ns VAR [prefixo] -> cria namespace com nome aleatório, rotulado com a questão
new_ns() {
  local var=$1 name tries=0
  while :; do
    name="$(rword)"
    [ $tries -gt 20 ] && name="$(rword)-$(rstr 3)"
    kubectl get ns "$name" >/dev/null 2>&1 || break
    tries=$((tries+1))
  done
  kubectl create ns "$name" >/dev/null
  kubectl label ns "$name" "$LAB_LABEL=$QID" --overwrite >/dev/null
  setvar "$var" "$name"
}

# rotula um objeto de escopo de cluster para o reset achar (pv, clusterrole...)
mark() { kubectl label "$@" "$LAB_LABEL=$QID" --overwrite >/dev/null; }

kapply() { kubectl apply -f - >/dev/null; }

course() { mkdir -p "$COURSE"; }

# docker funcionando mesmo antes de relogar no grupo docker
dk() {
  if docker info >/dev/null 2>&1; then docker "$@"
  else sg docker -c "docker $(printf '%q ' "$@")"; fi
}

node_ip() { ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src"){print $(i+1); exit}}'; }

# pod mais novo (não terminando) com o seletor dado
newest_pod() { kubectl -n "$1" get pods -l "$2" --sort-by=.metadata.creationTimestamp -o go-template='{{range .items}}{{if not .metadata.deletionTimestamp}}{{.metadata.name}}{{"\n"}}{{end}}{{end}}' 2>/dev/null | tail -1; }

# espera um deployment ficar pronto (silencioso)
wait_deploy() { kubectl -n "$1" rollout status deploy/"$2" --timeout="${3:-120s}" >/dev/null 2>&1; }

# ------------------------------------------------------------------ correção
_T=0; _P=0; _KP=0; _KEEP=0
_pass() {
  _T=$((_T+1))
  if [ $_KEEP = 1 ]; then _KP=$((_KP+1)); else _P=$((_P+1)); fi
  printf '  \033[32m[PASS]\033[0m %s\n' "$1"
}
# keep <ck|ckeq|...> ...: critério de "não mexer". Só pontua se algo da tarefa foi feito.
keep() { _KEEP=1; "$@"; _KEEP=0; }
_fail() { _T=$((_T+1)); printf '  \033[31m[FAIL]\033[0m %s%s\n' "$1" "${2:+  ($2)}"; }

# ck "descrição" comando... -> PASS se o comando retornar 0
ck() { local d=$1; shift; if "$@" >/dev/null 2>&1; then _pass "$d"; else _fail "$d"; fi; }

# ckeq "descrição" "esperado" "obtido"
ckeq() {
  if [ "$2" == "$3" ]; then _pass "$1"; else _fail "$1" "esperado '$2', encontrado '${3:-<vazio>}'"; fi
}

# ckre "descrição" regex "obtido"
ckre() {
  if [[ "$3" =~ $2 ]]; then _pass "$1"; else _fail "$1" "encontrado '${3:-<vazio>}'"; fi
}

# jp NAMESPACE RECURSO JSONPATH   (ex.: jp ns deploy/web '{.spec.replicas}')
jp() { kubectl -n "$1" get $2 -o jsonpath="$3" 2>/dev/null; }

finish() {
  if [ $_P -eq 0 ] && [ $_KP -gt 0 ]; then
    echo "  (critérios de preservação não contam quando nada da tarefa foi feito)"
    printf 'SCORE 0/%d\n' "$_T"
  else
    printf 'SCORE %d/%d\n' "$((_P+_KP))" "$_T"
  fi
}

# qty VALOR -> número normalizado (cpu em milicores, memória em bytes)
qty() {
  python3 -I - "$1" <<'PY'
import sys, re
v = sys.argv[1].strip()
if not v:
    print(""); sys.exit()
m = re.fullmatch(r'([0-9.]+)([a-zA-Z]*)', v)
if not m:
    print(v); sys.exit()
n, s = float(m.group(1)), m.group(2)
mult = {'': 1000, 'm': 1, 'k': 1e3*1000, 'M': 1e6*1000, 'G': 1e9*1000,
        'Ki': 1024*1000, 'Mi': 1024**2*1000, 'Gi': 1024**3*1000}
print(int(round(n * mult.get(s, 1))))
PY
}
# cpu e memória usam a mesma escala (x1000) para que '64Mi' == '67108864'
ckqty() {
  local a b; a=$(qty "$2"); b=$(qty "$3")
  if [ -n "$b" ] && [ "$a" == "$b" ]; then _pass "$1"; else _fail "$1" "esperado '$2', encontrado '${3:-<vazio>}'"; fi
}

# carrega o estado da questão, se existir
# shellcheck disable=SC1090
if [ -n "${STATE_FILE:-}" ] && [ -f "$STATE_FILE" ]; then set -a; . "$STATE_FILE"; set +a; fi
true
