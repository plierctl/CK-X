#!/bin/bash

# Setup for question 3. Running it again resets the question.
kubectl delete namespace bakery --ignore-not-found
kubectl create namespace bakery

kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders
  namespace: bakery
spec:
  replicas: 1
  selector:
    matchLabels:
      app: orders
  template:
    metadata:
      labels:
        app: orders
    spec:
      terminationGracePeriodSeconds: 1
      containers:
      - name: app
        image: busybox:1.36
        command: ["sh", "-c", "while true; do echo \"order received $(date +%s)\" >> /var/log/app/orders.log; sleep 2; done"]
        volumeMounts:
        - name: logs
          mountPath: /var/log/app
      volumes:
      - name: logs
        emptyDir: {}
EOF
