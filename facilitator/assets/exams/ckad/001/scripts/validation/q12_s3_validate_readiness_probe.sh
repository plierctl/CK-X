#!/bin/bash
# Question 12, step 3: readiness probe opens a TCP connection to port 80 every 10 seconds
source "$(dirname "$0")/common.sh"

target pod health-pod -n workloads
probe=.spec.containers[0].readinessProbe

check "image" "nginx" "$(image_field .spec.containers[0].image)"
check "port" "80" "$(probe_port_field $probe.tcpSocket.port)"
check "periodSeconds" "10" "$(field $probe.periodSeconds)"

finish
