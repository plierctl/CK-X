#!/bin/bash
# Expected container-level non-root enforcement, read-only filesystem and all capabilities dropped without additions
resource=$(kubectl get pod secure-app -n security -o json) || exit 1

if ! jq -e '
    (.spec.containers | length > 0) and
    all(.spec.containers[]; .securityContext |
      .runAsNonRoot == true and
      .readOnlyRootFilesystem == true and
      ((.capabilities.drop // []) | index("ALL") != null) and
      ((.capabilities.add // []) | length == 0))
' <<< "$resource" >/dev/null; then
    echo "Expected container-level non-root enforcement, read-only filesystem and all capabilities dropped without additions"
    jq -c '[.spec.containers[]? | {name, securityContext}]' <<< "$resource" >&2
    exit 1
fi
