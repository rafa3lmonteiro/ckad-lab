There is a Dockerfile in `/opt/course/${NN}/image/`. Use `docker` for this task.

1. Change the Dockerfile so that the environment variable `${ENVNAME}` is set to the hardcoded value `${ENVVAL}`.
2. Build the image and tag it as `localhost:5000/${IMG}:${TAG}` and `localhost:5000/${IMG}:latest`. Push both tags to the registry.
3. Run a container from `localhost:5000/${IMG}:${TAG}` in the background (detached) named `${CNAME}`.
4. Write the logs of that container into `/opt/course/${NN}/logs`.
5. Export the image `localhost:5000/${IMG}:${TAG}` as a **gzip compressed** archive to `/opt/course/${NN}/${IMG}.tar.gz`.
6. The file `/opt/course/${NN}/legacy.tar.gz` contains an image archive. Load it into Docker and write its image name with tag (`name:tag`) into `/opt/course/${NN}/legacy.txt`.
