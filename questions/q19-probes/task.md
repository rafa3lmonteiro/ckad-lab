The Pods of Deployment `${APP}` in Namespace `${NS}` are running but never become ready.

1. Find out why and fix the readiness probe. It must keep using an HTTP GET on path `/`.
2. Add a liveness probe to the container which opens a **TCP connection** to the port the application listens on. It must start after `${DELAY}` seconds and run every `${PERIOD}` seconds.

All Pods must be ready afterwards.
