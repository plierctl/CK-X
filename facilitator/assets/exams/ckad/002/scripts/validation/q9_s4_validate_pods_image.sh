#!/bin/bash
# Expected nginx:1.19 in the Deployment Pod template
resource=$(kubectl get deployment broken-deployment -n troubleshooting -o json) || exit 1

if ! jq -e '
    any(.spec.template.spec.containers[]?;
      .image | test("^(docker\\.io/(library/)?|index\\.docker\\.io/library/|library/)?nginx:1\\.19$"))
' <<< "$resource" >/dev/null; then
    echo "Expected nginx:1.19 in the Deployment Pod template"
    jq -c '[.spec.template.spec.containers[]? | {name, image}]' <<< "$resource" >&2
    exit 1
fi
