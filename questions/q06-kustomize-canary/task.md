Two applications are managed with Kustomize. In both cases add a canary Deployment **through Kustomize** and apply the changes with `kubectl apply -k`. The canary Pods must have the label `version: v2` (instead of `v1`) and use image `httpd:2-alpine`. Do not modify the Services.

**Part 1**: Deployment `${APP1}` in Namespace `${NS1}`, managed by `${DIR1}`.
Create a canary Deployment `${APP1}-canary`. In total there must be `${TOTAL1}` Pods behind Service `${APP1}`, `${PCT1}%` of them in the canary. Set the replicas in the Deployment manifests.

**Part 2**: Deployment `${APP2}` in Namespace `${NS2}`, managed by `${DIR2}` (`base` + overlay `overlays/prod`).
Add the canary Deployment `${APP2}-canary` to the **base**. For prod there must be `${TOTAL2}` Pods behind Service `${APP2}`, `${PCT2}%` of them in the canary. Set the replicas of both Deployments in the **prod overlay**. Apply the prod overlay.
