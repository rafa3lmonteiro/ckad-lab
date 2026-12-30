#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
new_ns NS
setvar APP "$(rapp)-$(rstr 3)"
setvar SECRET "$(pick db-credentials app-secrets backend-creds service-auth)-$(rstr 3)"
setvar REPL "$(rint 1 3)"
# 3 ou 4 variáveis
ALL=(DB_PASSWORD API_KEY REDIS_PASSWORD SMTP_PASSWORD JWT_SECRET ADMIN_TOKEN S3_SECRET_KEY)
mapfile -t SEL < <(printf '%s\n' "${ALL[@]}" | shuf | head -n "$(rint 3 4)")
setvar NVARS "${#SEL[@]}"
setvar VARS "${SEL[*]}"
i=0; ENV=""; LIST=""
for v in "${SEL[@]}"; do
  i=$((i+1))
  key=$(echo "$v" | tr 'A-Z_' 'a-z-')
  val="$(rstr 4)-$(rstr 6)"
  setvar "VAR$i" "$v"; setvar "KEY$i" "$key"; setvar "VAL$i" "$val"
  ENV="$ENV        - name: $v
          value: \"$val\"
"
  LIST="$LIST- \`$v\` → key \`$key\`
"
done
setvar KEYLIST "$LIST"
kapply <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ${APP}
  namespace: ${NS}
spec:
  replicas: ${REPL}
  selector:
    matchLabels: {app: ${APP}}
  template:
    metadata:
      labels: {app: ${APP}}
    spec:
      containers:
      - name: app
        image: busybox:1
        command: ["sh", "-c", "sleep 1d"]
        env:
        - name: LOG_LEVEL
          value: info
${ENV}
YAML
course
