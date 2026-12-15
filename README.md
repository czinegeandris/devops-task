# Formlabs DevOps home assignment

This repository contains a home assignment code for DevOps applicants for Formlabs.

See all open jobs at https://careers.formlabs.com/


## Task

0. Fork this repo.
1. Create a deployable docker image for the application.
    - Feel free to switch up technologies. For example you can use `buildah` instead of Docker.
2. Create a Kubernetes deployment and service for the application.
    - Just aim for the simplest setup, no ingress deployment is needed. Feel free to use Helm.
    - You can use [Minikube](https://minikube.sigs.k8s.io/docs/start/) or [k3s](https://k3s.io/) or any other Kubernetes distribution you are familiar with.
3. Create automation to build, test and deploy the application when a change happens in git.
    - Feel free to switch up technologies. For example you can use an Ansible playbook or a Jenkins pipeline.
4. Send us the fork where you did your work.

### Notes

- Explain as much as possible in the commit message(s) and/or comments if needed. See more on commit messages [here](https://chris.beams.io/posts/git-commit/).
- It would be great if you'd also write about why you choose a certain technology if there are alternatives to consider.


## Solution

- `Dockerfile`: runs the app with gunicorn on port 8080 as a non-root user.
- `charts/helloapp/`: Helm chart with a Deployment, a Service and a `helm test` check.
- `.github/workflows/ci-cd.yaml`: GitHub Actions pipeline. Every push and pull
  request runs the unit tests, then builds the image and checks that it serves
  requests. Pushes to `master` also push the image to GHCR and deploy it to a
  kind cluster, where `helm test` checks it. The cluster only lives for the
  duration of the run.

### Run locally with kind

Requires Docker, kind, kubectl and Helm.

```sh
kind create cluster
docker build -t helloapp .
kind load docker-image helloapp
helm upgrade --install helloapp charts/helloapp --wait
helm test helloapp --logs
kubectl port-forward svc/helloapp 8080:80   # then open http://localhost:8080
```

After a rebuild, run `kind load docker-image helloapp` again and then
`kubectl rollout restart deployment/helloapp`. The tag stays `latest`, so
`helm upgrade` alone doesn't replace the running pods.

### Why these tools

- **Docker** over buildah/podman: preinstalled on GitHub's runners, and buildah
  would build the same Dockerfile, so nothing is locked in.
- **Helm** over plain manifests/Kustomize: `helm upgrade --install --wait`
  deploys idempotently with the image tag set per run, and `helm test` adds a
  post-deploy check. Kustomize would also do for an app this small.
- **kind** over minikube/k3s: it has been my go-to Kubernetes distribution for
  testing for a long time. It also starts in under a minute and the same tool
  runs locally and in CI.
- **GitHub Actions** over Jenkins/Ansible: the code is already on GitHub, so
  there is no CI server to run. Ansible would still need something to trigger
  it on a git change.

### Limitations

- The CI deployment goes to a kind cluster that is deleted after each run.
- The pinned dependencies are from 2021 and have known vulnerabilities, e.g.
  gunicorn 20.1.0 (CVE-2024-1135). They are left unchanged because the app was
  out of scope; only setuptools is capped, because gunicorn needs it to start.
  They also keep the app on Python 3.13, as Werkzeug 2.0.1 fails on 3.14.
- The app has no health endpoint, so the probes call `/`.

### For production

Left out on purpose, as the task asks for the simplest setup:

- A long-lived cluster deployed via GitOps (Argo CD or Flux), promoting the
  same SHA-tagged image through environments, with an approval before
  production.
- A PodDisruptionBudget and spreading the pods across nodes.
- Dependabot, actions pinned to commit SHAs and an image vulnerability scan
  (e.g. Trivy).
- Upgraded dependencies, a `/healthz` endpoint, metrics and alerting.

### Use of AI

AI (Claude Code) was used to complete this assignment.
