#!/bin/bash
set -o pipefail
kubectl get pod health-pod -n workloads -o json | jq -e 'any(.spec.containers[]; . as $c | (.image == "nginx" or .image == "nginx:latest" or .image == "docker.io/library/nginx:latest") and (.livenessProbe as $p | $p.httpGet.path == "/" and $p.periodSeconds == 15 and ($p.httpGet.port == 80 or any($c.ports[]?; .name == $p.httpGet.port and .containerPort == 80))))' >/dev/null || { echo "Incorrect nginx livenessProbe configuration"; exit 1; }
