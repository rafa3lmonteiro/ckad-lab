In Namespace `${NS}` the Service `${APP}` should forward requests to the Pods of Deployment `${APP}`, but requests to it fail (you can test from Pod `tester`).

Fix the problem without changing the Deployment. Then write the response of a request to `http://${APP}.${NS}:${PORT}` made from Pod `tester` into `/opt/course/${NN}/response.html`.
