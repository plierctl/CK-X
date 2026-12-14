#!/bin/bash
set -o pipefail
kubectl get pod secure-app -n security -o json | jq -e '
  .spec as $s | ($s.containers | length > 0) and
  all($s.containers[]; (.securityContext.runAsUser // $s.securityContext.runAsUser) == 1000)
' >/dev/null || { echo "Effective container UID must be 1000"; exit 1; }
