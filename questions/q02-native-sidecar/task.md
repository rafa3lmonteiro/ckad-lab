The Deployment `${APP}` in Namespace `${NS}` writes its logs to the file `${LOGDIR}/${LOGFILE}` on a shared volume. Its manifest is at `/opt/course/${NN}/${APP}.yaml`.

Add a **native sidecar container** (an init container that keeps running for the whole lifetime of the Pod) to the Deployment:

- Name `${SIDE}`, image `busybox:1`.
- It must run `tail -f ${LOGDIR}/${LOGFILE}` so that the application logs become available via `kubectl logs ... -c ${SIDE}`.

Save the new manifest as `${OUTFILE}` and apply it. Do not change the main container.
