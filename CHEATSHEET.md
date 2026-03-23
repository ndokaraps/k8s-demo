<p align="center">
  <img
    src="https://cdn.brandfetch.io/idJMXjfNh8/w/400/h/400/theme/dark/icon.png?c=1bxid64Mup7aczewSAYMX&t=1693285846319"
    alt="Kubernetes"
    width="80"
  />
</p>

# kubectl Cheat Sheet

Quick reference for all kubectl commands used in the Kubernetes Orchestration demo
and beyond. All demo-specific commands are marked with 🎯.

---

## Cluster info

```bash
# Show cluster endpoint and core services
kubectl cluster-info

# Show all nodes in the cluster and their status
kubectl get nodes

# Show detailed info about a specific node
kubectl describe node <node-name>

# Show everything running in the default namespace
kubectl get all

# Show everything in all namespaces
kubectl get all -A
```

---

## Namespaces

```bash
# List all namespaces
kubectl get namespaces

# Show all pods across all namespaces
kubectl get pods -A

# Run any command in a specific namespace
kubectl get pods -n kube-system

# Set a default namespace for your session
kubectl config set-context --current --namespace=<namespace>
```

---

## Pods

```bash
# List all pods in the current namespace
🎯 kubectl get pods

# List pods with extra info (node, IP address)
kubectl get pods -o wide

# Watch pods update in real time
🎯 watch kubectl get pods

# Show detailed info about a pod (events, conditions, volumes)
kubectl describe pod <pod-name>

# Stream live logs from a pod
kubectl logs -f <pod-name>

# Show logs from a previously crashed container
kubectl logs <pod-name> --previous

# Execute a command inside a running pod
kubectl exec <pod-name> -- <command>

# Open an interactive shell inside a pod
kubectl exec -it <pod-name> -- /bin/sh

# Check an environment variable inside a pod
🎯 kubectl exec <pod-name> -- printenv APP_VERSION

# Delete a pod (it will be recreated by the ReplicaSet)
🎯 kubectl delete pod <pod-name>

# Delete all pods matching a label (they will all be recreated)
kubectl delete pods -l app=backend
```

---

## Deployments

```bash
# List all deployments
kubectl get deployments

# Show detailed info about a deployment
kubectl describe deployment <deployment-name>

# Scale a deployment to a specific number of replicas
🎯 kubectl scale deployment backend --replicas=3

# Scale back down
🎯 kubectl scale deployment backend --replicas=1

# Update the image of a running deployment (triggers rolling update)
🎯 kubectl set image deployment/backend backend=backend:v2

# Watch the rollout progress
🎯 kubectl rollout status deployment/backend

# Pause a rollout mid-way
kubectl rollout pause deployment/backend

# Resume a paused rollout
kubectl rollout resume deployment/backend

# Roll back to the previous version
🎯 kubectl rollout undo deployment/backend

# Roll back to a specific revision number
kubectl rollout undo deployment/backend --to-revision=1

# Show rollout history
🎯 kubectl rollout history deployment/backend

# Restart all pods in a deployment (rolling restart, zero downtime)
kubectl rollout restart deployment/backend
```

---

## ReplicaSets

```bash
# List all ReplicaSets
kubectl get replicasets

# Show detailed info (useful after a rolling update to see old + new RS)
kubectl describe replicaset <replicaset-name>
```

---

## Services

```bash
# List all services
🎯 kubectl get services

# Show detailed info about a service (endpoints, selectors)
kubectl describe service backend-service

# Get the URL of a service (Minikube only)
🎯 minikube service backend-service --url

# Open the service in a browser (Minikube only)
minikube service backend-service
```

---

## ConfigMaps

```bash
# List all ConfigMaps
kubectl get configmaps

# Show the contents of a ConfigMap
kubectl describe configmap backend-config

# Apply a ConfigMap change
🎯 kubectl apply -f k8s/configmap.yaml
```

---

## Secrets

```bash
# List all Secrets
kubectl get secrets

# Show metadata about a Secret (values are hidden)
kubectl describe secret <secret-name>

# Decode a Secret value
kubectl get secret <secret-name> -o jsonpath="{.data.KEY}" | base64 --decode

# Create a Secret from the command line (without a YAML file)
kubectl create secret generic my-secret \
  --from-literal=username=admin \
  --from-literal=password=secretpassword
```

---

## Horizontal Pod Autoscaler (HPA)

```bash
# List all HPAs
kubectl get hpa

# Watch HPA metrics update in real time
🎯 watch kubectl get hpa

# Show detailed info about an HPA (current metrics, recent events)
🎯 kubectl describe hpa backend-hpa

# Apply the HPA manifest
🎯 kubectl apply -f k8s/hpa.yaml

# Delete the HPA (required before manually scaling down)
🎯 kubectl delete hpa backend-hpa
```

---

## Applying and deleting manifests

```bash
# Apply a single manifest file
kubectl apply -f k8s/deployment.yaml

# Apply all manifests in a folder
kubectl apply -f k8s/

# Apply all manifests except the examples folder
kubectl apply -f k8s/configmap.yaml -f k8s/deployment.yaml -f k8s/service.yaml -f k8s/hpa.yaml

# Delete resources defined in a manifest file
kubectl delete -f k8s/deployment.yaml

# Delete a resource by type and name
kubectl delete deployment backend
kubectl delete service backend-service
kubectl delete hpa backend-hpa
```

---

## Resource usage (requires metrics-server)

