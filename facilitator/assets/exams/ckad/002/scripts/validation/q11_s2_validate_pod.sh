#!/bin/bash
set -o pipefail
kubectl get pod secure-app -n security -o json | jq -e '
  any(.spec.containers[]; .image == "busybox:1.36" and
  ((.command // []) + (.args // []) == ["sleep","3600"]))
' >/dev/null || { echo "Expected busybox:1.36 running sleep 3600"; exit 1; }
