# Solução q04: Docker

```bash
cd /opt/course/${NN}/image
```

No Dockerfile: `ENV ${ENVNAME}=${ENVVAL}`

```bash
docker build -t localhost:5000/${IMG}:${TAG} -t localhost:5000/${IMG}:latest .
docker push localhost:5000/${IMG}:${TAG}
docker push localhost:5000/${IMG}:latest
# (ou: docker push -a localhost:5000/${IMG})

docker run -d --name ${CNAME} localhost:5000/${IMG}:${TAG}
docker logs ${CNAME} > /opt/course/${NN}/logs

docker save localhost:5000/${IMG}:${TAG} | gzip > /opt/course/${NN}/${IMG}.tar.gz

docker load -i /opt/course/${NN}/legacy.tar.gz     # "Loaded image: ${LEGACY}"
echo ${LEGACY} > /opt/course/${NN}/legacy.txt
```

- `docker load` aceita `.tar.gz` direto.
- No exame pode aparecer `podman`: os comandos são os mesmos.
- `docker save -o arquivo.tar` gera tar **sem** compressão; o enunciado pede gzip.
