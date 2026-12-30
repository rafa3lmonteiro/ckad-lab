In Namespace `${NS}` there is a Deployment `${APP}` exposed by Service `${SVC}` on port 80.

Create an Ingress named `${ING}` in that Namespace:

- It must use the IngressClass that exists in the cluster.
- Requests to `http://${HOST}/` and every path below it must be routed to Service `${SVC}` on port 80.

Test it with `curl` using the hostname (it already resolves to the node) and save the response body into `/opt/course/${NN}/response.txt`.
