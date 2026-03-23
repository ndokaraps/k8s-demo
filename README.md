<p align="center">
<img src='https://www.pearshadow.com/_next/image?url=%2Flogo%2Flogo-1.png&w=384&q=75' width='300'style="margin-right: 2rem;">
  <img
    src="https://cdn.brandfetch.io/idJMXjfNh8/w/400/h/400/theme/dark/icon.png?c=1bxid64Mup7aczewSAYMX&t=1693285846319"
    alt="Kubernetes"
    width="80"
  />
</p>

# Kubernetes Orchestration Demo

A hands-on demonstration project for the Kubernetes Orchestration presentation.
Built on a simple Node.js REST API, orchestrated with Kubernetes via Minikube.

**Presenter:** Narcis Dokara  
**Presentation date:** Thursday, 26 March 2026  
**Previous session:** Docker Containerization

---

## What this project demonstrates

- Deploying a containerized application to a Kubernetes cluster
- Manual scaling and automatic load balancing across replicas
- Self-healing — automatic pod replacement on failure
- Zero-downtime rolling updates between application versions
- Instant rollback to a previous version
- Horizontal Pod Autoscaler (HPA) — automatic scaling under CPU load

---

## Prerequisites

Make sure the following are installed before running anything.

### Docker Desktop

Download the **Apple Silicon** build from:  
https://docs.docker.com/desktop/install/mac-install/

After installing, open Docker Desktop and go to:  
**Settings → Resources → Memory** — set to at least **3500MB**.

### Homebrew

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### Minikube, kubectl, and watch

```bash
brew install minikube
brew install kubectl
brew install watch
```

### Verify installations

```bash
docker --version
minikube version
kubectl version --client
watch --version
```

---

## Project structure

```
k8s-demo/
├── app/
│   ├── node_modules/
│   ├── package.json
│   ├── package-lock.json
│   └── server.js                     — Node.js REST API (single source for v1 and v2)
├── k8s/
│   ├── examples/
│   │   ├── ingress.yaml              — example Ingress for a real app
│   │   ├── postgres-secret.yaml      — example Secret for database credentials
│   │   ├── postgres-service.yaml     — example ClusterIP Service for PostgreSQL
│   │   └── postgres-statefulset.yaml — example StatefulSet for PostgreSQL
│   ├── configmap.yaml                — environment configuration for the backend pods
│   ├── deployment.yaml               — backend Deployment (replicas, rolling update, probes)
│   ├── hpa.yaml                      — Horizontal Pod Autoscaler configuration
│   └── service.yaml                  — NodePort Service exposing the backend
├── scripts/
│   ├── build-images.sh               — rebuilds Docker images inside Minikube
│   ├── demo-commands.sh              — ordered command reference for the live demo
│   ├── load-test.sh                  — CPU load generator for the HPA demo
│   └── setup.sh                      — full one-command cluster setup
├── .gitignore
├── Dockerfile                        — builds the backend image (v1 and v2)
└── README.md
```

---

## Setup

### 1. Open the project

Open your terminal and navigate to the project root:

```bash
cd ~/WebstormProjects/k8s-demo
```

### 2. Make scripts executable

```bash
chmod +x scripts/*.sh
```

### 3. Run the setup script

This handles everything in one command — starts Minikube, enables metrics-server,
builds both Docker images inside Minikube's daemon, applies all manifests,
and prints your app URL at the end.

```bash
./scripts/setup.sh
```

The setup takes approximately 3–5 minutes on first run.

### 4. Get your app URL

The tunnel must stay open in a dedicated terminal tab for the entire session:

```bash
minikube service backend-service --url
```

Copy the printed URL — you will use it for all curl commands.

### 5. Verify everything is healthy

```bash
kubectl get all
curl <YOUR_URL>/api/health
```

Expected response:

```json
{"status":"healthy","pod":"backend-xxxx-xxxx","version":"v1"}
```

---

## Running the demo

### Terminal layout

Open 5 tabs before starting:

| Tab | Purpose         | Command                                      |
|-----|-----------------|----------------------------------------------|
| 1   | URL tunnel      | `minikube service backend-service --url`     |
| 2   | Pod watcher     | `watch kubectl get pods`                     |
| 3   | HPA watcher     | `watch kubectl get hpa`                      |
| 4   | Demo commands   | `export APP_URL=<URL from Tab 1>`            |
| 5   | Update trigger  | `export APP_URL=<URL from Tab 1>`            |

