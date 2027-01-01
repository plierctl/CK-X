#!/bin/bash
# Question 5, step 3: liveness probe sends HTTP GET / to port 80, starting after 10s, every 5s
source "$(dirname "$0")/common.sh"

target pod probes-pod -n observability
probe=.spec.containers[0].livenessProbe

check "image" "nginx" "$(image_field .spec.containers[0].image)"
check "path" "/" "$(field $probe.httpGet.path)"
check "scheme" "HTTP" "$(field $probe.httpGet.scheme)"
check "port" "80" "$(probe_port_field $probe.httpGet.port)"
check "initialDelaySeconds" "10" "$(field $probe.initialDelaySeconds)"
check "periodSeconds" "5" "$(field $probe.periodSeconds)"

finish
