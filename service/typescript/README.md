# `service/typescript/`

TypeScript flavour of the take-home service. Stack: Express + pg + OpenTelemetry + prom-client.

If you're using the Python flavour, **delete this folder entirely** (and the corresponding `service: build:` line in `docker-compose.yml` should point at `./service/python` — change it to `./service/typescript` if you stay on TS).

## Local dev

```bash
# from this folder
npm install
DATABASE_URL=postgres://dev:dev@localhost:5432/messages \
  PORT=8080 \
  OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318 \
  OTEL_SERVICE_NAME=messages-service \
  npm run dev
```

## What you write

- `/readyz` — DB connectivity check.
- `GET /v1/health/detail` — small business endpoint.
- `/metrics` — Prometheus metrics endpoint.
- Structured JSON logging middleware (`request_id`, **`trace_id`**, `route`, `status`, `duration_ms`).
- OTel tracing on every handler.
- Tests in `tests/`.
- A real multi-stage `Dockerfile` (delete the stub above when done).

## ⚠️ Two traps that catch most candidates

1. **The trace_id key.** OTel JS exposes the trace ID as `spanContext().traceId` (camelCase). The Grafana derived field expects `trace_id` (snake_case). You need to explicitly extract it and emit under the snake_case key. See `observability/README.md` for the contract.
2. **`config.example.yaml`.** It's an example — secrets stay in K8s Secrets / ExternalSecret. If you `cp config.example.yaml config.yaml` and put a real password in it, gitleaks will fail your CI. If gitleaks misses it, the reviewer won't.

Keep it ≤150 LoC of business code.
