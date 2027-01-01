#!/bin/bash
# Small helpers shared by the graders in this folder. A grader reads like this:
#
#   source "$(dirname "$0")/common.sh"
#   target pod my-pod -n my-namespace              # what is being graded
#   check "image" "nginx" "$(field .spec.containers[0].image)"
#   finish                                         # pass only if every check passed

failed=0

# Choose the resource to grade. Fails the step straight away if it does not exist.
target() {
  TARGET=("$@")
  if ! kubectl get "${TARGET[@]}" > /dev/null; then
    echo "❌ Not found: $*"
    exit 1
  fi
}

# Print one field of the target, written as a kubectl jsonpath. Prints nothing if it is not set.
field() {
  kubectl get "${TARGET[@]}" -o jsonpath="{$1}"
}

# Like field, but for an image: "docker.io/library/nginx:latest" is printed as "nginx".
# Each line removes a part only if it is there, so a short name like "nginx" is unchanged.
image_field() {
  local image
  image=$(field "$1")
  image=${image#docker.io/}   # "#" removes from the start
  image=${image#library/}
  echo "${image%:latest}"     # "%" removes from the end
}

# Like field, but for a probe port in the first container.
# A probe may use a port's name instead of its number, so look the number up if needed.
probe_port_field() {
  local port
  port=$(field "$1")
  if [[ -n "$port" && ! "$port" =~ ^[0-9]+$ ]]; then
    port=$(field ".spec.containers[0].ports[?(@.name==\"$port\")].containerPort")
  fi
  echo "$port"
}

# check <what> <expected> <actual>
check() {
  if [ "$2" = "$3" ]; then
    echo "✅ $1: '$3'"
  else
    echo "❌ $1: expected '$2', found '$3'"
    failed=1
  fi
}

# Check that the target Deployment has finished rolling out with this many Pods.
check_rollout() {
  check "observedGeneration" "$(field .metadata.generation)" "$(field .status.observedGeneration)"
  check "current replicas" "$1" "$(field .status.replicas)"
  check "updated replicas" "$1" "$(field .status.updatedReplicas)"
  check "available replicas" "$1" "$(field .status.availableReplicas)"
}

finish() {
  exit "$failed"
}
