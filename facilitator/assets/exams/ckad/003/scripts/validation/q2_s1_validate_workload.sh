#!/bin/bash
# Question 2, step 1: the right kind of workload runs the agent
source "$(dirname "$0")/common.sh"

target daemonset node-agent -n fleet

check "image" "busybox:1.36" "$(image_field .spec.template.spec.containers[0].image)"

finish
