# CKAD Comprehensive Lab 3: Answers

Each `bash` block below is a complete solution that you can paste into the terminal. There is often more than one correct way to solve a task, and the grader accepts the common alternatives.

## Question 1: Build and save a container image

`USER` sets the user for the running container, and `ENV` sets a variable in the image. `USER` comes after `RUN chmod`, because user 1001 is not allowed to change that file.

```bash
cat > /tmp/exam/q1/Dockerfile <<'EOF'
FROM busybox:1.36
WORKDIR /app
COPY greet.sh .
RUN chmod 755 greet.sh
ENV APP_VERSION=2.0
USER 1001
CMD ["/app/greet.sh"]
EOF

docker build -t orchard-web:2.0 /tmp/exam/q1
docker save orchard-web:2.0 -o /tmp/exam/q1/orchard-web.tar
```

Use `docker save` for images. `docker export` works on containers and loses settings such as `USER` and `ENV`.

## Question 2: One agent on every node

"One copy on every node, including new ones" describes a DaemonSet. A Deployment cannot promise this, because the scheduler may put two Pods on the same node.

`kubectl create` has no `daemonset` command. A quick start is to generate a Deployment with `--dry-run=client -o yaml`, change the `kind`, and remove `replicas` and `strategy`.

```bash
kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: node-agent
  namespace: fleet
spec:
  selector:
    matchLabels:
      app: node-agent
  template:
    metadata:
      labels:
        app: node-agent
    spec:
      containers:
      - name: agent
        image: busybox:1.36
        command: ["sleep", "infinity"]
        volumeMounts:
        - name: node-logs
          mountPath: /host/log
          readOnly: true
      volumes:
      - name: node-logs
        hostPath:
          path: /var/log
EOF
```

## Question 3: A sidecar that starts first

A normal extra container starts together with the app, so its start order is not guaranteed. A normal init container starts first, but it has to finish before the app starts. An init container with `restartPolicy: Always` does both: it starts first and keeps running. Kubernetes calls this a sidecar container.

In the exam you would use `kubectl edit deployment orders -n bakery` and add the `initContainers` section. This patch makes the same change:

```bash
kubectl patch deployment orders -n bakery --patch '
spec:
  template:
    spec:
      initContainers:
      - name: log-tail
        image: busybox:1.36
        command: ["tail", "-F", "/var/log/app/orders.log"]
        restartPolicy: Always
        volumeMounts:
        - name: logs
          mountPath: /var/log/app
'
kubectl rollout status deployment/orders -n bakery --timeout=90s
```

`tail -F` keeps trying until the file exists. That matters here, because the sidecar starts before the app has written anything.

## Question 4: Canary release

A Service spreads requests over all Pods that match its selector, so the number of Pods decides the share of traffic. 20% of 5 Pods is 1 canary Pod, which leaves 4 stable ones.

The Service selected `track=stable`, which hides the canary. Removing that label from the selector makes it match both versions.

```bash
kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: storefront-canary
  namespace: market
spec:
  replicas: 1
  selector:
    matchLabels:
      app: storefront
      track: canary
  template:
    metadata:
      labels:
        app: storefront
        track: canary
    spec:
      containers:
      - name: web
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
EOF

kubectl scale deployment storefront-stable -n market --replicas=4
kubectl set selector service storefront -n market app=storefront
```

Check the result with `kubectl get endpointslices -n market`.

## Question 5: Rolling update and rollback

`maxUnavailable: 0` keeps the full number of Pods available, and `maxSurge: 1` allows one extra Pod during the update. Set the strategy before you change the image, so that the update already follows it.

`kubectl rollout undo` goes back one revision. The stuck revision is the latest, so the one before it is the last that worked. If you are not sure, look at each one with `kubectl rollout history deployment/invoice -n finance --revision=2`.

```bash
kubectl patch deployment ledger -n finance --patch '
spec:
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
'
kubectl set image deployment/ledger -n finance nginx=nginx:1.27-alpine

kubectl rollout undo deployment/invoice -n finance
```

