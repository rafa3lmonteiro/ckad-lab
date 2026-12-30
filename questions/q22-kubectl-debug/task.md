The Pod `${POD}` in Namespace `${NS}` must be inspected **without restarting it**.

Add an ephemeral debug container named `${DBG}` with image `busybox:1` to the Pod, which shares the process namespace of container `${CNAME}`. The debug container must use the `sysadmin` debugging profile.

1. Write the list of processes visible in the debug container (`ps`) into `/opt/course/${NN}/processes.txt`.
2. Container `${CNAME}` has a file `${SECRETFILE}`. Read it **through the debug container** and write its content into `/opt/course/${NN}/file.txt`.
