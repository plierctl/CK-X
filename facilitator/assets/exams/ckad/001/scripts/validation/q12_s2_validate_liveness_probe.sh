#!/bin/bash
# Expected nginx livenessProbe: HTTP GET / on port 80, period 15s
resource=$(kubectl get pod health-pod -n workloads -o json) || exit 1

if ! jq -e '
    any(.spec.containers[]?;
      . as $c | (.image | test("^(docker\\.io/(library/)?|index\\.docker\\.io/library/|library/)?nginx(:latest)?$")) and
      (.livenessProbe as $p |
        ($p.httpGet | type) == "object" and
        ($p.httpGet.path // "/") == "/" and
        ($p.httpGet.scheme // "HTTP") == "HTTP" and
        $p.periodSeconds == 15 and
        ($p.httpGet.port == 80 or
        (($p.httpGet.port | type) == "string" and
         any($c.ports[]?; .name == $p.httpGet.port and .containerPort == 80)))))
' <<< "$resource" >/dev/null; then
    echo "Expected nginx livenessProbe: HTTP GET / on port 80, period 15s"
    jq -c '[.spec.containers[]? | {name, image, ports, livenessProbe}]' <<< "$resource" >&2
    exit 1
fi
