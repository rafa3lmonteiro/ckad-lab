#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
R="localhost:5000/$IMG"
ck "Dockerfile tem ENV $ENVNAME=$ENVVAL" grep -Eq "^ENV +${ENVNAME}[= ]\"?${ENVVAL}\"?\$" "$COURSE/image/Dockerfile"
tags=$(curl -s "http://localhost:5000/v2/$IMG/tags/list")
ck "registry tem $IMG:$TAG" grep -q "\"$TAG\"" <<<"$tags"
ck "registry tem $IMG:latest" grep -q '"latest"' <<<"$tags"
ck "imagem $TAG tem $ENVNAME=$ENVVAL" bash -c "$(declare -f dk); dk image inspect '$R:$TAG' --format '{{json .Config.Env}}' | grep -q '$ENVNAME=$ENVVAL'"
ckeq "container $CNAME rodando com $R:$TAG" "true $R:$TAG" "$(dk inspect "$CNAME" --format '{{.State.Running}} {{.Config.Image}}' 2>/dev/null)"
ck "/opt/course/$NN/logs tem a saída do container" grep -q "$ENVNAME=$ENVVAL" "$COURSE/logs"
ck "$IMG.tar.gz é gzip" bash -c "file -b '$COURSE/$IMG.tar.gz' | grep -qi gzip"
ck "$IMG.tar.gz contém a imagem $IMG:$TAG" bash -c "tar -xzOf '$COURSE/$IMG.tar.gz' manifest.json | grep -q '$IMG:$TAG'"
ck "imagem legada $LEGACY carregada no docker" dk image inspect "$LEGACY"
ckeq "legacy.txt" "$LEGACY" "$(tr -d '[:space:]' < "$COURSE/legacy.txt" 2>/dev/null)"
finish
