#!/bin/bash
# Question 5, step 4: readiness probe sends HTTP GET / to port 80, starting after 5s, every 3s
source "$(dirname "$0")/common.sh"

target pod probes-pod -n observability
probe=.spec.containers[0].readinessProbe

check "image" "nginx" "$(image_field .spec.containers[0].image)"
check "path" "/" "$(field $probe.httpGet.path)"
check "scheme" "HTTP" "$(field $probe.httpGet.scheme)"
check "port" "80" "$(probe_port_field $probe.httpGet.port)"
check "initialDelaySeconds" "5" "$(field $probe.initialDelaySeconds)"
check "periodSeconds" "3" "$(field $probe.periodSeconds)"

finish
