The Deployment `${APP}` in Namespace `${NS}` was updated several times and the current version is not working.

- Roll the Deployment back to the **most recent revision that was working**.
- Write the number of that revision (as shown in the rollout history before your rollback) into `/opt/course/${NN}/revision.txt`.

All Pods of the Deployment must be running and ready afterwards.
