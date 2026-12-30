#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
cd "$COURSE/image"
sed -i "s/^ENV ${ENVNAME}=.*/ENV ${ENVNAME}=${ENVVAL}/" Dockerfile
dk build -q -t "localhost:5000/$IMG:$TAG" -t "localhost:5000/$IMG:latest" .
dk push -q "localhost:5000/$IMG:$TAG"; dk push -q "localhost:5000/$IMG:latest"
dk run -d --name "$CNAME" "localhost:5000/$IMG:$TAG"
sleep 4
dk logs "$CNAME" > "$COURSE/logs"
dk save "localhost:5000/$IMG:$TAG" | gzip > "$COURSE/$IMG.tar.gz"
dk load -i "$COURSE/legacy.tar.gz" | sed -n 's/^Loaded image: //p' > "$COURSE/legacy.txt"
