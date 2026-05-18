# HydraX DevOps Engineer take-home — v2 starter

> **You are here:** the Kubernetes + LGTM Observability variant (v2) of the HydraX DevOps Engineer (Indonesia) take-home. Brief: `take-home-devops-eng-id-v2-12h.md` (sent in your invite email). Time-box: 3 working days, ~12–13 hrs.

This is a **starter repo**. The first thing to know: ~60% of the surface is already wired and **you should not rewrite it without a defended reason in `JUDGEMENT.md`**. In particular, the entire LGTM observability stack (Loki + Tempo + Mimir + Grafana + Promtail + OTel Collector) is pre-wired and working — your hours go into wiring **your** service into it, hardening the Kubernetes workload, and writing the operating doc.

This README is your map. Read it once end-to-end before you start.

---

## First 15 minutes

```bash
# 1. Use this as a template (GitHub "Use this template" button) → make your fork private.
# 2. Add aungpyaephyo-hx as a read collaborator on your fork.
# 3. Clone your fork.
# 4. Pick a language — Python or TypeScript:
#    - Keep:    service/python/   OR  service/typescript/
#    - Delete:  the other folder.
# 5. Bring up the local dev loop:
make observability-up      # starts Loki + Tempo + Mimir + Grafana + Promtail + OTel
                           # Wait ~30s. Open http://localhost:3000 (Grafana, admin / admin).
                           # Confirm Datasources → Loki, Tempo, Prometheus(Mimir) all "OK".
make cluster-up            # creates a local kind cluster + installs ingress-nginx
make deploy                # applies deploy/*.yaml — will fail until you finish the TODOs
make load                  # hammers the service to generate metrics + traces
```

If `make observability-up` brings Grafana up and the three datasources show "OK", the scaffolding works. Now read the brief (in your invite), then `grep -rn TODO .` to see all the markers at once.

---

## What's in this starter

### Tree

```
.
├── README.md                  ← you are here
├── Makefile                   ← `up`, `cluster-up`, `observability-up`, `deploy`, `load`, `down`
├── Dockerfile.example         ← deliberately BAD — illustrative of what NOT to ship
├── docker-compose.yml         ← local Postgres + service for inner-loop dev
├── kind-config.yaml           ← single-node kind cluster + ingress port mapping
├── service/
│   ├── python/                ← Python flavour (FastAPI + psycopg + OTel + prometheus-client)
│   │   ├── app.py             ← STUB: only /healthz; you add the rest + OTel + metrics
│   │   ├── requirements.txt
│   │   ├── config.example.yaml ← non-sensitive config — structural placeholders only
│   │   └── tests/
│   └── typescript/            ← TypeScript flavour (Express + pg + OTel SDK + prom-client)
├── deploy/
│   ├── README.md              ← per-manifest what's there + what's `# TODO`
│   ├── namespace.yaml         ← PRE-WIRED: PSS Restricted labels
│   ├── service.yaml           ← PRE-WIRED: ClusterIP
│   ├── ingress.yaml           ← PRE-WIRED: ingress-nginx Ingress
│   ├── serviceaccount.yaml    ← PRE-WIRED: namespace-scoped SA + Role
│   ├── postgres.yaml          ← PRE-WIRED: StatefulSet + Service + PVC
│   ├── deployment.yaml        ← SKELETON: `# TODO` securityContext, probes, image-by-digest, resources
│   ├── networkpolicy.yaml     ← SKELETON: default-deny written; `# TODO` allow-list
│   └── externalsecret.yaml.template ← SKELETON: shows ExternalSecret syntax with TODOs
├── observability/             ← FULLY PRE-WIRED — DO NOT REWRITE WITHOUT DEFENDING
│   ├── README.md              ← *** Documents the trace_id log field name your service MUST emit ***
│   ├── docker-compose.observability.yml
│   ├── loki/loki-config.yaml
│   ├── tempo/tempo-config.yaml
│   ├── mimir/mimir-config.yaml
│   ├── promtail/promtail-config.yaml
│   ├── otel-collector/otel-collector-config.yaml
│   ├── grafana/
│   │   ├── provisioning/datasources/datasources.yaml   ← derived-field for trace_id → Tempo
│   │   ├── provisioning/dashboards/dashboards.yaml
│   │   └── dashboards/.gitkeep                          ← you add red.json here
│   └── alerts/.gitkeep                                  ← stretch-tier alert rule lands here
└── .github/workflows/ci.yml   ← SKELETON — job placeholders you fill in
```

### "Pre-wired" vs "skeleton" vs "stub" — what we mean

- **Pre-wired** = real, working configuration. The Loki container starts; the OTel Collector listens on OTLP; Grafana's Loki datasource has the `trace_id` derived field configured to link into Tempo. **Don't rewrite unless you defend it in `JUDGEMENT.md`.**
- **Skeleton** = the manifest shape is there but key fields are `# TODO`. `deployment.yaml` has the `Deployment` declared but the `securityContext`, `resources`, and `env from secret` are markers you fill in.
- **Stub** = a tiny placeholder. The service `app.py` has one endpoint and comments showing where to add OTel instrumentation. The Makefile `test` target is `@echo TODO`.

