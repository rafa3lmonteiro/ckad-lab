# Solução q03: PV + PVC + Deployment

A pegadinha: o K3s tem a StorageClass **padrão** `local-path`. Um PVC sem o campo
`storageClassName` recebe a classe padrão e **não** se liga ao seu PV. É preciso
escrever `storageClassName: ""` (string vazia) no PVC.

```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: ${PV}
spec:
  capacity:
    storage: ${CAP}
  accessModes:
  - ${MODE}
  hostPath:
    path: ${HOSTPATH}
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: ${PVC}
  namespace: ${NS}
spec:
  storageClassName: ""        # essencial
  accessModes:
  - ${MODE}
  resources:
    requests:
      storage: ${REQ}
```

```bash
k -n ${NS} get pvc ${PVC}      # STATUS Bound, VOLUME ${PV}
k -n ${NS} create deploy ${APP} --image=httpd:2-alpine $do > /opt/course/${NN}/deploy.yaml
```

No Deployment:

```yaml
    spec:
      volumes:
      - name: data
        persistentVolumeClaim:
          claimName: ${PVC}
      containers:
      - name: httpd
        image: httpd:2-alpine
        volumeMounts:
        - name: data
          mountPath: ${MOUNT}
```

Se o PVC ficou `Pending` com classe `local-path`: o campo é imutável, apague e recrie o PVC.
