In Namespace `${NS}`:

1. Create a ConfigMap named `${CM}` with:
   - key `${KEY}` and value `${VAL}`
   - key `${FILE}` with the content of the file `/opt/course/${NN}/${FILE}`
2. Add the annotation `${ANNK}=${ANNV}` to the ConfigMap.
3. Create a Pod named `${POD}` with image `busybox:1` running `sleep 1d`, which
   - has an environment variable `${ENVNAME}` with the value of key `${KEY}` of the ConfigMap
   - mounts the ConfigMap as a volume at `${MOUNT}`, so that the file `${MOUNT}/${FILE}` exists in the container.
