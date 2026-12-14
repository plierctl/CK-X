#!/bin/bash
# Expected log-volume mounted at /var/shared-logs in both containers; sidecar mount must be writable
resource=$(kubectl get pod multi-container-pod -n multi-container -o json) || exit 1

if ! jq -e '
    . as $pod |
    any(.spec.volumes[]?; .name == "log-volume") and
    all(["main-container", "sidecar-container"][]; . as $name |
      any($pod.spec.containers[]?;
        .name == $name and
        any(.volumeMounts[]?;
          .name == "log-volume" and
          .mountPath == "/var/shared-logs" and
          (.subPath // "") == "" and
          (.subPathExpr // "") == "" and
          ($name == "main-container" or (.readOnly // false) == false))))
' <<< "$resource" >/dev/null; then
    echo "Expected log-volume mounted at /var/shared-logs in both containers; sidecar mount must be writable"
    jq -c '{volumes: .spec.volumes, containers: [.spec.containers[]? | {name, volumeMounts}]}' <<< "$resource" >&2
    exit 1
fi
