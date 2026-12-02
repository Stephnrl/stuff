---
name: ARC Smoke Test
description: >-
  End-to-end gh-aw smoke test for ARC + Docker-in-Docker runners behind a
  corporate proxy. Exercises the agent sandbox, AWF egress firewall, MCP
  gateway, threat detection, and the safe-outputs job, all on self-hosted runners.

on:
  workflow_dispatch:

permissions:
  contents: read
  copilot-requests: write   # org-billed Copilot; no PAT / COPILOT_GITHUB_TOKEN

engine: copilot

# Every generated job targets the dedicated ARC runner group.
# (A group satisfies require_self_hosted_runners; ARC scale-set labels alone do not.)
runs-on:
  group: gh-aw-arc
runs-on-slim:
  group: gh-aw-arc

runner:
  topology: arc-dind        # split runner/daemon filesystem handling

timeout-minutes: 20

network:
  allowed:
    - defaults              # basic infra only; example.com is deliberately NOT allowed

tools:
  github:
    toolsets: [repos]
  bash: ["echo", "uname", "id", "pwd", "ls", "cat", "head", "env", "curl"]

safe-outputs:
  runs-on:
    group: gh-aw-arc
  threat-detection:
    runs-on:
      group: gh-aw-arc
  create-issue:
    title-prefix: "[arc-smoke] "
    close-older-issues: true
---

# ARC smoke test

You are validating that this self-hosted runner environment can run GitHub
Agentic Workflows. Run each check below, record exactly what you observed, and
do not try to fix anything.

1. **Identity and sandbox**: run `uname -a`, `id`, and `pwd`.
2. **Workspace mount**: run `ls -la` in the workspace and `head -n 5 README.md`.
   PASS if files are visible. An empty workspace is a known ARC/DinD failure mode.
3. **Allowed egress**: run
   `curl -sS -o /dev/null -w '%{http_code}' --max-time 20 https://api.github.com`.
   PASS if it prints any HTTP status code (200, 301, 401, 403 etc.).
4. **Blocked egress (firewall check)**: run
   `curl -sS -o /dev/null -w '%{http_code}' --max-time 20 https://example.com`.
   PASS if this FAILS or returns 403, because example.com is not on the allowlist.
   If it returns 200, the firewall is NOT enforcing and that is a FAIL.
5. **Proxy wiring**: run `env` and report only the names (not values) of any
   variables containing `PROXY`.
6. **GitHub MCP**: use the GitHub tools to read this repository's metadata
   (name, default branch). PASS if the call succeeds.

Then create exactly one issue titled `ARC smoke test results` containing a
Markdown table with columns `Check | Result (PASS/FAIL) | Evidence`, one row per
check above, followed by a one-line overall verdict. Keep evidence short.
