const express = require('express');
const app = express();

const PORT        = process.env.PORT        || 3000;
const APP_VERSION = process.env.APP_VERSION || 'v1';
const POD_NAME    = process.env.HOSTNAME    || 'local-dev';

app.use(express.json());

// ─── Health ────────────────────────────────────────────────────────────────
// Used by Kubernetes liveness + readiness probes.
// If this returns non-2xx, K8s will restart (liveness) or remove from
// load balancer (readiness) the pod automatically.
app.get('/api/health', (req, res) => {
    res.json({
        status:  'healthy',
        pod:     POD_NAME,
        version: APP_VERSION,
    });
});

// ─── Version ───────────────────────────────────────────────────────────────
// Used during the rolling update demo.
// Watch responses shift from v1 → v2 while Kubernetes gradually replaces pods.
app.get('/api/version', (req, res) => {
    res.json({
        version: APP_VERSION,
        pod:     POD_NAME,
        message: APP_VERSION === 'v2'
            ? 'Hello from the NEW version (v2)!'
            : 'Hello from the original version (v1).',
    });
});

// ─── Items ─────────────────────────────────────────────────────────────────
// Used to demonstrate load balancing.
// Hit this endpoint multiple times — notice different "servedBy" pod names,
// proving the Service is distributing requests across all replicas.
app.get('/api/items', (req, res) => {
    res.json({
        items:     ['item-alpha', 'item-beta', 'item-gamma'],
        servedBy:  POD_NAME,
        version:   APP_VERSION,
        timestamp: new Date().toISOString(),
    });
});

// ─── Stress ────────────────────────────────────────────────────────────────
// Used to trigger the Horizontal Pod Autoscaler (HPA) demo.
// Runs a CPU-intensive busy-loop for 500ms per request.
// Run load-test.sh to hammer this endpoint and watch HPA scale pods up.
app.get('/api/stress', (req, res) => {
    const end = Date.now() + 500;
    while (Date.now() < end) {}
    res.json({
        done:    true,
        pod:     POD_NAME,
        version: APP_VERSION,
    });
});

// ─── Start ─────────────────────────────────────────────────────────────────
app.listen(PORT, () => {
    console.log(`[${APP_VERSION}] App running on port ${PORT} | Pod: ${POD_NAME}`);
});