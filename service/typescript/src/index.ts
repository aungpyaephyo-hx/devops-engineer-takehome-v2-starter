// IMPORTANT (candidate): initialise the OTel SDK BEFORE importing ./app.
// Auto-instrumentation patches modules at require time, so the order matters.
//
// Example (delete this comment when you implement it):
//
//   import { NodeSDK } from "@opentelemetry/sdk-node";
//   import { OTLPTraceExporter } from "@opentelemetry/exporter-trace-otlp-http";
//   import { getNodeAutoInstrumentations } from "@opentelemetry/auto-instrumentations-node";
//
//   const sdk = new NodeSDK({
//     traceExporter: new OTLPTraceExporter({
//       url: `${process.env.OTEL_EXPORTER_OTLP_ENDPOINT}/v1/traces`,
//     }),
//     instrumentations: [getNodeAutoInstrumentations()],
//   });
//   sdk.start();

import { createApp } from "./app";

const port = Number(process.env.PORT ?? 8080);
const app = createApp();

app.listen(port, () => {
  // TODO (candidate): replace with structured JSON log
  console.log(JSON.stringify({ event: "server.start", port }));
});