Everything tagged `# TODO` is yours to resolve. Run `grep -rn TODO .` to see all of them. Most are intentional — when in doubt, the marker text tells you what's expected.

### ⚠️ The contract field name (read this!)

The Grafana Loki datasource has a **derived field** named `trace_id` that automatically links a log line containing a `trace_id` field into the Tempo trace view. **Your service must emit the trace_id under the exact JSON key `trace_id`** (snake_case, not `traceId`, not `trace-id`). See `observability/README.md` for the full contract.

If you emit under a different key, the logs↔traces correlation rubric line silently fails and the reviewer will notice on the walkthrough call. Catch yourself on this — it's exactly the kind of agent-generated drift that should land in `JUDGEMENT.md`.

---

## What you write (the ~13 hrs)

This is the work in priority order. Time estimates assume the target profile (2+ yrs DevOps, may be first-time on Kubernetes + OTel).

| # | Surface | Where | Hours |
| - | --- | --- | ----- |
| 1 | Service: 3 endpoints (`healthz`, `readyz`, one small business endpoint — pick something tiny like `GET /v1/health/detail` returning DB version), structured JSON logs with `request_id` + **`trace_id`** (exact key, see above), OTel tracing on every handler, Prometheus metrics | `service/{python,typescript}/` | 3.0 |
| 2 | Real `Dockerfile` (multi-stage, distroless or slim, non-root UID, `HEALTHCHECK`, ≤200 MB). Delete `Dockerfile.example`. | `service/{python,typescript}/Dockerfile` | 1.0 |
| 3 | `deploy/deployment.yaml` — resolve every `# TODO`: full PSS Restricted `securityContext`, probes, image-by-digest, resource requests/limits, env from the ExternalSecret | `deploy/deployment.yaml` | 1.5 |
| 4 | `deploy/networkpolicy.yaml` — resolve every `# TODO`. A debug pod in the namespace must not be able to `curl 1.1.1.1:443`. We will test this. | `deploy/networkpolicy.yaml` | 1.0 |
| 5 | `deploy/externalsecret.yaml` (or `sealedsecret.yaml`) — finish the skeleton. **No plain `Secret` with a real value committed.** | `deploy/` | 1.0 |
| 6 | One RED dashboard JSON — request rate / error rate / request duration, rendering against real data after `make load` | `observability/dashboards/red.json` | 1.0 |
| 7 | Fill in `.github/workflows/ci.yml` job placeholders (lint, test, docker-build, trivy-scan, gitleaks-scan, kubectl-dry-run) | `.github/workflows/ci.yml` | 1.5 |
| 8 | `SPEC.md` (≤1 page), `JUDGEMENT.md` (≥1 specific K8s manifest catch), `WORK_LOG.md`, `RUNBOOK.md` (topology + how-to-debug with one specific Loki query + one specific Tempo lookup + 1 incident playbook + folded-in controls table) | repo root | 3.0 |
| **Total** | | | **~13** |

### Out of scope at this tier (do NOT add)

Call these out in `RUNBOOK.md` as known gaps for production:

