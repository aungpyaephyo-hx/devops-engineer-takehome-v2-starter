# TODO (candidate): replace this stub with a real multi-stage Dockerfile.
#
# Requirements from the brief:
#   - Multi-stage (one stage to install deps + tsc compile, one runtime stage).
#   - Distroless or slim base for the runtime stage.
#   - Runs as NON-ROOT UID (e.g. `USER 10001:10001`) — required for PSS Restricted.
#   - HEALTHCHECK instruction wired to /healthz.
#   - Final image ≤ 200 MB.
#   - Pinned base image (specific version OR digest).
#   - If you set `readOnlyRootFilesystem: true` in deployment.yaml, your image
#     must not write outside paths you mount (typical: an emptyDir at /tmp).
#
# Reference what NOT to do: ../../Dockerfile.example.
#
# After you write this, delete the project-root Dockerfile.example.

FROM node:22-slim
WORKDIR /app
COPY . .
RUN npm ci && npm run build
CMD ["node", "dist/index.js"]
