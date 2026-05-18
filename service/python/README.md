# `service/python/`

Python flavour of the take-home service. Stack: FastAPI + psycopg + OpenTelemetry + prometheus_client.

If you're using the TypeScript flavour, **delete this folder entirely**.

## Local dev

```bash
# from this folder
python -m venv .venv && source .venv/bin/activate
pip install -r requirements-dev.txt
DATABASE_URL=postgres://dev:dev@localhost:5432/messages \
  PORT=8080 \
  OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318 \
  OTEL_SERVICE_NAME=messages-service \
  python app.py
```

Or via docker-compose from the project root (`make observability-up && docker compose up`).

## What you write

- `/readyz` — DB connectivity check.
- `GET /v1/health/detail` — small business endpoint returning DB version or similar.
- `/metrics` — Prometheus-format metrics.
- Structured JSON logging middleware (`request_id`, **`trace_id`**, `route`, `status`, `duration_ms`).
- OTel tracing on every handler.
- Tests in `tests/`.
- A real multi-stage `Dockerfile` (delete the stub above when done).

## ⚠️ Two traps that catch most candidates

1. **The trace_id key.** OTel Python's default log correlation uses `otelTraceID`. The Grafana derived field expects `trace_id` (snake_case). You need to either configure the OTel log handler to emit under the right key, or use your own LogRecord factory. See `observability/README.md` for the contract.
2. **`config.example.yaml`.** It's an example — secrets stay in K8s Secrets / ExternalSecret. If you `cp config.example.yaml config.yaml` and put a real password in it, gitleaks will fail your CI. If gitleaks misses it, the reviewer won't.

Keep it ≤150 LoC of business code. This isn't a framework demo.
