/**
 * HydraX DevOps Engineer take-home v2 — TypeScript tests stub.
 *
 * One stub test exists for /healthz to prove the test harness works.
 * TODO (candidate): add tests for /readyz, /v1/health/detail, /metrics, and
 *                   a test that confirms trace_id appears in a log line (under
 *                   that exact key name) when a request is in flight.
 */
import { describe, it, expect } from "vitest";
import request from "supertest";
import { createApp } from "../src/app";

describe("healthz", () => {
  it("returns 200 with status ok and build_sha", async () => {
    const app = createApp();
    const resp = await request(app).get("/healthz");
    expect(resp.status).toBe(200);
    expect(resp.body.status).toBe("ok");
    expect(resp.body.build_sha).toBeDefined();
  });
});

// TODO (candidate): add tests for /readyz, /v1/health/detail, /metrics.
// Bonus: a test asserting that the structured log record produced by a request
// contains a field literally named `trace_id` (the contract field name).
