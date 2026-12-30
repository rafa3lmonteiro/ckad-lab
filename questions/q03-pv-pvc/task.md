Create a PersistentVolume named `${PV}`:

- capacity `${CAP}`, access mode `${MODE}`, `hostPath` `${HOSTPATH}`
- no StorageClass must be defined on it.

In Namespace `${NS}` create a PersistentVolumeClaim named `${PVC}`:

- it requests `${REQ}` with access mode `${MODE}`
- no StorageClass must be used. The PVC must be **bound** to the PV `${PV}`.

Finally create a Deployment `${APP}` in Namespace `${NS}` with image `httpd:2-alpine` which mounts that volume at `${MOUNT}`. Its Pod must be running.
