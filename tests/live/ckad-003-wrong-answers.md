# Wrong answers for CKAD 003

Plausible mistakes that must not earn the points for the grader named in the heading.
`scripts/live-test-exam.sh` runs each block against a fresh setup of the question.

## Question 2: q2_s3_validate_host_logs.sh
The node folder is mounted, but writable.
```bash
kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: DaemonSet
metadata: {name: node-agent, namespace: fleet}
spec:
  selector: {matchLabels: {app: a}}
  template:
    metadata: {labels: {app: a}}
    spec:
      containers:
      - name: agent
        image: busybox:1.36
        command: ["sleep", "infinity"]
        volumeMounts: [{name: l, mountPath: /host/log}]
      volumes: [{name: l, hostPath: {path: /var/log}}]
EOF
```

## Question 2: q2_s1_validate_workload.sh
A Deployment does not guarantee one Pod per node.
```bash
kubectl create deployment node-agent -n fleet --image=busybox:1.36 --replicas=2 -- sleep infinity
```

## Question 3: q3_s1_validate_sidecar.sh
A normal second container does not start before the app.
```bash
kubectl patch deployment orders -n bakery --patch '
spec:
  template:
    spec:
      containers:
      - name: log-tail
        image: busybox:1.36
        command: ["tail", "-F", "/var/log/app/orders.log"]
        volumeMounts: [{name: logs, mountPath: /var/log/app}]
'
```

## Question 4: q4_s3_validate_traffic.sh
The canary runs, but the Service still selects only the stable Pods.
```bash
kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: {name: storefront-canary, namespace: market}
spec:
  selector: {matchLabels: {app: storefront, track: canary}}
  template:
    metadata: {labels: {app: storefront, track: canary}}
    spec: {containers: [{name: web, image: "nginx:1.27-alpine"}]}
EOF
kubectl scale deployment storefront-stable -n market --replicas=4
```

## Question 5: q5_s3_validate_rollback.sh
This goes back too far, to revision 1.
```bash
kubectl rollout undo deployment/invoice -n finance --to-revision=1
kubectl rollout status deployment/invoice -n finance --timeout=60s
```

## Question 6: q6_s2_validate_base.sh
The base was edited instead of overridden.
```bash
mkdir -p /tmp/exam/q6/overlays/prod
sed -i 's/replicas: 1/replicas: 3/; s/1.26-alpine/1.27-alpine/' /tmp/exam/q6/base/deployment.yaml
printf 'resources: ["../../base"]\nnamespace: catalog-prod\nnamePrefix: prod-\n' > /tmp/exam/q6/overlays/prod/kustomization.yaml
```

## Question 8: q8_s2_validate_config.sh
The value is typed in, not read from the ConfigMap.
```bash
kubectl set env deployment/notifier -n alerts SMTP_HOST=smtp.internal.example.com
```

## Question 9: q9_s2_validate_label.sh
All workers are labelled.
```bash
kubectl label pod -n imports -l tier=worker quarantine=true
```

## Question 10: q10_s3_validate_denied.sh
The role also allows listing ConfigMaps.
```bash
kubectl create serviceaccount inventory-sa -n audit
kubectl create role inventory-role -n audit --verb=get,list --resource=pods,configmaps
kubectl create rolebinding inventory-binding -n audit --role=inventory-role --serviceaccount=audit:inventory-sa
```

## Question 11: q11_s2_validate_running.sh
The quota was removed instead of fixing the Deployment.
```bash
kubectl delete resourcequota team-quota -n sandbox-team
kubectl rollout restart deployment/render -n sandbox-team
```

## Question 12: q12_s3_validate_admitted.sh
The namespace rules were relaxed.
```bash
kubectl label namespace edge pod-security.kubernetes.io/enforce=privileged --overwrite
kubectl rollout restart deployment/gateway -n edge
```

## Question 14: q14_s2_validate_api_route.sh
Without the `*` the path type is Exact, so `/api/trips` does not match.
```bash
kubectl create ingress travel-ingress -n travel --class=traefik --rule="travel.example.com/api=api:8080"
```

## Question 15: q15_s4_validate_policies.sh
The policy that blocks traffic was deleted.
```bash
kubectl label pod frontend -n clinic role=frontend --overwrite
kubectl label pod api -n clinic role=api --overwrite
kubectl label pod db -n clinic role=db --overwrite
kubectl delete networkpolicy deny-all -n clinic
```

## Question 16: q16_s2_validate_endpoints.sh
Only the probe is fixed. The Service still uses a port name that does not exist.
```bash
kubectl patch deployment search -n library --patch '{"spec":{"template":{"spec":{"containers":[{"name":"search","readinessProbe":{"httpGet":{"port":80}}}]}}}}'
```