Set `APP_URL` in tabs 4 and 5 at the start of every session:

```bash
export APP_URL=<URL from Tab 1>
```

### Reset demo state

Always run this before starting the demo to ensure a clean starting point:

```bash
kubectl delete hpa backend-hpa
kubectl scale deployment backend --replicas=1
kubectl set image deployment/backend backend=backend:v1
kubectl rollout status deployment/backend
kubectl apply -f k8s/hpa.yaml
```

---

### Section 1 — Cluster overview

```bash
kubectl cluster-info
kubectl get nodes
kubectl get all
```

`kubectl get all` shows the Deployment, ReplicaSet, Pod, Service, and HPA
in a single output — use this to explain how the components relate to each other.

---

### Section 2 — Manual scaling

```bash
# Scale up to 3 replicas — watch Tab 2 immediately
kubectl scale deployment backend --replicas=3

# Prove load balancing — different pod names appear across responses
for i in $(seq 1 9); do
  curl -s $APP_URL/api/items | grep servedBy
done
```

---

### Section 3 — Self-healing

```bash
# Get a pod name to delete
kubectl get pods

# Delete it — watch Tab 2 for instant replacement (within ~5 seconds)
kubectl delete pod <pod-name>

# Optionally prove zero downtime while deleting pods
while true; do
  curl -s $APP_URL/api/health | grep status
  sleep 0.5
done
```

---

### Section 4 — Rolling update

Start the version watcher in **Tab 4** before triggering the update:

```bash
while true; do
  curl -s $APP_URL/api/version | grep -E '"version"|"pod"'
  echo "---"
  sleep 0.5
done
```

Trigger the update from **Tab 5**:

```bash
kubectl set image deployment/backend backend=backend:v2
kubectl rollout status deployment/backend
```

Watch Tab 4 — responses gradually shift from v1 to v2 with no errors.  
Watch Tab 2 — pods cycle one at a time, never all at once.

Rollback to v1:

```bash
kubectl rollout undo deployment/backend
kubectl rollout status deployment/backend
kubectl rollout history deployment/backend
```

---

### Section 5 — HPA auto-scaling

```bash
# Remove HPA before manually scaling to avoid conflicts
kubectl delete hpa backend-hpa
kubectl scale deployment backend --replicas=1
kubectl apply -f k8s/hpa.yaml

# Start the load test — pass your URL as an argument
./scripts/load-test.sh $APP_URL
```

Watch **Tab 3** — CPU percentage climbs, then REPLICAS count increases automatically.  
HPA takes **60–90 seconds** to react — this is normal.  
Stop the load test with `Ctrl+C`, then watch pods scale back down (~5 minutes cooldown).

---

## Application endpoints

| Endpoint          | Purpose                                                        |
|-------------------|----------------------------------------------------------------|
| `GET /api/health` | Liveness and readiness probe target                            |
| `GET /api/version`| Returns app version and pod name — used in rolling update demo |
| `GET /api/items`  | Returns items with pod name — used to prove load balancing     |
| `GET /api/stress` | Burns CPU for 500ms — used to trigger HPA scaling              |

---

## How the two image versions work

There is only one `server.js` file. The version is controlled entirely
by the `APP_VERSION` build argument passed to Docker at build time:

```bash
docker build --build-arg APP_VERSION=v1 -t backend:v1 .
docker build --build-arg APP_VERSION=v2 -t backend:v2 .
```

This value gets baked into the image as a permanent environment variable.

> **Important:** The ConfigMap deliberately does NOT set `APP_VERSION`.
> That value must come from the image itself so that rolling updates work correctly.
> If the ConfigMap overrides it, all pods report v1 regardless of which image is running.

---

## Example configurations (reference only)

The `k8s/examples/` folder contains YAML files that are **never applied** to the cluster.
They demonstrate what a production app with a database would look like.

