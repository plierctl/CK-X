#!/bin/bash
# Question 2, step 2: one agent is ready on every node
source "$(dirname "$0")/common.sh"

target daemonset node-agent -n fleet

nodes=$(kubectl get nodes --no-headers | wc -l | tr -d ' ')
check "ready Pods, one per node" "$nodes" "$(field .status.numberReady)"

finish
