#!/bin/bash
set -o pipefail
kubectl get pod probes-pod -n observability -o json | jq -e '
  any(.spec.containers[]; . as $c | .livenessProbe as $p |
    $p.httpGet.path == "/" and $p.initialDelaySeconds == 10 and $p.periodSeconds == 5 and
    ($p.httpGet.port == 80 or any($c.ports[]?; .name == $p.httpGet.port and .containerPort == 80)))
' >/dev/null || { echo "Incorrect liveness probe"; exit 1; }
