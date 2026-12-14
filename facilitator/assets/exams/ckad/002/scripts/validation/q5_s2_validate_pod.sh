#!/bin/bash
# Expected the nginx image
resource=$(kubectl get pod probes-pod -n observability -o json) || exit 1

if ! jq -e '
    any(.spec.containers[]?; (.image | test("^(docker\\.io/(library/)?|index\\.docker\\.io/library/|library/)?nginx(:latest)?$")))
' <<< "$resource" >/dev/null; then
    echo "Expected the nginx image"
    jq -c '[.spec.containers[]? | {name, image}]' <<< "$resource" >&2
    exit 1
fi
