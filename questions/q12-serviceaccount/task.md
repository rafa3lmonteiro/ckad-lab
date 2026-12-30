The Deployment `${APP}` in Namespace `${NS}` is not working as expected. Check its logs.

- Create a ServiceAccount `${SA}` in Namespace `${NS}` and make the Deployment use it.
- Grant the ServiceAccount the permissions it needs by creating a RoleBinding named `${RB}`, which binds it to one of the Roles **already existing** in the Namespace. Do not create new Roles.

The Pods of `${APP}` must no longer show permission errors in their logs.