## Question 6: Kustomize overlay

An overlay lists the base under `resources` and describes only the differences. Use `kubectl kustomize` to look at the result before you apply it with `-k`.

```bash
mkdir -p /tmp/exam/q6/overlays/prod
cat > /tmp/exam/q6/overlays/prod/kustomization.yaml <<'EOF'
resources:
- ../../base
namespace: catalog-prod
namePrefix: prod-
replicas:
- name: catalog
  count: 3
images:
- name: nginx
  newTag: 1.27-alpine
EOF

kubectl kustomize /tmp/exam/q6/overlays/prod
kubectl apply -k /tmp/exam/q6/overlays/prod
```

Under `replicas`, use the name from the base (`catalog`), without the prefix.

## Question 7: Removed API versions

Find the current version of each kind with `kubectl api-resources` or `kubectl explain cronjob`. The CronJob and the PodDisruptionBudget only need a new `apiVersion`. The Ingress also changed its structure: `pathType` is now required, and the backend moved to `service.name` and `service.port.number`.

```bash
cat > /tmp/exam/q7/fixed.yaml <<'EOF'
apiVersion: batch/v1
kind: CronJob
metadata:
  name: nightly-archive
  namespace: archive
spec:
  schedule: "30 1 * * *"
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: Never
          containers:
          - name: archive
            image: busybox:1.36
            command: ["sh", "-c", "echo archiving"]
---
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: archive-web
  namespace: archive
spec:
  minAvailable: 1
  selector:
    matchLabels:
      app: archive-web
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: archive-web
  namespace: archive
spec:
  rules:
  - host: archive.example.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: archive-web
            port:
              number: 80
EOF

kubectl apply -f /tmp/exam/q7/fixed.yaml
```

## Question 8: A crashing application

When a container keeps restarting, `kubectl logs --previous` shows the output of the last run that crashed. The message names the variable that is missing.

The key in the ConfigMap (`mail-server`) differs from the name of the variable (`SMTP_HOST`), so `envFrom` does not help here. Use `valueFrom.configMapKeyRef` to connect the two names.

```bash
echo "FATAL: SMTP_HOST is not set" > /tmp/exam/q8/error.txt

kubectl patch deployment notifier -n alerts --patch '
spec:
  template:
    spec:
      containers:
      - name: notifier
        env:
        - name: SMTP_HOST
          valueFrom:
            configMapKeyRef:
              name: notifier-config
              key: mail-server
'
```

## Question 9: Find a Pod by its log

With a label selector, `kubectl logs` reads several Pods at once, and `--prefix` shows which Pod each line comes from. With a selector it prints only the last 10 lines of each Pod by default, so add `--tail=-1` to see everything.

```text
kubectl logs -n imports -l tier=worker --tail=-1 --prefix | grep checksum
```

```bash
echo worker-c > /tmp/exam/q9/pod.txt
kubectl label pod worker-c -n imports quarantine=true
```

## Question 10: Least-privilege ServiceAccount

Pods and ConfigMaps need different verbs, so they need two separate rules. `kubectl create role` gives every resource the same verbs, which would allow too much here. Write the Role as YAML instead.

```bash
kubectl create serviceaccount inventory-sa -n audit

kubectl apply -f - <<'EOF'
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: inventory-role
  namespace: audit
rules:
- apiGroups: [""]
  resources: ["pods"]
  verbs: ["get", "list"]
- apiGroups: [""]
  resources: ["configmaps"]
  verbs: ["get"]
EOF

kubectl create rolebinding inventory-binding -n audit --role=inventory-role --serviceaccount=audit:inventory-sa
kubectl set serviceaccount deployment inventory-reader -n audit inventory-sa
```

Test the result with `kubectl auth can-i list pods -n audit --as=system:serviceaccount:audit:inventory-sa`.

## Question 11: Quota and default limits

