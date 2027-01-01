#!/bin/bash
# Question 12, step 2: liveness probe sends HTTP GET / to port 80 every 15 seconds
source "$(dirname "$0")/common.sh"

target pod health-pod -n workloads
probe=.spec.containers[0].livenessProbe

check "image" "nginx" "$(image_field .spec.containers[0].image)"
check "path" "/" "$(field $probe.httpGet.path)"
check "scheme" "HTTP" "$(field $probe.httpGet.scheme)"
check "port" "80" "$(probe_port_field $probe.httpGet.port)"
check "periodSeconds" "15" "$(field $probe.periodSeconds)"

finish
