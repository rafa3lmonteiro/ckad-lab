Create a single Pod named `${POD}` with image `httpd:2-alpine` in Namespace `${NS}`. The container must be named `${CNAME}`.

Then write a command into `/opt/course/${NN}/pod-status.sh` that uses `kubectl` to output the **status phase** of that Pod (only the phase, for example `Running`).
