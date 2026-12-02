# gh-aw on ARC + DinD (AKS, behind a corporate proxy): test kit

Validates GitHub Agentic Workflows on self-hosted ARC runners in two stages:
a **deterministic preflight** (no AI, no Copilot credits), then an **agentic smoke test**
that exercises the full pipeline (agent sandbox, egress firewall, MCP gateway,
threat detection, safe outputs) on your runners.

Built and compiled against **gh-aw v1.2.2** (AWF 0.29.11, MCP gateway v0.5.6).

```
arc/values-gh-aw.yaml                 Helm values for the runner scale set
.github/workflows/arc-preflight.yml   Stage 1: environment checks (plain Actions)
.github/workflows/arc-smoke.md        Stage 2: agentic smoke test (gh-aw source)
.github/workflows/arc-smoke.lock.yml  Compiled output (recompile locally, see step 4)
.github/workflows/aw.json             Repo policy: every generated job must be self-hosted
```

## The one change that matters most

Stock ARC `containerMode.type: dind` connects the runner to Docker over a **unix socket**
(`DOCKER_HOST=unix:///var/run/docker.sock`). gh-aw only turns on its ARC/DinD runtime
handling when `DOCKER_HOST` is **`tcp://`**, but its MCP gateway *also* needs the unix
socket. `values-gh-aw.yaml` runs dockerd on **both** (`tcp://127.0.0.1:2375`, pod-local,
plus the shared socket) and sets `GH_AW_DOCKER_SOCK_PATH`/`GID`. If your old setup used
the stock chart mode, this mismatch alone explains a lot of breakage.

## Steps

1. **Runner group**: Org settings > Actions > Runner groups > create `gh-aw-arc`,
   grant it to the test repo. (The compiler's self-hosted check accepts runner groups;
   ARC scale-set names alone don't satisfy it.)

2. **Install the scale set**: edit the `YOUR-ORG`, proxy host, and image refs in
   `arc/values-gh-aw.yaml` (mirror `actions-runner` and `docker:dind` to ACR if Docker Hub
   is blocked), then:
   ```bash
   helm install gh-aw-arc --namespace arc-runners --create-namespace \
     -f arc/values-gh-aw.yaml \
     oci://ghcr.io/actions/actions-runner-controller-charts/gha-runner-scale-set
   ```

3. **Org policy**: Copilot settings > enable *Copilot CLI* and
   *Allow use of Copilot CLI billed to the organization* (needed for `copilot-requests: write`).

4. **Push this repo**, then recompile locally so action refs get pinned to SHAs:
   ```bash
   gh extension install github/gh-aw   # or: gh extension upgrade gh-aw
   gh aw compile
   git add -A && git commit -m "compile" && git push
   ```

5. **Run the preflight**: Actions > *ARC gh-aw preflight* > Run workflow. Fix every ❌
   in the job summary. Add your ACR / internal hosts via the `extra_hosts` input.

6. **Run the smoke test**:
   ```bash
   gh aw run arc-smoke
   gh aw logs arc-smoke          # duration, tokens, AI credit estimate
   gh aw audit <run-id>          # per-run detail if anything fails
   ```
   Success = a new issue titled `ARC smoke test results` with all rows PASS. The
   **example.com** row must show it was *blocked*; that proves the firewall is enforcing.

## What the preflight checks

| Area | Check | Why it matters |
|---|---|---|
| docker | `DOCKER_HOST` is `tcp://` | gh-aw's ARC runtime probe keys off this |
| docker | unix socket present, GID matches, usable | MCP gateway mounts it |
| fs | `RUNNER_TEMP` and workspace visible **from the daemon** at the same path | otherwise the agent sees an empty workspace |
| proxy | `http://` scheme, no `user:pass@`, not loopback, not a k8s-only DNS name | AWF's Squid chaining limits |
| proxy | `NO_PROXY` includes `host.docker.internal`, `awf-enclave-mcp` | internal gateway traffic |
| egress | github.com, api.github.com, api.githubcopilot.com, ghcr.io, pkg-containers, raw | runner setup + Copilot + image pulls |
| tls | certificate issuer on Copilot/ghcr | detects TLS inspection |
| daemon | image pull + container egress through proxy | what AWF's containers will actually experience |

## Known hard limits

- **Proxy auth**: AWF rejects `user:pass@` proxy URLs. If your proxy requires
  credentials, you need IP- or identity-based allow rules for the runner subnet.
- **TLS inspection**: CONNECT traffic through the sandbox stays end-to-end TLS, and AWF
  ships its own filtered CA stores. Exempt `api.githubcopilot.com`, `github.com`,
  `api.github.com` and `ghcr.io` from inspection rather than trying to inject a corp CA.
- **One job per daemon**: jobs sharing a Docker daemon serialize on a lease container
  (10-minute wait limit, manual recovery after hard interruption). Per-pod DinD avoids this.
- **Ephemeral pods**: don't persist the work or DinD volumes between jobs.
