#!/bin/bash
set -o pipefail
kubectl get pod health-pod -n workloads -o json | jq -e 'any(.spec.containers[]; . as $c | (.image == "nginx" or .image == "nginx:latest" or .image == "docker.io/library/nginx:latest") and (.readinessProbe as $p | $p.periodSeconds == 10 and ($p.tcpSocket.port == 80 or any($c.ports[]?; .name == $p.tcpSocket.port and .containerPort == 80))))' >/dev/null || { echo "Incorrect nginx readinessProbe configuration"; exit 1; }
