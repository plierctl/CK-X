#!/bin/bash
# Expected effective UID 1000 for every application container
resource=$(kubectl get pod secure-app -n security -o json) || exit 1

if ! jq -e '
    .spec as $s |
    ($s.containers | length > 0) and
    all($s.containers[];
      (.securityContext.runAsUser // $s.securityContext.runAsUser) == 1000)
' <<< "$resource" >/dev/null; then
    echo "Expected effective UID 1000 for every application container"
    jq -c '{podUID: .spec.securityContext.runAsUser, containers: [.spec.containers[]? | {name, runAsUser: .securityContext.runAsUser}]}' <<< "$resource" >&2
    exit 1
fi