```bash
# Show CPU and memory usage of all nodes
kubectl top nodes

# Show CPU and memory usage of all pods
kubectl top pods

# Watch pod resource usage in real time
watch kubectl top pods
```

---

## Inspecting resources in detail

```bash
# Output full YAML definition of any resource
kubectl get deployment backend -o yaml
kubectl get pod <pod-name> -o yaml
kubectl get service backend-service -o yaml

# Extract a specific field using jsonpath
kubectl get pod <pod-name> -o jsonpath="{.status.podIP}"

# List all pod names only
kubectl get pods -o name

# Get the first pod name (useful in scripts)
kubectl get pods -o name | head -1
```

---

## Events and debugging

```bash
# Show recent cluster events (great for diagnosing failures)
kubectl get events

# Show events sorted by time
kubectl get events --sort-by='.lastTimestamp'

# Show events for a specific pod
kubectl describe pod <pod-name> | grep -A 10 Events

# Check why a pod is in a bad state
kubectl describe pod <pod-name>
```

---

## Minikube-specific commands

```bash
# Start Minikube
minikube start --cpus=4 --memory=3500

# Stop Minikube (preserves state)
minikube stop

# Delete the cluster entirely (clean slate)
minikube delete

# Check Minikube status
minikube status

# List available addons
minikube addons list

# Enable an addon
minikube addons enable metrics-server

# Disable an addon
minikube addons disable metrics-server

# Point your Docker CLI at Minikube's internal daemon
eval $(minikube docker-env)

# Revert Docker CLI back to your local daemon
eval $(minikube docker-env --unset)

# SSH into the Minikube node
minikube ssh

# Open the Minikube Kubernetes dashboard in a browser
minikube dashboard
```

---

## Useful one-liners

```bash
# Delete all pods in the current namespace (they will all be recreated)
kubectl delete pods --all

# Force delete a stuck pod immediately
kubectl delete pod <pod-name> --grace-period=0 --force

# Restart an entire deployment with zero downtime
kubectl rollout restart deployment/backend

# Watch multiple resources at once
watch "kubectl get pods && echo '' && kubectl get hpa"

# Get all pod names as a list
kubectl get pods -o jsonpath="{.items[*].metadata.name}"

# Exec into the first pod returned by kubectl
kubectl exec -it $(kubectl get pods -o name | head -1 | sed 's/pod\///') -- /bin/sh

# Encode a string to base64 (for creating Secrets)
echo -n "mypassword" | base64

# Decode a base64 string
echo "bXlwYXNzd29yZA==" | base64 --decode
```

---

## Common pod status meanings

| Status               | What it means                                                          |
|----------------------|------------------------------------------------------------------------|
| `Pending`            | Pod accepted but not yet scheduled to a node                          |
| `ContainerCreating`  | Pod scheduled, image is being pulled or container is starting         |
| `Running`            | All containers are running                                            |
| `1/1`                | 1 of 1 containers are ready (readiness probe passing)                 |
| `0/1`                | Container running but readiness probe failing — not in load balancer  |
| `CrashLoopBackOff`   | Container keeps crashing — check logs with `kubectl logs <pod-name>`  |
| `ImagePullBackOff`   | Cannot pull the image — wrong name, tag, or imagePullPolicy           |
| `Terminating`        | Pod is being gracefully shut down                                     |
| `OOMKilled`          | Container exceeded its memory limit and was killed                    |
| `Error`              | Container exited with a non-zero exit code                            |
| `Completed`          | Container ran to completion successfully (normal for Jobs)            |

---

## Rolling update strategy reference

```yaml
strategy:
  type: RollingUpdate
  rollingUpdate:
    maxSurge: 1        # allow 1 extra pod above desired count during update
    maxUnavailable: 0  # never drop below desired count during update
                       # combined: always spin up new before taking down old = zero downtime
```

| Field            | Effect                                                               |
|------------------|----------------------------------------------------------------------|
| `maxSurge: 0`    | Never create extra pods — update in place (causes brief downtime)   |
| `maxSurge: 1`    | Create 1 new pod before removing 1 old pod                          |
| `maxSurge: 50%`  | Create up to 50% extra pods at once (faster rollout)                |
| `maxUnavailable: 0` | Never reduce available pods below desired count (zero downtime)  |
| `maxUnavailable: 1` | Allow 1 pod to be unavailable during rollout (faster, brief risk)|

---

## HPA scaling formula

```
desiredReplicas = ceil(currentReplicas × (currentUtilization / targetUtilization))
```

**Example:** 2 pods running at 80% CPU, target is 50%
```
desiredReplicas = ceil(2 × (80 / 50)) = ceil(3.2) = 4 pods
```

HPA polls metrics every **15 seconds**.  
Scale-up happens after **1–2 polling cycles** (~15–30 seconds).  
Scale-down has a **5 minute cooldown** to prevent thrashing.

---

## kubectl shortcuts

| Long form                  | Short form  |
|----------------------------|-------------|
| `kubectl get pods`         | `kubectl get po` |
| `kubectl get services`     | `kubectl get svc` |
| `kubectl get deployments`  | `kubectl get deploy` |
| `kubectl get replicasets`  | `kubectl get rs` |
| `kubectl get namespaces`   | `kubectl get ns` |
| `kubectl get configmaps`   | `kubectl get cm` |
| `kubectl get horizontalpodautoscalers` | `kubectl get hpa` |
| `-n kube-system`           | `-n kube-system` (no shortcut) |
| `--all-namespaces`         | `-A` |
| `--output yaml`            | `-o yaml` |
| `--output wide`            | `-o wide` |
