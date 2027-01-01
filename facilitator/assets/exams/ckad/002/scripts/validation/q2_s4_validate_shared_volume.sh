#!/bin/bash
# Question 2, step 4: both containers mount log-volume at /var/shared-logs
source "$(dirname "$0")/common.sh"

target pod multi-container-pod -n multi-container

check "volume" "log-volume" "$(field '.spec.volumes[?(@.name=="log-volume")].name')"

for container in main-container sidecar-container; do
  mount=".spec.containers[?(@.name==\"$container\")].volumeMounts[?(@.mountPath==\"/var/shared-logs\")]"

  check "$container: volume at /var/shared-logs" "log-volume" "$(field "$mount.name")"
  # With a subPath the containers could see different folders, so the volume would not be shared.
  check "$container: subPath" "" "$(field "$mount.subPath")$(field "$mount.subPathExpr")"
done

# The loop leaves $mount on the sidecar. It writes the log, so its mount must not be read-only.
if [ "$(field "$mount.readOnly")" = "true" ]; then
  echo "❌ sidecar-container: the mount is read-only"
  failed=1
fi

finish
