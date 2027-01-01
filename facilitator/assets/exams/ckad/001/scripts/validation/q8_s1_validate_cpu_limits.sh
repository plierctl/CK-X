#!/bin/bash
# Question 8, step 1: the container causing the load has a CPU limit.
# Any limit counts here. The exact values are graded in step 2.
source "$(dirname "$0")/common.sh"

target pod logging-pod -n troubleshooting

cpu_limit=$(field '.spec.containers[?(@.name=="cpu-consumer")].resources.limits.cpu')
if [ -z "$cpu_limit" ]; then
  echo "❌ The container causing the high CPU usage has no CPU limit"
  exit 1
fi

finish
