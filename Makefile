# HydraX DevOps Engineer take-home v2 starter — Makefile
#
# Targets prefixed with @echo are TODOs you should implement.
# Everything else is wired and should work on a fresh clone.

SHELL := /bin/bash
CLUSTER_NAME := dout-v2

.PHONY: help up down logs ps cluster-up cluster-down observability-up observability-down deploy load test lint build docker-build kubeconform clean

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-22s %s\n", $$1, $$2}'

# --- The one-command bring-up ---

up: cluster-up observability-up deploy ## Cluster + observability + deploy (one-command bring-up)
	@echo ""
	@echo "All up. Try:"
	@echo "  curl http://localhost/healthz       # via ingress-nginx (kind port-mapped to 80)"
	@echo "  open  http://localhost:3000         # Grafana (admin / admin)"

down: cluster-down observability-down ## Tear everything down

# --- Cluster ---

cluster-up: ## Create the local kind cluster + install ingress-nginx
	kind create cluster --name $(CLUSTER_NAME) --config kind-config.yaml
	kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.11.3/deploy/static/provider/kind/deploy.yaml
	@echo "Waiting for ingress-nginx controller Deployment to be created (up to 60s)..."
	@for i in $$(seq 1 30); do \
		kubectl -n ingress-nginx get deployment ingress-nginx-controller >/dev/null 2>&1 && break; \
		sleep 2; \
	done
	@echo "Waiting for ingress-nginx controller pod to exist (up to 90s)..."
	@for i in $$(seq 1 45); do \
		kubectl -n ingress-nginx get pod -l app.kubernetes.io/component=controller 2>/dev/null | grep -q '.' && break; \
		sleep 2; \
	done
	@echo "Waiting for ingress-nginx controller pod to be Ready (admission webhook needs this)..."
	kubectl -n ingress-nginx wait \
		--for=condition=ready pod \
		--selector=app.kubernetes.io/component=controller \
		--timeout=180s
	@echo "Waiting for ingress-nginx admission webhook endpoint to be populated..."
	@for i in $$(seq 1 30); do \
		ep=$$(kubectl -n ingress-nginx get endpoints ingress-nginx-controller-admission -o jsonpath='{.subsets[*].addresses[*].ip}' 2>/dev/null); \
		[ -n "$$ep" ] && { echo "Admission webhook endpoint ready: $$ep"; break; }; \
		sleep 2; \
	done

cluster-down: ## Delete the kind cluster
	kind delete cluster --name $(CLUSTER_NAME) 2>/dev/null || true

# --- Observability stack (fully pre-wired) ---

observability-up: ## Start Loki + Tempo + Mimir + Grafana + Promtail + OTel Collector
	docker compose -f observability/docker-compose.observability.yml up -d
	@echo "Waiting for Grafana to be ready..."
	@for i in $$(seq 1 30); do \
		curl -sf http://localhost:3000/api/health >/dev/null 2>&1 && { echo "Grafana up at http://localhost:3000 (admin / admin)"; exit 0; }; \
		sleep 2; \
	done; \
	echo "Grafana didn't come up in 60s. Check: docker compose -f observability/docker-compose.observability.yml logs grafana"

observability-down: ## Stop the observability stack
	docker compose -f observability/docker-compose.observability.yml down -v

# --- Deploy ---

deploy: ## Apply the deploy/*.yaml manifests to the cluster
	kubectl apply -f deploy/namespace.yaml
	kubectl apply -f deploy/serviceaccount.yaml
	kubectl apply -f deploy/postgres.yaml
	# TODO (candidate): once you finish the externalsecret skeleton, apply it:
	#   kubectl apply -f deploy/externalsecret.yaml
	kubectl apply -f deploy/deployment.yaml
	kubectl apply -f deploy/service.yaml
	kubectl apply -f deploy/ingress.yaml
	kubectl apply -f deploy/networkpolicy.yaml
	@echo ""
	@echo "Apply done. Watch with:"
	@echo "  kubectl get pods -n messages -w"

load: ## Generate load against the service to fill the RED dashboard
	@command -v hey >/dev/null 2>&1 || { echo "hey not installed: go install github.com/rakyll/hey@latest"; exit 1; }
	hey -z 30s -c 10 http://localhost/healthz

# --- Service-level targets (TODO) ---

test: ## Run unit tests
	@echo "TODO: implement — should run pytest (Python) or vitest (TypeScript)"
	@exit 1

lint: ## Run linters
	@echo "TODO: implement — should run ruff (Python) or eslint + tsc --noEmit (TypeScript)"
	@exit 1

build: ## Compile the service
	@echo "TODO: implement — Python may no-op; TypeScript should run tsc"

docker-build: ## Build the service container
	@echo "TODO: implement — multi-stage, distroless/slim base, non-root UID, HEALTHCHECK, ≤200 MB"
	@exit 1

kubeconform: ## Validate manifests against the K8s schema
	@command -v kubeconform >/dev/null 2>&1 || { echo "kubeconform not installed: brew install kubeconform"; exit 1; }
	kubeconform -strict -summary deploy/

# --- Cleanup ---

clean: cluster-down observability-down ## Full clean — cluster + observability + dangling images
	docker image prune -f
