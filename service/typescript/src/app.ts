/**
 * HydraX DevOps Engineer take-home v2 — TypeScript service stub.
 *
 * Pre-wired: GET /healthz.
 * TODO (candidate):
 *   - GET /readyz — DB connectivity check, 200 / 503.
 *   - One small business endpoint (e.g. GET /v1/health/detail returning DB version).
 *   - Structured JSON logging with:
 *         request_id   (generate if no inbound X-Request-Id header)
 *         trace_id     ← exact key name; see observability/README.md for why
 *         route, status, duration_ms
 *   - OpenTelemetry tracing on every handler. Collector lives at
 *     OTEL_EXPORTER_OTLP_ENDPOINT.
 *   - Prometheus metrics endpoint at /metrics (prom-client).
 *
 * Stack: Express + pg + @opentelemetry/* + prom-client.
 * Keep it ≤150 LoC of business code.
 */
import express, { type Request, type Response } from "express";

// TODO (candidate): wire OTel.
// - @opentelemetry/sdk-node + @opentelemetry/auto-instrumentations-node + @opentelemetry/exporter-trace-otlp-http
// - Initialise the SDK BEFORE importing express; auto-instrumentation patches modules at require time.
// - In your logging middleware, extract trace_id from `trace.getActiveSpan()?.spanContext().traceId`
//   and emit it under the exact JSON key `trace_id` (snake_case, NOT traceId).

// TODO (candidate): wire prom-client.
// - import { register, Counter, Histogram } from "prom-client";
// - Define a histogram for request duration; counter for requests; counter for errors.
// - Mount GET /metrics that returns register.metrics().

const BUILD_SHA = process.env.BUILD_SHA ?? "unknown";

export function createApp(): express.Express {
  const app = express();
  app.use(express.json({ limit: "16kb" }));

  app.get("/healthz", (_req: Request, res: Response) => {
    res.status(200).json({ status: "ok", build_sha: BUILD_SHA });
  });

  // TODO (candidate): /readyz, /v1/health/detail, /metrics, structured-JSON logging middleware.

  return app;
}
