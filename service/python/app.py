"""
HydraX DevOps Engineer take-home v2 — Python service stub.

Pre-wired: GET /healthz.
TODO (candidate):
  - GET /readyz   — check DB connectivity, return 200 / 503.
  - One small business endpoint (e.g. GET /v1/health/detail returning DB version).
  - Structured JSON logging with:
        request_id   (generate if no inbound X-Request-Id header)
        trace_id     ← exact key name; see observability/README.md for why
        route, status, duration_ms
  - OpenTelemetry tracing on every handler. The Collector lives at
    $OTEL_EXPORTER_OTLP_ENDPOINT (default http://otel-collector:4318 in cluster,
    or http://host.docker.internal:4318 from docker-compose).
  - Prometheus metrics endpoint at /metrics (prometheus_client).

Stack: FastAPI + psycopg + opentelemetry-* + prometheus_client.
Keep it minimal — ~150 LoC of business code is plenty.
"""
from __future__ import annotations

import os

from fastapi import FastAPI
from fastapi.responses import JSONResponse

# TODO (candidate): wire OTel.
# - opentelemetry-sdk, opentelemetry-exporter-otlp-proto-http, opentelemetry-instrumentation-fastapi
# - Configure a TracerProvider with OTLPSpanExporter pointing at OTEL_EXPORTER_OTLP_ENDPOINT.
# - FastAPIInstrumentor().instrument_app(app) — auto-creates spans per request.
# - When you log inside a request, extract the trace_id from the current span context
#   and put it in the log record as the JSON key `trace_id` (snake_case).

# TODO (candidate): wire prometheus_client.
# - prometheus_client.start_http_server is not used (we expose /metrics through FastAPI).
# - Define a Counter / Histogram per the RED dashboard.
# - Mount the /metrics endpoint (prometheus_client.generate_latest()).

app = FastAPI(title="messages-service")

BUILD_SHA = os.environ.get("BUILD_SHA", "unknown")


@app.get("/healthz")
def healthz() -> JSONResponse:
    """Liveness — does NOT check DB. Always 200 unless the process is dead."""
    return JSONResponse(
        status_code=200,
        content={"status": "ok", "build_sha": BUILD_SHA},
    )


# TODO (candidate): /readyz, /v1/health/detail, /metrics, structured-JSON logging middleware.


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=int(os.environ.get("PORT", 8080)))
