#!/bin/bash

# Setup for Question 18: Create a NodePort service

# Create the networking namespace if it doesn't exist already
if ! kubectl get namespace networking &> /dev/null; then
    kubectl create namespace networking
fi

# Delete any existing service with the same name
kubectl delete service public-web -n networking --ignore-not-found=true

# Create a deployment to be exposed by the NodePort service
kubectl delete deployment web-frontend -n networking --ignore-not-found=true
cat <<EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web-frontend
  namespace: networking
spec:
  replicas: 3
  selector:
    matchLabels:
      app: web-frontend
  template:
    metadata:
      labels:
        app: web-frontend
    spec:
      containers:
      - name: nginx
        image: nginx
        ports:
        - containerPort: 8080
        # nginx listens on 80 by default; serve on 8080 so the Service's targetPort works.
        command: ["/bin/sh", "-c"]
        args:
        - |
          echo 'server { listen 8080; location / { default_type text/plain; return 200 "web-frontend"; } }' > /etc/nginx/conf.d/default.conf
          exec nginx -g 'daemon off;'
EOF

echo "Setup complete for Question 18: Created deployment 'web-frontend' for the NodePort service"
exit 0 