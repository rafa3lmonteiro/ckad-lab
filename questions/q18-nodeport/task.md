In Namespace `${NS}` there is a Deployment `${APP}` whose containers listen on port 80.

Create a Service `${SVC}` of type **NodePort** that exposes the Pods of this Deployment. The Service must listen on port `${PORT}` inside the cluster and be reachable from outside on node port `${NODEPORT}`.

Test the access via the node IP and write the curl command you used into `/opt/course/${NN}/curl.sh`.
