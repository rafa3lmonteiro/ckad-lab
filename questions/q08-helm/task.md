Team Mercury manages its applications with Helm in Namespace `${NS}`. The Helm repository `lab` is already configured.

1. Delete the release `${REL_DEL}`.
2. Upgrade the release `${REL_UP}` to the **newest available version** of chart `lab/webapp`. Update the repository index first.
3. Install a new release `${REL_NEW}` of chart `lab/apache` with `${NREP}` replicas, setting the value `replicaCount` on the command line.
4. One release in the Namespace got stuck and was never completely installed. Find it and delete it.
