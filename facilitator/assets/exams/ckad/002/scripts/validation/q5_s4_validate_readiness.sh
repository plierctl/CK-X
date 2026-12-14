#!/bin/bash
# Expected nginx readinessProbe: HTTP GET / on port 80, period 3s, initial delay 5s
resource=$(kubectl get pod probes-pod -n observability -o json) || exit 1

if ! jq -e '
    any(.spec.containers[]?;
      . as $c | (.image | test("^(docker\\.io/(library/)?|index\\.docker\\.io/library/|library/)?nginx(:latest)?$")) and
      (.readinessProbe as $p |
        ($p.httpGet | type) == "object" and
        ($p.httpGet.path // "/") == "/" and
        ($p.httpGet.scheme // "HTTP") == "HTTP" and
        $p.periodSeconds == 3 and
        $p.initialDelaySeconds == 5 and
        ($p.httpGet.port == 80 or
        (($p.httpGet.port | type) == "string" and
         any($c.ports[]?; .name == $p.httpGet.port and .containerPort == 80)))))
' <<< "$resource" >/dev/null; then
    echo "Expected nginx readinessProbe: HTTP GET / on port 80, period 3s, initial delay 5s"
    jq -c '[.spec.containers[]? | {name, image, ports, readinessProbe}]' <<< "$resource" >&2
    exit 1
fi
