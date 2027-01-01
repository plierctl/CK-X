#!/bin/bash
# Question 11, step 2: the container runs "sleep 3600" in busybox:1.36
source "$(dirname "$0")/common.sh"

target pod secure-app -n security
container=.spec.containers[0]

check "image" "busybox:1.36" "$(image_field $container.image)"

# The command can be split between command and args, so join them before comparing.
full_command="$(field "$container.command[*]") $(field "$container.args[*]")"
full_command=$(echo $full_command)  # unquoted on purpose: removes extra spaces

case "$full_command" in
  "sleep 3600" | "/bin/sleep 3600") ;;
  "sh -c sleep 3600" | "/bin/sh -c sleep 3600") ;;
  "sh -c exec sleep 3600" | "/bin/sh -c exec sleep 3600") ;;
  *)
    echo "❌ command: expected 'sleep 3600', found '$full_command'"
    failed=1
    ;;
esac

finish
