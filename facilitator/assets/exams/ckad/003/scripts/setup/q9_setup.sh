#!/bin/bash

# Setup for question 9. Running it again resets the question.
kubectl delete namespace imports --ignore-not-found
kubectl create namespace imports
rm -rf /tmp/exam/q9
mkdir -p /tmp/exam/q9

kubectl apply -f - <<'EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: worker-script
  namespace: imports
data:
  run.sh: |
    batch=1
    while true; do
      if [ "$(hostname | cut -d- -f2)" = "c" ] && [ "$batch" = 7 ]; then
        echo "batch $batch: checksum mismatch"
      else
        echo "batch $batch: ok"
      fi
      [ "$batch" -lt 20 ] && batch=$((batch + 1)) || sleep 3600
    done
EOF

for letter in a b c d; do
  kubectl apply -f - <<EOF
apiVersion: v1
kind: Pod
metadata:
  name: worker-$letter
  namespace: imports
  labels:
    tier: worker
spec:
  terminationGracePeriodSeconds: 1
  containers:
  - name: worker
    image: busybox:1.36
    command: ["sh", "/scripts/run.sh"]
    volumeMounts:
    - name: scripts
      mountPath: /scripts
  volumes:
  - name: scripts
    configMap:
      name: worker-script
EOF
done
