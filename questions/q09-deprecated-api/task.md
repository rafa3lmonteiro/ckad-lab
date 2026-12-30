The manifests `/opt/course/${NN}/deployment-old.yaml` and `/opt/course/${NN}/hpa-old.yaml` use API versions that are no longer served by the cluster.

1. Convert the Deployment to a supported API version, keeping all of its characteristics (name, namespace, replicas, labels, rollout strategy, container spec). Save it as `/opt/course/${NN}/deployment.yaml` and create it.
2. Convert the HorizontalPodAutoscaler to API version `autoscaling/v2`. Keep its current settings and add a second metric so that it also scales on **memory** with an average utilization of `${MEM_UTIL}%`. Save it as `/opt/course/${NN}/hpa.yaml` and create it.
