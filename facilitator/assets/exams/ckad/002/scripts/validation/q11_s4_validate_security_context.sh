#!/bin/bash
set -o pipefail
kubectl get pod secure-app -n security -o json | jq -e '
  (.spec.containers | length > 0) and all(.spec.containers[]; .securityContext |
  .runAsNonRoot == true and .readOnlyRootFilesystem == true and
  ((.capabilities.drop // []) | index("ALL") != null) and
  ((.capabilities.add // []) | length == 0))
' >/dev/null || { echo "Expected non-root, read-only filesystem and all capabilities dropped"; exit 1; }