- A second dashboard (security-event, pipeline-evidence — both out).
- An alert rule (production gap; mention in RUNBOOK).
- A second incident playbook.
- `backup.sh` / `restore.sh` against in-cluster Postgres.
- `SECURITY.md` as a separate file (fold the controls table into RUNBOOK Section 3).
- OPA Gatekeeper / Kyverno admission policies.
- `cosign` keyless image signing.
- The full LGTM stack rewrite (the starter's wiring is the floor).

### Stretch tier (no penalty if skipped)

- A second alert rule wired to a stub webhook (`webhook.site` is fine). The alert annotation includes a link to a section of `RUNBOOK.md`.
- `cosign` keyless signing of the pushed image.
- (An EKS skeleton is **not** offered at this tier — that's the from-scratch compact variant's stretch.)

---

## How we will review

| Step | What we do | What signals well |
| ---- | ---------- | ----------------- |
| 1 | Read `README` → `SPEC` → `JUDGEMENT` → `RUNBOOK` | Honest writing; specific K8s/pipeline catch in `JUDGEMENT.md`; runbook with **specific** Loki/Tempo queries |
| 2 | `make up`; confirm service responds. `make load`; watch the RED dashboard fill in | Works on a fresh clone; dashboard is rendering against real data |
| 3 | **Negative tests on the spot:** `kubectl exec` into a debug pod, `curl -m 5 1.1.1.1:443` — must fail. `kubectl get pod -o yaml \| grep -A 20 securityContext` — must show `runAsNonRoot: true`, `readOnlyRootFilesystem: true`, `capabilities.drop: [ALL]` | NetworkPolicy default-deny works; PSS Restricted enforced |
| 4 | Open Grafana, click a `trace_id` in a Loki log line — must open the trace in Tempo | Contract field name `trace_id` is honoured |
| 5 | `git log --oneline --reverse` | `SPEC.md` lands BEFORE any `deploy/` or `service/` commit |
| 6 | Read every manifest in `deploy/` end to end | No `runAsRoot`, no `cluster-admin` bindings, no plain `Secret` with real values, no missing `NetworkPolicy` |
| 7 | Walk your one incident playbook with you on the call | You can actually run the Loki/Tempo queries you wrote |

Failure modes that override the rubric:

- skipped `SPEC.md`
- skipped `JUDGEMENT.md`
- missing NetworkPolicy default-deny
- plain `Secret` manifest committed with a real-looking value
- container running as root
- CI red on the latest `main` commit without a written explanation

---

## Conventions

- **Local cluster:** `kind` is the default. `k3d` and `minikube` are accepted if you defend in `JUDGEMENT.md`.
- **Namespace:** `messages` (set by `namespace.yaml`). Don't deploy into `default`.
- **Container image tag:** during local dev, `kind load docker-image messages:dev` is fine. For CI you push to a registry and reference by digest in the Deployment.
- **Commit style:** atomic, named commits beat one dump. Use real `git log` discipline — it's reviewed.
- **AI use:** expected and encouraged. Disclose your tool stack in `JUDGEMENT.md`. We screen *against* undisclosed agent use.

---

## What this starter is NOT

- **Not a production K8s reference.** It's a take-home starter. Some choices are explicitly simplified (single-node kind, in-cluster Postgres, ingress-nginx instead of a service mesh). A "what I would change for production" paragraph in `RUNBOOK.md` is part of the rubric.
- **Not the full v2 compact brief.** This 12h variant scaffolds the LGTM stack; the 15–20 hr compact has you build it. The senior `DevSecOps Lead` brief has you wrap a deliberately-vulnerable Go service in a 10-gate DevSecOps pipeline.
- **Not your final shape.** You will fork it, change it, and submit your fork. Just don't rewrite the pre-wired pieces without explicitly defending it.

---

## Questions during the take-home

You may ask questions. Email `aungpyaephyo-hx`. We will reply once per question, in writing, and copy it to your fork's `WORK_LOG.md` ourselves so it's audit-able. We will not give hints or help debug.

---

## Submitting

1. Push everything to your private fork.
2. Confirm `aungpyaephyo-hx` is a read collaborator.
3. Reply to the invite email with the fork URL.
4. We will schedule a 30-min walkthrough call within 5 working days. **No live-coding** — defend choices.

Good luck.
