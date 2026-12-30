The Deployment `${APP}` in Namespace `${NS}` has passwords hardcoded as plain environment variables.

Create a Secret named `${SECRET}` in the same Namespace holding the **current values** of these variables, using the following keys:

${KEYLIST}
Then change the Deployment so that these environment variables get their values from the Secret. The variable names inside the container must stay the same. Other variables must stay unchanged.
