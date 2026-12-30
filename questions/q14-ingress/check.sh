#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
I="ingress/$ING"
ck "Ingress $ING existe" kubectl -n "$NS" get "$I"
ckeq "ingressClassName" "traefik" "$(jp "$NS" "$I" '{.spec.ingressClassName}')"
ckeq "host" "$HOST" "$(jp "$NS" "$I" '{.spec.rules[0].host}')"
ckeq "path / com pathType Prefix" "//Prefix" "$(jp "$NS" "$I" '{.spec.rules[0].http.paths[0].path}/{.spec.rules[0].http.paths[0].pathType}')"
ckeq "backend $SVC:80" "$SVC:80" "$(jp "$NS" "$I" '{.spec.rules[0].http.paths[0].backend.service.name}:{.spec.rules[0].http.paths[0].backend.service.port.number}')"
IP=$(node_ip)
ckeq "curl http://$HOST/ responde pela Ingress" "$TOKEN" "$(curl -s -m 5 --resolve "$HOST:80:$IP" "http://$HOST/" 2>/dev/null)"
ck "http://$HOST/qualquer/coisa também chega no Service (Prefix)" bash -c "curl -s -m 5 --resolve '$HOST:80:$IP' 'http://$HOST/qualquer/coisa' | grep -q nginx"
ck "/opt/course/$NN/response.txt contém a resposta" grep -q "$TOKEN" "$COURSE/response.txt"
finish
