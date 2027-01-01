#!/bin/bash
set -o pipefail
# Accept envFrom, explicit key references, or a combination. Explicit env entries override envFrom.
kubectl get pod app-pod -n configuration -o json | jq -e '
  any(.spec.containers[]; . as $c |
    all(["DB_HOST","DB_PORT","DB_NAME"][]; . as $key |
      [ $c.env[]? | select(.name == $key) ] as $explicit |
      if ($explicit | length) > 0 then
        ($explicit | length) == 1 and
        $explicit[0].valueFrom.configMapKeyRef.name == "app-config" and
        $explicit[0].valueFrom.configMapKeyRef.key == $key
      else
        # A later envFrom source can override the value, so reject ambiguous ones.
        # app-secret is safe: the question gives it only DB_USER and DB_PASSWORD.
        ([ $c.envFrom[]? | select((.prefix // "") == "" and .secretRef.name != "app-secret") ] | last | .configMapRef.name) == "app-config"
      end))
' >/dev/null || { echo "Expected DB_HOST, DB_PORT and DB_NAME sourced from app-config"; exit 1; }
