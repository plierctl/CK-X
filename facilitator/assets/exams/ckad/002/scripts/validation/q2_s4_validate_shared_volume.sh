#!/bin/bash
set -o pipefail
kubectl get pod multi-container-pod -n multi-container -o json | jq -e '
  . as $pod | any(.spec.volumes[]?; .name == "log-volume") and
  all(["main-container","sidecar-container"][]; . as $name |
    any($pod.spec.containers[]?; .name == $name and any(.volumeMounts[]?; .name == "log-volume" and .mountPath == "/var/shared-logs" and (.subPath // "") == "" and (.subPathExpr // "") == "" and (.readOnly // false) == false)))
' >/dev/null