| File                          | What it shows                                          |
|-------------------------------|--------------------------------------------------------|
| `postgres-secret.yaml`        | Database credentials stored as a Kubernetes Secret     |
| `postgres-statefulset.yaml`   | PostgreSQL as a StatefulSet with persistent storage    |
| `postgres-service.yaml`       | Internal ClusterIP Service for database access         |
| `ingress.yaml`                | HTTP routing rules mapping paths to services           |

### Secret vs ConfigMap

ConfigMaps hold non-sensitive configuration (ports, feature flags, version strings).  
Secrets hold sensitive configuration (passwords, API keys, certificates).

Secrets are base64 encoded by default — this is **not** encryption.
In production always either:
- Enable etcd encryption at rest, or
- Use an external secrets manager (AWS Secrets Manager, HashiCorp Vault, GCP Secret Manager)

### StatefulSet vs Deployment

Deployments are for **stateless** apps. Pods are interchangeable and can be freely replaced.

StatefulSets are for **stateful** apps like databases. Each pod gets:
- A stable, predictable identity (`postgres-0`, `postgres-1`)
- Its own dedicated PersistentVolume that reattaches when the pod is replaced
- Ordered startup and shutdown (postgres-0 always starts before postgres-1)

### Ingress vs Service

A NodePort Service exposes one service on one port of the node's IP.

An Ingress sits in front of multiple Services and provides:
- Path-based routing (`/api` → backend, `/` → frontend)
- Domain-based routing (`api.myapp.com` → backend, `myapp.com` → frontend)
- SSL/TLS termination
- The standard way to expose HTTP applications in production

---

## Rebuilding images

If you make changes to `server.js` and need to rebuild:

```bash
eval $(minikube docker-env)
./scripts/build-images.sh
kubectl rollout restart deployment/backend
```

---

## Teardown

Stop the cluster (preserves state for next time):

```bash
minikube stop
```

Delete the cluster entirely (clean slate):

```bash
minikube delete
```

To start from scratch after deletion, run `./scripts/setup.sh` again.

---

## Troubleshooting

### Pod stuck in ImagePullBackOff

The image was not built inside Minikube's daemon. Fix:

```bash
eval $(minikube docker-env)
./scripts/build-images.sh
kubectl rollout restart deployment/backend
```

### curl commands return nothing or connection refused

The tunnel URL has changed since Minikube restarted. Get the new URL:

```bash
minikube service backend-service --url
```

Update `APP_URL` in your terminal tabs:

```bash
export APP_URL=<new URL>
```

### HPA not scaling up

metrics-server may not be ready. Check:

```bash
kubectl get pods -n kube-system | grep metrics
```

Wait for it to show `1/1 Running`, then retry the load test.

### HPA fighting manual scale commands

The HPA will immediately undo any manual scale if it disagrees with the desired replica count.
Always delete the HPA first, scale manually, then reapply:

```bash
kubectl delete hpa backend-hpa
kubectl scale deployment backend --replicas=1
kubectl apply -f k8s/hpa.yaml
```

### metrics-server not working after cluster restart

```bash
minikube addons disable metrics-server
minikube addons enable metrics-server
```

---

## Key concepts reference

| Concept           | What it is                                                                 |
|-------------------|----------------------------------------------------------------------------|
| Pod               | Smallest deployable unit — one or more containers sharing a network        |
| Deployment        | Manages stateless app pods — desired count, rolling updates, rollbacks     |
| ReplicaSet        | Ensures a specified number of pod replicas are always running              |
| Service           | Stable network endpoint — load balances across all matching pods           |
| ConfigMap         | Non-sensitive key-value configuration injected into pods                   |
| Secret            | Sensitive configuration — base64 encoded, should be encrypted in production|
| HPA               | Automatically adjusts replica count based on CPU or memory metrics         |
| StatefulSet       | Like Deployment but for stateful apps — stable identity and storage per pod|
| Ingress           | HTTP routing rules — maps domains and paths to backend Services            |
| PersistentVolume  | Storage that outlives pods — survives restarts and replacements            |
| etcd              | Key-value store — the single source of truth for all cluster state         |
| kubelet           | Agent on each node — receives instructions and manages pod lifecycle       |
| kube-proxy        | Handles networking rules on each node — makes Services work                |
| Control Plane     | The brain of the cluster — API server, scheduler, controller manager, etcd |
