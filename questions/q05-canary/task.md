In Namespace `${NS}` the Deployment `${APP}-v1` is exposed by Service `${APP}`. Its manifest is at `/opt/course/${NN}/${APP}-v1.yaml`.

A new version should be tested as a canary:

- Create a new Deployment `${CANARY}` based on the existing manifest. It must use image `httpd:2-alpine` and its Pods must have the label `version: v2` instead of `version: v1`.
- In total there must be `${TOTAL}` Pods behind Service `${APP}`, and `${PCT}%` of the traffic must go to the canary.
- Adjust the replicas of both Deployments accordingly.
- Do not modify Service `${APP}`.
