In Namespace `${NS}` create a CronJob named `${CJ}`:

- It must run on the schedule `${SCHEDULE}`.
- Each Job must run `${COMPLETIONS}` successful completions, with `${PARALLELISM}` Pod(s) running in parallel.
- A Job must be retried at most `${BACKOFF}` times and must be terminated if it runs longer than `${DEADLINE}` seconds.
- Use image `busybox:1` and container name `${CNAME}`. The container runs: `sh -c 'echo ${TOKEN}; sleep 2'`
- The Pod must run as user ID `${UID_}` and must not be allowed to run as root.
- The container must not allow privilege escalation and its root filesystem must be read-only.

Then create a Job named `${JOB}` from that CronJob (don't wait for the schedule) and write the logs of one of its Pods into `/opt/course/${NN}/job.log`.