The Deployment has no Pods to look at, so the reason is one level down, in the events of its ReplicaSet: `kubectl describe replicaset -n sandbox-team`. A ResourceQuota on CPU and memory rejects every Pod that does not say how much it needs.

In a LimitRange, `defaultRequest` is the default request and `default` is the default limit.

```bash
kubectl set resources deployment render -n sandbox-team --requests=cpu=100m,memory=128Mi --limits=cpu=200m,memory=256Mi

kubectl apply -f - <<'EOF'
apiVersion: v1
kind: LimitRange
metadata:
  name: container-defaults
  namespace: sandbox-team
spec:
  limits:
  - type: Container
    defaultRequest:
      cpu: 50m
      memory: 64Mi
    default:
      cpu: 100m
      memory: 128Mi
EOF
```

A LimitRange only affects Pods that are created after it.

## Question 12: Pod Security admission

The namespace has the label `pod-security.kubernetes.io/enforce=restricted`, so Kubernetes rejects Pods that do not meet the `restricted` standard. The events of the ReplicaSet list every rule that is broken: `kubectl describe replicaset -n edge`.

```bash
kubectl patch deployment gateway -n edge --patch '
spec:
  template:
    spec:
      securityContext:
        runAsUser: 10001
        runAsNonRoot: true
        seccompProfile:
          type: RuntimeDefault
      containers:
      - name: busybox
        securityContext:
          allowPrivilegeEscalation: false
          capabilities:
            drop: ["ALL"]
'
```

`allowPrivilegeEscalation` and `capabilities` exist only on containers. The other settings can be on the Pod or on the container.

## Question 13: Projected volume

Two volumes cannot be mounted at the same path. A `projected` volume combines several sources in one folder.

```bash
kubectl create secret generic api-token -n reports --from-file=token=/tmp/exam/q13/token.txt

kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: reporter
  namespace: reports
spec:
  containers:
  - name: reporter
    image: busybox:1.36
    command: ["sleep", "infinity"]
    volumeMounts:
    - name: report
      mountPath: /etc/report
      readOnly: true
  volumes:
  - name: report
    projected:
      defaultMode: 0400
      sources:
      - secret:
          name: api-token
      - configMap:
          name: report-settings
EOF
```

## Question 14: Ingress with two paths

`pathType: Prefix` matches a path and everything below it. When several paths match, the longest one wins, so `/api` is used before `/`.

Look up the Service ports first with `kubectl get service -n travel`. An Ingress uses the port of the Service, not the port of the container.

```bash
kubectl create ingress travel-ingress -n travel --class=traefik \
  --rule="travel.example.com/api*=api:8080" \
  --rule="travel.example.com/*=web:80"
```

The `*` at the end is how `kubectl create ingress` writes `pathType: Prefix`. Without it you get `Exact`.

## Question 15: NetworkPolicies that do not match

A NetworkPolicy finds Pods only by their labels. The policies expect `role=frontend`, `role=api` and `role=db`, but the Pods have other values. Compare `kubectl get pods -n clinic --show-labels` with `kubectl describe networkpolicy -n clinic`.

```bash
kubectl label pod frontend -n clinic role=frontend --overwrite
kubectl label pod api -n clinic role=api --overwrite
kubectl label pod db -n clinic role=db --overwrite
```

## Question 16: A Service without endpoints

There are two separate problems:

1. The readiness probe checks port 8081, where nothing listens. The Pods never become ready, and a Service only sends traffic to ready Pods.
2. The Service sends traffic to a port named `http`, but the container calls its port `web`.

```bash
kubectl patch deployment search -n library --patch '
spec:
  template:
    spec:
      containers:
      - name: search
        readinessProbe:
          httpGet:
            port: 80
'
kubectl patch service search -n library --patch '
spec:
  ports:
  - port: 80
    targetPort: web
'
```

Referring to the port as `web` in the probe, or using the number `80` in the Service, works just as well.
