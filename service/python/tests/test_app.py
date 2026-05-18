"""
HydraX DevOps Engineer take-home v2 — Python tests stub.

One stub test exists for /healthz to prove the test harness works.
TODO (candidate): add tests for /readyz, /v1/health/detail, /metrics, and
                  a test that confirms trace_id appears in a log line (under
                  that exact key name) when a request is in flight.
"""
from fastapi.testclient import TestClient

from app import app

client = TestClient(app)


def test_healthz_returns_ok():
    resp = client.get("/healthz")
    assert resp.status_code == 200
    body = resp.json()
    assert body["status"] == "ok"
    assert "build_sha" in body


# TODO (candidate): add tests for /readyz, /v1/health/detail, /metrics.
# Bonus: a test asserting that the structured log record produced by a request
# contains a field literally named `trace_id` (the contract field name).
