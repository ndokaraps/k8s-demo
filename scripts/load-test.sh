#!/bin/bash

# Usage: ./scripts/load-test.sh <APP_URL>
# Example: ./scripts/load-test.sh http://127.0.0.1:62632

APP_URL=$1

if [ -z "$APP_URL" ]; then
  echo "ERROR: No URL provided."
  echo "Usage: ./scripts/load-test.sh <APP_URL>"
  echo "Get your URL from the tunnel tab (Tab 1)."
  exit 1
fi

echo "================================================"
echo " HPA Load Test"
echo "================================================"
echo ""
echo " Hammering: $APP_URL/api/stress"
echo ""
echo " Watch HPA react in another terminal:"
echo "   watch kubectl get hpa"
echo ""
echo " Watch pods scale up:"
echo "   watch kubectl get pods"
echo ""
echo " Press Ctrl+C to stop."
echo " After stopping, wait ~60s to watch pods scale back down."
echo ""

while true; do
  for i in 1 2 3 4 5; do
    curl -s "$APP_URL/api/stress" > /dev/null &
  done
  sleep 0.1
done