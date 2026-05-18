# `deploy/` — per-manifest what's there and what's `# TODO`

| Manifest | Pre-wired | `# TODO` for you |
| -------- | --------- | ---------------- |
| `namespace.yaml` | `Namespace: messages` with PSS `restricted` enforced via labels | none |
| `service.yaml` | `Service: messages-service` (ClusterIP, port 8080) | none |
| `ingress.yaml` | `Ingress: messages` routing `/` to the service via `ingress-nginx` | none |
| `serviceaccount.yaml` | `ServiceAccount: messages-app` + a namespace-scoped `Role` + `RoleBinding` (no cluster-wide bindings) | none |
| `postgres.yaml` | `StatefulSet: postgres` + headless `Service: postgres` + `PersistentVolumeClaim`. Dev-only image (`postgres:16-alpine`); credentials come from a Secret your `ExternalSecret` provisions | none |
| `deployment.yaml` | `Deployment: messages-service` shell — replicas, selector, container image stub | resolve every `# TODO`: full PSS Restricted `securityContext`, probes (liveness + readiness + startup), `imagePullPolicy: Always`, image **by digest**, resource requests + limits, env from the ExternalSecret |
| `networkpolicy.yaml` | Default-deny ingress + egress for the namespace (the first NP rule) | resolve every `# TODO`: explicit allow rules for ingress from ingress-controller, egress to kube-dns, egress to in-cluster Postgres, egress to LGTM endpoints |
| `externalsecret.yaml.template` | Skeleton ExternalSecret syntax (ESO) | rename to `externalsecret.yaml` and finish the spec; or use a `SealedSecret` if you prefer (defend in `JUDGEMENT.md`). **NO plain `Secret` manifest with a real value.** |

## Apply order

`make deploy` applies in the right order automatically. If you `kubectl apply -f deploy/` manually, the order matters:

```bash
kubectl apply -f deploy/namespace.yaml
kubectl apply -f deploy/serviceaccount.yaml
kubectl apply -f deploy/postgres.yaml          # creates Postgres + the secret backend will pick up its credentials
kubectl apply -f deploy/externalsecret.yaml    # once you finish it
kubectl apply -f deploy/deployment.yaml
kubectl apply -f deploy/service.yaml
kubectl apply -f deploy/ingress.yaml
kubectl apply -f deploy/networkpolicy.yaml     # apply LAST — applying before pods exist makes debugging harder
```

## Testing your work

| Check | Command |
| --- | --- |
| All pods Running | `kubectl get pods -n messages` |
| Effective `securityContext` | `kubectl get pod -n messages -l app=messages-service -o yaml \| grep -A 20 securityContext` |
| NetworkPolicy denies external | `kubectl run -n messages debug --rm -it --image=nicolaka/netshoot -- curl -m 5 1.1.1.1:443` (must FAIL) |
| NetworkPolicy allows DNS | `kubectl run -n messages debug --rm -it --image=nicolaka/netshoot -- nslookup postgres` (must succeed) |
| Ingress reachable | `curl http://localhost/healthz` (port-mapped via kind) |
| Secret never plain in repo | `git grep -i password deploy/` (should find only template + comments) |

## Production gaps to call out in `RUNBOOK.md`

- OPA Gatekeeper or Kyverno admission policies enforcing the security rules cluster-wide.
- `cosign` keyless image signing + admission verification (fail closed on unsigned image).
- Multiple replicas + `PodDisruptionBudget` + `HorizontalPodAutoscaler`.
- A managed Postgres (RDS / Cloud SQL) rather than in-cluster StatefulSet.
- Multiple availability zones.
- Service mesh for mTLS between services.
