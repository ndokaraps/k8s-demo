#!/bin/bash
# ============================================================
#  DEMO COMMANDS — run each block manually during the talk
#  Keep this open in a terminal tab as your reference.
# ============================================================

APP_URL=$(minikube service backend-service --url 2>/dev/null)


# ────────────────────────────────────────────────────────────
# SECTION 1 — Cluster overview
# ────────────────────────────────────────────────────────────

kubectl cluster-info
kubectl get nodes
kubectl get all
kubectl get pods


# ────────────────────────────────────────────────────────────
# SECTION 2 — Manual scaling
# ────────────────────────────────────────────────────────────

# Open Terminal 1 and leave this running before you scale:
#   watch kubectl get pods

kubectl scale deployment backend --replicas=3

# Prove load balancing — notice different "servedBy" values
for i in $(seq 1 9); do
  curl -s "$APP_URL/api/items" | grep servedBy
done


# ────────────────────────────────────────────────────────────
# SECTION 3 — Self-healing
# ────────────────────────────────────────────────────────────

# Terminal 1 should still be showing: watch kubectl get pods

kubectl get pods

# Copy an actual pod name from above and replace <pod-name>
kubectl delete pod <pod-name>

# Watch Terminal 1 — deleted pod disappears, replacement appears within ~5 seconds

# Optional: prove zero downtime while deleting pods
while true; do curl -s "$APP_URL/api/health" | grep status; sleep 0.5; done


# ────────────────────────────────────────────────────────────
# SECTION 4 — Rolling update
# ────────────────────────────────────────────────────────────

# Terminal 1: watch kubectl get pods
# Terminal 2: start this version watcher BEFORE triggering the update
while true; do curl -s "$APP_URL/api/version" | grep -E '"version"|"pod"'; echo "---"; sleep 0.5; done

# Terminal 3: trigger the rolling update
kubectl set image deployment/backend backend=backend:v2
kubectl rollout status deployment/backend

# Watch Terminal 2 responses gradually shift from v1 → v2 with no errors

# Rollback
kubectl rollout undo deployment/backend
kubectl rollout status deployment/backend

# Show history
kubectl rollout history deployment/backend


# ────────────────────────────────────────────────────────────
# SECTION 5 — Auto-scaling with HPA
# ────────────────────────────────────────────────────────────

# Scale back to 1 first so the effect is visible
kubectl scale deployment backend --replicas=1

# Terminal 1: watch kubectl get hpa
# Terminal 2: ./scripts/load-test.sh

kubectl describe hpa backend-hpa