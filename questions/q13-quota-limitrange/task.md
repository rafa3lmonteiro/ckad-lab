In Namespace `${NS}` there is a Deployment `${APP}`, a LimitRange `${LR}` and a ResourceQuota `${RQ}`.

The application needs more resources:

1. **Double** the resource requests and limits (cpu and memory) of the container of Deployment `${APP}`.
2. Scale the Deployment to `${N}` replicas.
3. Change the LimitRange so that its per-container `max` is **exactly** the new container limits.
4. Change the ResourceQuota so that it allows **exactly** `${N}` Pods of this Deployment, no more (number of Pods, requests and limits).

All `${N}` Pods must be running.
