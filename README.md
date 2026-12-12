# kyverno-sandbox

A sandbox for trying out [Kyverno](https://kyverno.io), the Kubernetes-native policy engine,
on a local [k3d](https://k3d.io) cluster: validating, mutating and generating resources,
verifying image signatures, and testing policies as code.

This experiment was planned and built through
[GitHub issues](https://github.com/GiannisSialmas/kyverno-sandbox/issues?q=is%3Aissue),
one per step, each closed by a pull request.

## Steps

Each step adds one concept, and leaves the repo working.

<table>
  <tr><th align="center">#</th><th align="center">Phase</th><th align="center">Step</th><th align="center">Adds</th><th align="center">Issue</th><th align="center">PR</th></tr>
  <tr><td align="center">1</td><td align="center">Foundation</td><td align="center"><a href="#run-it">Run it</a></td><td align="center">a local k3d cluster with Kyverno installed via Helm</td><td align="center">–</td><td align="center">–</td></tr>
</table>

## What is Kyverno?

Kyverno is a policy engine for Kubernetes. It runs in the cluster as an admission webhook, so
it sees every resource before it's stored, and it can:

- **validate** a resource and reject it (or just report it) when it breaks a rule,
- **mutate** a resource, e.g. to fill in safe defaults,
- **generate** new resources, e.g. a NetworkPolicy for every new namespace,
- **verify images**, e.g. only admit images signed with cosign,
- **delete** matching resources on a schedule.

Policies are plain Kubernetes resources written in YAML, with the rules in
[CEL](https://kubernetes.io/docs/reference/using-api/cel/) (the same expression language as
Kubernetes' own ValidatingAdmissionPolicy). No new language like Rego to learn. Results show up
as `PolicyReport` resources, and a CLI tests the policies offline.

The [Kyverno policy library](https://github.com/kyverno/policies) (Apache-2.0) has hundreds of
ready-made policies, each with tests: Pod Security, best practices, and samples for every policy
type. Where this repo writes a policy by hand to learn how it works, the section links the
library's closest equivalent.

| | |
|---|---|
| CNCF status | **Graduated** project, graduated 2026-03-16 ([CNCF page](https://www.cncf.io/projects/kyverno/)) |
| Created by | [Nirmata](https://nirmata.com) |
| First commit | 2019-02-04 |
| License | Apache-2.0 |
| Repo | [kyverno/kyverno](https://github.com/kyverno/kyverno) (~8.4k stars) |
| Version used here | v1.20.0 (Helm chart 3.10.0, latest release as of 2026-11-28, published 2026-11-12) |
| Similar tools | OPA Gatekeeper, Kubewarden, jsPolicy, Kubernetes ValidatingAdmissionPolicy |

## Layout

- `k3d.yaml`: the local cluster (1 server, 1 agent)
- `helm/`: Helm values
  - `kyverno.yaml`: Kyverno

## Prerequisites

- Docker, [k3d](https://k3d.io), `kubectl` and `helm`.

## Run it

1. Create the cluster (this also switches `kubectl` to it):

   ```sh
   k3d cluster create --config k3d.yaml
   ```

2. Install Kyverno:

   ```sh
   helm repo add kyverno https://kyverno.github.io/kyverno/
   helm install kyverno kyverno/kyverno --version 3.10.0 \
     -n kyverno --create-namespace -f helm/kyverno.yaml --wait
   ```

3. Check that the four controllers are running:

   ```sh
   kubectl -n kyverno get deploy
   ```

   - **admission controller**: the webhook that validates and mutates resources as they arrive
   - **background controller**: generates resources and applies mutations to existing ones
   - **reports controller**: writes the `PolicyReport` resources
   - **cleanup controller**: deletes resources on a schedule

## Clean up

```sh
k3d cluster delete kyverno-sandbox
```
