#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
args=(); patch="["
for i in $(seq 1 "$NVARS"); do
  v="VAR$i"; k="KEY$i"; val="VAL$i"
  args+=("--from-literal=${!k}=${!val}")
done
kubectl -n "$NS" create secret generic "$SECRET" "${args[@]}"
# substitui value por valueFrom em cada variável
kubectl -n "$NS" get deploy "$APP" -o json | python3 -c '
import json,sys,os
d=json.load(sys.stdin); n=int(os.environ["NVARS"])
m={os.environ[f"VAR{i}"]:os.environ[f"KEY{i}"] for i in range(1,n+1)}
for e in d["spec"]["template"]["spec"]["containers"][0]["env"]:
    if e["name"] in m:
        e.pop("value",None); e["valueFrom"]={"secretKeyRef":{"name":os.environ["SECRET"],"key":m[e["name"]]}}
print(json.dumps(d))' | kubectl apply -f -
wait_deploy "$NS" "$APP"
sleep 3
