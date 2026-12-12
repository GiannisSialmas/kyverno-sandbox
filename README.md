# kyverno-sandbox

[![policies](https://github.com/GiannisSialmas/kyverno-sandbox/actions/workflows/policies.yaml/badge.svg)](https://github.com/GiannisSialmas/kyverno-sandbox/actions/workflows/policies.yaml)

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
  <tr><td align="center">2</td><td align="center" valign="middle" rowspan="5">Guardrails</td><td align="center"><a href="#validate-image-tags-and-limits">Validate</a></td><td align="center">two rules (pinned image tags, limits) in Audit mode, results in PolicyReports</td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/issues/1">#1</a></td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/pull/14">#14</a></td></tr>
  <tr><td align="center">3</td><td align="center"><a href="#see-the-reports-in-a-ui">See the reports in a UI</a></td><td align="center">Policy Reporter, a web UI for the PolicyReports</td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/issues/2">#2</a></td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/pull/15">#15</a></td></tr>
  <tr><td align="center">4</td><td align="center"><a href="#enforce">Enforce</a></td><td align="center">the same rules switched to Deny: bad pods are rejected</td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/issues/3">#3</a></td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/pull/16">#16</a></td></tr>
  <tr><td align="center">5</td><td align="center"><a href="#pod-security-baseline">Pod Security baseline</a></td><td align="center">the 12 baseline checks, from the Kyverno policy library</td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/issues/4">#4</a></td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/pull/17">#17</a></td></tr>
  <tr><td align="center">6</td><td align="center"><a href="#exceptions">Exceptions</a></td><td align="center">one workload allowed to skip one check, read-only</td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/issues/5">#5</a></td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/pull/18">#18</a></td></tr>
  <tr><td align="center">7</td><td align="center" valign="middle" rowspan="3">Changing resources</td><td align="center"><a href="#mutate-safe-defaults">Mutate</a></td><td align="center">safe security defaults, filled in when missing</td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/issues/6">#6</a></td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/pull/19">#19</a></td></tr>
  <tr><td align="center">8</td><td align="center"><a href="#record-who-created-a-resource">Record who created a resource</a></td><td align="center">the creator, written into an annotation nobody can change</td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/issues/7">#7</a></td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/pull/20">#20</a></td></tr>
  <tr><td align="center">9</td><td align="center"><a href="#generate-namespace-guardrails">Generate</a></td><td align="center">a default-deny NetworkPolicy and a quota for every new namespace</td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/issues/8">#8</a></td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/pull/21">#21</a></td></tr>
  <tr><td align="center">10</td><td align="center">Supply chain</td><td align="center"><a href="#verify-image-signatures">Verify image signatures</a></td><td align="center">only images signed with cosign may run</td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/issues/9">#9</a></td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/pull/22">#22</a></td></tr>
  <tr><td align="center">11</td><td align="center">Housekeeping</td><td align="center"><a href="#clean-up-stale-resources">Clean up stale resources</a></td><td align="center">finished Jobs and failed pods deleted on a schedule</td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/issues/10">#10</a></td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/pull/23">#23</a></td></tr>
  <tr><td align="center">12</td><td align="center" valign="middle" rowspan="3">Testing</td><td align="center"><a href="#test-the-policies-offline">Test offline</a></td><td align="center">unit tests for every policy, with <code>kyverno test</code></td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/issues/11">#11</a></td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/pull/24">#24</a></td></tr>
  <tr><td align="center">13</td><td align="center"><a href="#ci">CI</a></td><td align="center">those tests on every pull request</td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/issues/12">#12</a></td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/pull/25">#25</a></td></tr>
  <tr><td align="center">14</td><td align="center"><a href="#end-to-end-tests-with-chainsaw">End-to-end tests</a></td><td align="center">tests against a real cluster, with Chainsaw</td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/issues/13">#13</a></td><td align="center"><a href="https://github.com/GiannisSialmas/kyverno-sandbox/pull/26">#26</a></td></tr>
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

- `k3d.yaml`: the local cluster (1 server, 1 agent) and a local image registry
- `helm/`: Helm values
  - `kyverno.yaml`: Kyverno, including extra permissions for its controllers
  - `policy-reporter.yaml`: Policy Reporter, a web UI for the reports
- `policies/`: the Kyverno policies
  - `pod-security/`: the Pod Security baseline, copied from the policy library
  - `mutate/`: mutating policies
  - `generate/`: generating policies
  - `verify-images/`: image signature checks
  - `cleanup/`: scheduled cleanup
- `scripts/sign-image.sh`: pushes a signed and an unsigned test image to the local registry
- `.github/workflows/policies.yaml`: CI that runs the policy tests on every pull request
- `kyverno-test/`: offline tests for the policies, run with `kyverno test`
- `chainsaw/`: end-to-end tests against a real cluster, run with Chainsaw (config in `.chainsaw.yaml`)
- `exceptions/`: PolicyExceptions, which exempt one workload from one policy
- `examples/`: sample resources that follow or break the policies

## Prerequisites

- Docker (with buildx, included in current versions), [k3d](https://k3d.io), `kubectl` and `helm`.
- The Kyverno CLI, Chainsaw and cosign, see [Install the CLIs](#install-the-clis).

## Install the CLIs

All three are single static binaries. These steps put them in `~/.local/bin` (no root; make
sure it's on your `PATH`) and check them against the release checksums. The steps are chained
with `&&`, so if a download or the checksum check fails, nothing gets installed.

### Kyverno CLI

Tests and applies policies offline. v1.20.0:

```sh
V=v1.20.0; B=https://github.com/kyverno/kyverno/releases/download/$V
cd "$(mktemp -d)"
curl -fsSLO "$B/kyverno-cli_${V}_linux_x86_64.tar.gz" -fsSLO "$B/checksums.txt" &&
  grep " kyverno-cli_${V}_linux_x86_64.tar.gz$" checksums.txt | sha256sum -c &&
  tar -xzf kyverno-cli_${V}_linux_x86_64.tar.gz kyverno &&
  install -m 0755 kyverno ~/.local/bin/kyverno &&
  kyverno version
```

Use `linux_arm64` on ARM and `darwin_*` on macOS: every build is on the
[v1.20.0 release page](https://github.com/kyverno/kyverno/releases/tag/v1.20.0). Uninstall with
`rm ~/.local/bin/kyverno`.

### Chainsaw

Runs the end-to-end tests against the cluster. It's a separate project from the same team, with
its own releases. v0.2.15:

```sh
V=v0.2.15; B=https://github.com/kyverno/chainsaw/releases/download/$V
cd "$(mktemp -d)"
curl -fsSLO "$B/chainsaw_linux_amd64.tar.gz" -fsSLO "$B/checksums.txt" &&
  grep " chainsaw_linux_amd64.tar.gz$" checksums.txt | sha256sum -c &&
  tar -xzf chainsaw_linux_amd64.tar.gz chainsaw &&
  install -m 0755 chainsaw ~/.local/bin/chainsaw &&
  chainsaw version
```

Other builds are on the [v0.2.15 release page](https://github.com/kyverno/chainsaw/releases/tag/v0.2.15).
Uninstall with `rm ~/.local/bin/chainsaw`.

### cosign

Signs container images ([Sigstore](https://www.sigstore.dev)). Used by
[`scripts/sign-image.sh`](scripts/sign-image.sh). v3.1.4:

```sh
V=v3.1.4; B=https://github.com/sigstore/cosign/releases/download/$V
cd "$(mktemp -d)"
curl -fsSLO "$B/cosign-linux-amd64" -fsSLO "$B/cosign_checksums.txt" &&
  grep " cosign-linux-amd64$" cosign_checksums.txt | sha256sum -c &&
  install -m 0755 cosign-linux-amd64 ~/.local/bin/cosign &&
  cosign version
```

Other builds are on the [v3.1.4 release page](https://github.com/sigstore/cosign/releases/tag/v3.1.4).
Some Linux distributions ship their own `cosign` package; with `~/.local/bin` first on your
`PATH`, this pinned version wins (check with `which cosign`). Uninstall with
`rm ~/.local/bin/cosign`.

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

## Audit vs Enforce

Each policy has a `validationActions` field:

- **Audit**: the resource is allowed, and any violation is written to a `PolicyReport`.
- **Deny** (Enforce): the resource is rejected, and the user gets the policy's message.

Rolling out a new policy straight to Deny can break deploys that work today. So start in Audit,
read the reports, fix what fails, and only then switch to Deny.

## Validate: image tags and limits

Two `ValidatingPolicy` resources, each a single CEL rule. They skip the `kube-system` and
`kyverno` namespaces:

| Policy | Checks |
|---|---|
| [`disallow-latest-tag`](policies/disallow-latest-tag.yaml) | images have a pinned tag or digest: not `:latest`, and not untagged (which means `:latest`) |
| [`require-limits`](policies/require-limits.yaml) | every container sets CPU and memory limits |

The files set `validationActions: [Deny]` (see [Enforce](#enforce)). To see Audit first, apply
them and switch them to Audit, then create the three example pods. `pod-good` follows both
rules, and each other one breaks exactly one:

```sh
POLICIES="-f policies/disallow-latest-tag.yaml -f policies/require-limits.yaml"
kubectl apply $POLICIES
for p in disallow-latest-tag require-limits; do
  kubectl patch validatingpolicy $p --type merge -p '{"spec":{"validationActions":["Audit"]}}'
done
kubectl create namespace demo
kubectl apply -f examples/pod-good.yaml -f examples/pod-latest-tag.yaml \
  -f examples/pod-no-limits.yaml   # all three are created
```

After a few seconds (up to about a minute), the reports controller writes one `PolicyReport` per
resource:

```sh
kubectl get policyreports -n demo -o wide
```

```text
NAME          KIND   NAME         PASS   FAIL   WARN   ERROR   SKIP
3f1c9a2e-...  Pod    good         2      0      0      0       0
8b07d4c1-...  Pod    latest-tag   1      1      0      0       0
c52e6f90-...  Pod    no-limits    1      1      0      0       0
```

The first NAME is the report's own name, which is the resource's UID. The second is the
resource's name. To see what failed, and why:

```sh
kubectl get policyreports -n demo -o json | jq -r '.items[] | .scope.name as $n
  | .results[] | select(.result == "fail") | "\($n): \(.policy) - \(.message)"'
```

```text
latest-tag: disallow-latest-tag - Images must not use the ':latest' tag.
no-limits: require-limits - Every container must set CPU and memory limits.
```

Reports cover resources that already exist too. A background scan checks them again from time
to time, so turning on a new Audit policy shows you what it *would* block.

The policy library's versions: [`disallow-latest-tag`](https://github.com/kyverno/policies/tree/39ad3ce/best-practices-vpol/disallow-latest-tag)
and [`require-pod-requests-limits`](https://github.com/kyverno/policies/tree/39ad3ce/best-practices-vpol/require-pod-requests-limits).

## See the reports in a UI

`kubectl get policyreports` and `jq` work, but they get tedious. [Policy
Reporter](https://github.com/kyverno/policy-reporter), from the Kyverno team, is a web UI for
the same PolicyReports: results per namespace, policy and resource, with filters.
[`helm/policy-reporter.yaml`](helm/policy-reporter.yaml) turns on the UI and the Kyverno
plugin, which adds each policy's description and details.

```sh
helm repo add policy-reporter https://kyverno.github.io/policy-reporter
helm install policy-reporter policy-reporter/policy-reporter --version 3.11.2 \
  -n policy-reporter --create-namespace -f helm/policy-reporter.yaml --wait
kubectl port-forward -n policy-reporter svc/policy-reporter-ui 8082:8080
```

Then open <http://localhost:8082>. With the pods from the Audit demo, the `demo` namespace shows
the two failures, each with its policy, resource and message.

Things to know:

- **The chart's pods follow the same rules.** Out of the box they have no resource limits, so
  Kyverno would reject them once the policies enforce. The values file adds them, instead of
  exempting the namespace: platform tools get no special treatment.
- **Metrics and notifications are off.** Policy Reporter can export the results as Prometheus
  gauges (`policy_report_result`, `cluster_policy_report_result`), and send them to Slack, Teams
  and others. This cluster has no Prometheus, so the UI is enough here.

## Enforce

Once the reports look right, switch to Deny, as the files say:

```sh
kubectl apply $POLICIES                        # back to validationActions: [Deny]
kubectl get pods -n demo                       # the two bad pods are still running
```

**Deny only applies to new or changed resources.** The pods from the Audit demo keep running,
and their reports keep showing the failures, so you know what to fix. Re-create them, and
they're rejected:

```sh
kubectl delete pod -n demo latest-tag no-limits
kubectl apply -f examples/pod-latest-tag.yaml   # rejected
```

```text
Error from server: error when creating "examples/pod-latest-tag.yaml": admission webhook
"vpol.validate.kyverno.svc-fail" denied the request: Policy disallow-latest-tag failed:
Images must not use the ':latest' tag.
```

A resource that breaks several policies gets all the messages at once.

**Rules on pods also cover Deployments, Jobs and the rest.** Kyverno generates matching rules
for pod controllers ("autogen"), so a bad Deployment is rejected straight away, instead of
creating a ReplicaSet that then fails to make pods:

```sh
kubectl create deployment web -n demo --image=nginx:latest   # rejected, 2 messages
```

## Pod Security baseline

**Who defines it?** The [Pod Security Standards](https://kubernetes.io/docs/concepts/security/pod-security-standards/)
are an official part of Kubernetes, maintained by its security group (SIG Auth). They define
three levels: **privileged** (no restrictions), **baseline** (blocks the known ways for a container
to break out to the node) and **restricted** (also enforces hardening best practices). Kyverno
doesn't define them: the Kyverno policy library implements them as ready-made policies, and so
does Kubernetes' own Pod Security Admission (see the end of this section).

Rather than writing those checks by hand, [`policies/pod-security/`](policies/pod-security/)
uses the [policy library's baseline set](https://github.com/kyverno/policies/tree/39ad3ce/pod-security-vpol/baseline): all 12 checks, one
policy per check.

| Policy | Rejects |
|---|---|
| [`disallow-privileged-containers`](policies/pod-security/disallow-privileged-containers.yaml) | `privileged: true` |
| [`disallow-host-namespaces`](policies/pod-security/disallow-host-namespaces.yaml) | `hostNetwork`, `hostPID` or `hostIPC` |
| [`disallow-host-path`](policies/pod-security/disallow-host-path.yaml) | `hostPath` volumes |
| [`disallow-host-ports`](policies/pod-security/disallow-host-ports.yaml) | `hostPort` |
| [`disallow-host-probes`](policies/pod-security/disallow-host-probes.yaml) | probes and lifecycle hooks that set a `host`, e.g. to reach a metadata endpoint |
| [`disallow-host-process`](policies/pod-security/disallow-host-process.yaml) | Windows HostProcess containers |
| [`disallow-capabilities`](policies/pod-security/disallow-capabilities.yaml) | added capabilities outside the baseline list (e.g. `NET_ADMIN`, `SYS_ADMIN`) |
| [`disallow-proc-mount`](policies/pod-security/disallow-proc-mount.yaml) | an unmasked `/proc` mount |
| [`disallow-selinux`](policies/pod-security/disallow-selinux.yaml) | any `seLinuxOptions` |
| [`restrict-apparmor-profiles`](policies/pod-security/restrict-apparmor-profiles.yaml) | AppArmor profiles other than the runtime default or a local one |
| [`restrict-seccomp`](policies/pod-security/restrict-seccomp.yaml) | seccomp `Unconfined` |
| [`restrict-sysctls`](policies/pod-security/restrict-sysctls.yaml) | sysctls outside the safe set |

The files are copies, pinned to one library commit, with two changes, both marked in the files:
`Deny` instead of the library's `Audit`, and the `kube-system` and `kyverno` namespaces left
alone. Copies keep the offline tests and CI reproducible. To update, copy the files again from a
newer commit, and re-apply the two changes.

```sh
kubectl apply -R -f policies/
kubectl apply -f examples/pod-security/   # all five are rejected, each by one policy
```

The library's policies match Deployments, Jobs and the other controllers directly, instead of
relying on autogen. They also read `exceptions.allowedValues`, so an exception can allow a
specific value (e.g. one `hostPath` path) instead of skipping the whole check.

**Why one policy per check?** A `PolicyException` exempts a workload from a whole policy. Small
policies let you exempt one workload from one check, e.g. only from `disallow-host-path`.

**How the library's policies differ from ours:**

- **No autogen needed.** A policy written for pods only sees Pod objects. Our own policies rely
  on Kyverno's *autogen*, which quietly adds matching rules for Deployments, Jobs and the other
  controllers. The library's policies list those kinds themselves, and find the pod spec inside
  each one. The result is the same: a bad Deployment is rejected before it creates any pod.
- **Finer exceptions.** Each check also accepts values that an exception lists in
  `exceptions.allowedValues`. Instead of skipping `disallow-host-path` completely, an exception
  could allow just one path, e.g. `/var/log`, and the check still runs for everything else.

**`kubectl debug` can't get around them.** `kubectl debug` adds a temporary container to a pod
that's already running. It doesn't update the pod the normal way: it writes to a separate part
of the pod's API, the `pods/ephemeralcontainers` subresource. A policy that only matches `pods`
never sees that request, so `kubectl debug --profile=sysadmin` could add a privileged container
to a pod that passed every check. The library's policies match that subresource too:

```sh
kubectl debug -it -n demo good --image=busybox:1.37 --profile=general -- sh    # rejected: adds SYS_PTRACE
kubectl debug -it -n demo good --image=busybox:1.37 --profile=baseline \
  --custom=examples/kubectl-debug/nonroot.yaml -- sh                         # allowed
```

`--profile` is a kubectl feature: kubectl fills in the debug container's `securityContext` on
your machine, and Kyverno only sees the result. `--custom` merges in a partial container spec;
here it runs the container as `nobody`, because [Mutate](#mutate-safe-defaults) makes pods non-root.

**One more permission, for the reports.** Kyverno has separate controllers: the admission
controller allows or rejects requests, and the reports controller writes the PolicyReports.
Before it reports on a policy, the reports controller checks that it's allowed to read
everything the policy matches. By default it may read pods, but not `pods/ephemeralcontainers`.
So it marks these policies `READY false` ("missing permissions ... pods/ephemeralcontainers") and
leaves them out of the reports, while the admission controller still enforces them. That's easy
to miss. [`helm/kyverno.yaml`](helm/kyverno.yaml) grants the read access, under
`reportsController.rbac.clusterRole.extraResources`. Because it's part of the Helm install, the
permission exists before any policy does. That matters: Kyverno only checks permissions again
when a policy changes.

**Kyverno or Pod Security Admission?** Kubernetes has a built-in admission controller for the
same standards, stable since v1.25 and on by default. You turn it on per namespace with a label,
e.g. `pod-security.kubernetes.io/enforce=baseline`, so it's the simplest option. Its modes are
`enforce` (reject), `warn` (show the user a warning) and `audit` (note the violation in the API
server's audit log). Compared with Kyverno:

- **Checks:** you choose a level per namespace, not individual checks.
- **Exemptions:** only by user, RuntimeClass or whole namespace, set in the API server's
  configuration file, and an exempted request skips every check. Kyverno exempts one workload
  from one check, with conditions and an end date.
- **Existing pods:** setting the label lists the pods that already break it as warnings
  (`kubectl label --dry-run=server` previews this), but nothing keeps an ongoing record.
  Kyverno's background scans keep the PolicyReports up to date.
- **Messages:** fixed. Kyverno's come from each policy.

## Exceptions

Some workloads really need what a policy blocks. A log collector, for example, has to read the
node's `/var/log` through a `hostPath` volume. Loosening `disallow-host-path` for everyone
would be the wrong fix. A `PolicyException` exempts **one workload from one policy**, and it
is a resource of its own, so it can be reviewed, audited and given an end date.

[`exceptions/log-collector-host-path.yaml`](exceptions/log-collector-host-path.yaml):

- `policyRefs`: which policy it skips (`disallow-host-path`, and nothing else).
- `matchConditions`: which resources it covers (the pod `log-collector` in `demo`).
- `validations`: a compensating control. It's only granted if every `hostPath` mount is
  read-only.
- `properties` and `expiresAt`: why it exists, who owns it, and when to review it.

Exceptions are off by default. [`helm/kyverno.yaml`](helm/kyverno.yaml) turns
them on, but only reads them from the `policy-exceptions` namespace. Who can create an
exception then comes down to who can write to that namespace (RBAC), e.g. only the platform team.

```sh
helm upgrade kyverno kyverno/kyverno --version 3.10.0 -n kyverno -f helm/kyverno.yaml --wait
kubectl create namespace policy-exceptions
kubectl apply -f exceptions/
kubectl apply -f examples/pod-log-collector.yaml   # allowed
```

What it does *not* allow:

| Change to `examples/pod-log-collector.yaml` | Result |
|---|---|
| none | allowed |
| a different pod name | rejected by `disallow-host-path`: not covered by the exception |
| `readOnly: false` | rejected: "The log collector may only mount hostPath volumes read-only." |
| `image: busybox:latest` | rejected by `disallow-latest-tag`: every other policy still applies |

The exception is visible in the reports, as a `skip` instead of a `pass`:

```sh
kubectl get policyreports -n demo -o wide
```

```text
NAME          KIND   NAME            PASS   FAIL   WARN   ERROR   SKIP
f0d0dee9-...  Pod    log-collector   7      0      0      0       1
```

```text
disallow-host-path skip rule is skipped due to policy exception: policy-exceptions/log-collector-host-path
```

**Why not just edit the policy?** A condition like `object.metadata.name != 'log-collector'`
inside the policy hides the exemption in a CEL expression. Nobody reviews it, it never expires,
and the reports show a plain `pass`. An exception keeps the policy the same for everyone and
makes every exemption explicit.

## Mutate: safe defaults

Validation tells people what's wrong. Mutation fixes it for them: a `MutatingPolicy` changes
the resource on its way in, before validation runs, whoever sends it.

[`add-default-security-context`](policies/mutate/add-default-security-context.yaml) adds, when
they aren't set, `runAsNonRoot: true` on the pod and `allowPrivilegeEscalation: false` on each
container. It uses `ApplyConfiguration` (the same merge as `kubectl apply --server-side`), and
only touches what's missing. A value the pod sets itself is never overwritten.

```sh
kubectl apply -R -f policies/
kubectl delete pod good -n demo                # it was created before this policy existed
kubectl apply -f examples/pod-good.yaml
kubectl get pod good -n demo -o json \
  | jq -c '{pod: .spec.securityContext, container: .spec.containers[0].securityContext}'
```

```text
{"pod":{"runAsNonRoot":true},"container":{"allowPrivilegeEscalation":false}}
```

Things to know:

- **Safe defaults can break images.** The examples use `nginxinc/nginx-unprivileged`, because
  the plain `nginx` image runs as root. With `runAsNonRoot: true` the pod is admitted, but the
  container never starts:

  ```text
  CreateContainerConfigError: container has runAsNonRoot and image will run as root
  ```

  That's also why the log collector (busybox) sets `runAsUser: 65534`.
- **Autogen is off for this policy.** In v1.20 the Deployment copies that autogen makes of an
  `ApplyConfiguration` mutation fail to compile, and the webhook then rejects *every*
  Deployment. With autogen off, pods that a Deployment creates are still mutated when they're
  created, so the security defaults apply everywhere.
- **Privileged containers are left alone.** Kubernetes rejects `privileged: true` combined with
  `allowPrivilegeEscalation: false` as invalid. Adding it would get a privileged pod rejected by
  the API server with a confusing error, before `disallow-privileged-containers` can reject it
  with a clear one.

The policy library's version of the security defaults:
[`add-default-securitycontext`](https://github.com/kyverno/policies/tree/39ad3ce/other-mpol/add-default-securitycontext).

## Record who created a resource

Kubernetes doesn't store who created a resource, except in the API server's audit log (if that's
turned on). But every admission request carries the caller's identity, so Kyverno can write it
onto the resource. Two policies work together:

| Policy | Does |
|---|---|
| [`add-created-by`](policies/mutate/add-created-by.yaml) (mutate) | on CREATE, sets the annotation `kyverno-sandbox/created-by` to the requesting user (`request.userInfo.username`) |
| [`protect-created-by`](policies/protect-created-by.yaml) (validate) | on UPDATE, rejects any change to that annotation: adding, changing or removing it |

The mutation alone isn't enough: it only runs on CREATE, so anyone allowed to update the
resource could rewrite or delete the record a second later. The validating policy makes it
tamper-proof. It rejects the change, with a clear message, instead of silently putting the old
value back.

```sh
kubectl apply -R -f policies/
kubectl apply -f examples/deployment-created-by.yaml   # its manifest claims "someone-else"
kubectl get deployment created-by -n demo -o jsonpath='{.metadata.annotations.kyverno-sandbox/created-by}'
```

```text
system:admin
```

That's k3d's admin user (`kubectl auth whoami` shows it). Then try to change the record:

```sh
kubectl annotate deployment created-by -n demo kyverno-sandbox/created-by=mallory --overwrite   # rejected
kubectl annotate deployment created-by -n demo kyverno-sandbox/created-by-                     # rejected
kubectl scale deployment created-by -n demo --replicas=2                                        # fine
```

Re-applying the example is rejected too: its manifest still says `someone-else`, and applying it
would change the annotation.

Design choices:

- **An annotation, not a label.** Label values can't contain `:` or `@`, and real usernames do:
  `system:admin`, `alice@example.com`, `system:serviceaccount:<namespace>:<name>`.
- **Only resources people create directly** (Deployments, StatefulSets, DaemonSets, Jobs,
  CronJobs, Services, ConfigMaps). Pods are created by controllers, so a pod would show e.g.
  the ReplicaSet controller, not a person.
- **With GitOps it records the tool.** If Argo CD or Flux applies everything, the annotation
  names their service account. The person is then in the git history.

The CLI test ([`kyverno-test/created-by`](kyverno-test/created-by/kyverno-test.yaml)) sets the user with a
`UserInfo` file, since there's no real user offline. The UPDATE check needs an old and a new
object, so the Chainsaw test ([`chainsaw/created-by`](chainsaw/created-by/chainsaw-test.yaml)) covers it.

## Generate: namespace guardrails

A `GeneratingPolicy` creates resources when a trigger resource appears.
[`namespace-guardrails`](policies/generate/namespace-guardrails.yaml) triggers on every new
namespace (except system ones), and creates:

- `default-deny`: a NetworkPolicy that blocks all traffic in and out of the namespace's pods,
  until the team adds NetworkPolicies that allow what they need.
- `default-quota`: a ResourceQuota of 10 pods, 2 CPUs and 2Gi of memory (counted from limits).

```sh
kubectl apply -R -f policies/
kubectl create namespace team-a
kubectl get networkpolicy,resourcequota -n team-a
```

```text
NAME                                           POD-SELECTOR   AGE
networkpolicy.networking.k8s.io/default-deny   <none>         6s

NAME                          REQUEST      LIMIT
resourcequota/default-quota   pods: 0/10   limits.cpu: 0/2, limits.memory: 0/2Gi
```

Generated resources carry labels that point back to the policy and the namespace that
triggered them (`generate.kyverno.io/policy-name`, `generate.kyverno.io/trigger-name`, ...).

**Synchronize** is on, so the generated resources stay as defined:

```sh
kubectl delete networkpolicy default-deny -n team-a    # comes back within seconds
kubectl patch resourcequota default-quota -n team-a --type merge -p '{"spec":{"hard":{"pods":"100"}}}'
kubectl get resourcequota default-quota -n team-a -o jsonpath='{.spec.hard.pods}'   # back to 10
```

To see the NetworkPolicy work, run the good pod in `team-a` and call it from `demo`:

```sh
sed 's/namespace: demo/namespace: team-a/' examples/pod-good.yaml | kubectl apply -f -
IP=$(kubectl get pod good -n team-a -o jsonpath='{.status.podIP}')
kubectl exec -n demo good -c web -- curl -s -m 3 http://$IP:8080   # fails: blocked
```

Notes:

- **Only new namespaces.** `generateExisting` is off, so `demo` gets nothing. Turn it on to
  backfill the namespaces that already exist.
- **Kyverno needs permission** to create what it generates. Its background controller already
  may create NetworkPolicies and ResourceQuotas. Other kinds need extra permissions, under
  `backgroundController.rbac.clusterRole.extraResources` in the Helm values.
- **Generate vs mutate:** mutation changes the resource being admitted; generation creates
  *other* resources, and keeps them in sync afterwards.

The policy library's versions: [`add-network-policy`](https://github.com/kyverno/policies/tree/39ad3ce/best-practices-gpol/add-network-policy)
and [`add-ns-quota`](https://github.com/kyverno/policies/tree/39ad3ce/best-practices-gpol/add-ns-quota).

## Verify image signatures

Policies so far check how a pod is configured, not whether its image can be trusted. An
`ImageValidatingPolicy` checks an image's [cosign](https://docs.sigstore.dev/cosign/) signature
before the pod is admitted. Kyverno fetches the signature from the registry itself.

The k3d config creates a local registry, reachable from the host as `localhost:5112`, and inside
the cluster as `kyverno-sandbox-registry.localhost:5000`. [`scripts/sign-image.sh`](scripts/sign-image.sh):

1. creates a cosign key pair in `.cosign/` the first time (git-ignored: the private key never leaves your machine),
   and writes the public key into the policy,
2. copies two test images into the registry. Both are nginx web servers, and what they serve
   doesn't matter, only whether they're signed. They're stored under the neutral name `web`:

   | In the registry | Copied from |
   |---|---|
   | `web:signed` | `nginxinc/nginx-unprivileged:1.27` |
   | `web:unsigned` | `nginxinc/nginx-unprivileged:1.27-alpine` |

   They're two *different* images on purpose: a signature belongs to an image's digest, so the
   same image under a second tag would count as signed too. The copy uses
   `docker buildx imagetools create`, which goes registry to registry and keeps the digest.
3. signs `web:signed` by digest.

The script uses the host name (`localhost:5112`), and the cluster the other one, but it's the
same registry. A signature is stored next to the image, keyed by its digest, so Kyverno finds it
whatever name the image was signed under.

[`policies/verify-images/require-signed-images.yaml`](policies/verify-images/require-signed-images.yaml)
checks every image from the local registry (`matchImageReferences`) against the public key.
Images from anywhere else are ignored.

```sh
scripts/sign-image.sh                      # also writes your public key into the policy
kubectl apply -f policies/verify-images/
```

Then run the good pod with each image:

```sh
for tag in signed unsigned; do
  sed "s|nginxinc/nginx-unprivileged:1.27 .*|kyverno-sandbox-registry.localhost:5000/web:$tag|; s/name: good/name: $tag/" \
    examples/pod-good.yaml | kubectl apply -f -
done
```

```text
pod/signed created
Error from server: ... Policy require-signed-images failed: Images from the local registry must
be signed with the sandbox cosign key.; ... failed to verify cosign signatures: no signatures found
```

Things to know:

- **Signatures belong to a digest, not a tag.** Copy the signed image under a new tag, and the
  new tag counts as signed too.
- **Kyverno pins the image.** The admitted pod runs `web:signed@sha256:...`, the exact digest
  that was verified (`mutateDigest`, on by default). Moving the `signed` tag to other content
  later doesn't change what this pod runs.
- **Sandbox shortcuts.** The key has no password, and nothing goes to the public Sigstore
  services (an empty signing config when signing, `insecureIgnoreTlog` in the policy). In
  production you'd usually sign **keyless** in CI, where cosign uses the CI job's OIDC
  identity, and the policy checks *who* signed (`keyless.identities`) instead of holding a key.

The policy library's versions use keyless signing:
[`verify-cosign-keyless`](https://github.com/kyverno/policies/tree/39ad3ce/other-ivpol/verify-cosign-keyless), and
[`verify-notary-signatures`](https://github.com/kyverno/policies/tree/39ad3ce/other-ivpol/verify-notary-signatures) for Notary instead of cosign.

## Clean up stale resources

Policies can also keep a cluster tidy. A `DeletingPolicy` runs on a cron schedule, and deletes
the resources that match its conditions. Both policies here check every minute, but only in
namespaces with the label `cleanup: enabled`:

| Policy | Deletes |
|---|---|
| [`delete-finished-jobs`](policies/cleanup/delete-finished-jobs.yaml) | Jobs that succeeded or failed more than 5 minutes ago (and their pods) |
| [`delete-failed-pods`](policies/cleanup/delete-failed-pods.yaml) | pods in phase `Failed` whose containers ended more than 5 minutes ago |

The times are short so you can watch it work. A real cluster would use hours or days.

The cleanup controller can't delete anything by default.
[`helm/kyverno.yaml`](helm/kyverno.yaml) lets it delete pods and Jobs, under
`cleanupController.rbac.clusterRole.extraResources`. The chart adds these rules to the
controller's own ClusterRole. Without them, the policies run, but nothing gets deleted.

```sh
kubectl apply -f policies/cleanup/
kubectl apply -f examples/cleanup.yaml   # namespace scratch (opted in), a Job that finishes, a pod that fails
kubectl get job,pod -n scratch -w        # about 5-6 minutes after they end, both are gone
```

To check when a policy last ran:

```sh
kubectl get deletingpolicy -o custom-columns=NAME:.metadata.name,SCHEDULE:.spec.schedule,LAST:.status.lastExecutionTime
```

Notes:

- **Opt-in by label.** A cleanup policy deletes things, so it only acts where a namespace asks
  for it. Try the same Job and pod in `demo`: they stay.
- **Jobs can clean up after themselves** with `ttlSecondsAfterFinished`. That's the first
  choice. The policy catches the Jobs that don't set it, without having to change every
  manifest.
- **Conditions are CEL too.** `time.now()` minus a timestamp from the resource's status gives
  its age, compared with `duration('5m')`.

The policy library has more [`DeletingPolicy` examples](https://github.com/kyverno/policies/tree/39ad3ce/cleanup-dpol), e.g. deleting bare
pods or empty ReplicaSets.

## Test the policies offline

Applying manifests to a cluster is a slow way to check a policy. `kyverno test` runs the
policies against sample resources on your machine, compares the results with what each test
expects, and exits with an error when one differs. No cluster needed.

Each folder in [`kyverno-test/`](kyverno-test/) has a `kyverno-test.yaml`: which policies, which resources,
and the expected result per policy and resource. Most of them reuse the files in `examples/`.

| Test | Checks |
|---|---|
| [`validate`](kyverno-test/validate/kyverno-test.yaml) | each bad example fails exactly its own policy; the good pod passes both |
| [`pod-security`](kyverno-test/pod-security/kyverno-test.yaml) | the same for the 12 baseline checks: the good pod passes all of them |
| [`exceptions`](kyverno-test/exceptions/kyverno-test.yaml) | the log collector is skipped, but not under another name or with a writable mount |
| [`mutate`](kyverno-test/mutate/kyverno-test.yaml) | the pod after mutation (`patchedResources`), that a pod's own values are kept, and that privileged containers are skipped |
| [`created-by`](kyverno-test/created-by/kyverno-test.yaml) | the requesting user replaces a fake `created-by` value (`UserInfo` stands in for the user) |
| [`generate`](kyverno-test/generate/kyverno-test.yaml) | the NetworkPolicy and ResourceQuota made for a new namespace (`generatedResource`) |

```sh
kyverno test kyverno-test/
```

```text
Test Summary: 88 tests passed and 0 tests failed
```

It really doesn't need a cluster: `KUBECONFIG=/dev/null kyverno test kyverno-test/` gives the same result.
Add `--detailed-results` to see every check, or `--fail-only` for just the failures.

Image signatures aren't tested here. The CLI would have to fetch the signatures from the local
registry, whose name only resolves inside the k3d network, so the Chainsaw `signed-images` test
(below) covers them in the cluster instead.

To add a test case: put the resource in `examples/` (or next to the test), list it under
`resources:`, and add the expected `result` (`pass`, `fail` or `skip`) under `results:`.

## CI

[`.github/workflows/policies.yaml`](.github/workflows/policies.yaml) runs on every pull request
and every push to `main`, so a broken policy can't be merged. The `test` job takes seconds:

1. **`kyverno test kyverno-test/`**: every test from the section above. Fails if any result differs.
2. **`kyverno apply policies/`** on the examples that should be accepted (`pod-good`, and
   `pod-log-collector` with its exception). Fails on any violation.
   In a real repo, this step would point at the app's manifests, so a manifest that the
   cluster would reject fails in the pull request, not at deploy time.

The `e2e` job takes about 8 minutes. It creates the k3d cluster, installs Kyverno, signs the
test images (with a fresh key each run, which `scripts/sign-image.sh` writes into the policy),
applies everything, and runs the Chainsaw tests (see the next section).

CI installs the same Kyverno CLI and Chainsaw versions as the README, so a test that passes
locally passes in CI. Everything is pinned: the Kyverno CLI, Chainsaw and k3d by checksum, and
`actions/checkout` by commit SHA. A moved tag can't change what runs.

## End-to-end tests with Chainsaw

`kyverno test` checks each policy on its own, offline. It can't see what only happens in a
cluster: the webhooks running mutation before validation, autogen on Deployments, generated
resources kept in sync, signatures checked against a registry, or a policy that runs on a
schedule. [Chainsaw](https://kyverno.github.io/chainsaw/), Kyverno's end-to-end testing tool,
covers that. Each test applies resources to a real cluster, then **asserts** what the cluster
should contain, or expects an **error**.

| Test | Checks |
|---|---|
| [`deployment-admitted`](chainsaw/deployment-admitted/chainsaw-test.yaml) | a good Deployment is admitted, and its pods run with the mutated securityContext |
| [`deployment-rejected`](chainsaw/deployment-rejected/chainsaw-test.yaml) | a Deployment with `nginx:latest` is rejected by `disallow-latest-tag` (autogen) |
| [`namespace-guardrails`](chainsaw/namespace-guardrails/chainsaw-test.yaml) | a new namespace gets its NetworkPolicy and quota, and a deleted NetworkPolicy comes back |
| [`signed-images`](chainsaw/signed-images/chainsaw-test.yaml) | the signed image runs, and the unsigned one is rejected |
| [`created-by`](chainsaw/created-by/chainsaw-test.yaml) | the real user replaces a fake value on create, and changing it afterwards is rejected |
| [`cleanup`](chainsaw/cleanup/chainsaw-test.yaml) | a finished Job is deleted by `delete-finished-jobs` (takes ~6 minutes) |

Each test runs in a fresh namespace, which Chainsaw deletes afterwards.
[`.chainsaw.yaml`](.chainsaw.yaml) runs the tests in parallel. They need the cluster from "Run it", with the exceptions and policies applied,
and `scripts/sign-image.sh` done. Chainsaw uses your current kubeconfig context:

```sh
chainsaw test chainsaw/ --config .chainsaw.yaml
```

```text
--- PASS: chainsaw/deployment-rejected (16.90s)
--- PASS: chainsaw/deployment-admitted (18.24s)
--- PASS: chainsaw/signed-images (20.49s)
--- PASS: chainsaw/namespace-guardrails (26.02s)
--- PASS: chainsaw/created-by (11.78s)
--- PASS: chainsaw/cleanup (374.56s)
```

Use `chainsaw/<name>` instead of `chainsaw/` to run just one test.

Unit tests vs end-to-end tests: `kyverno test` is fast and needs nothing, so it covers every
policy and case. Chainsaw is slow and needs a cluster, so it covers the few things that only
a cluster can show.

## Clean up

```sh
kubectl delete namespace demo team-a scratch policy-exceptions   # just the examples
k3d cluster delete kyverno-sandbox
```
