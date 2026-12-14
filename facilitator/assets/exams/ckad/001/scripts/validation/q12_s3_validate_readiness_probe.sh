#!/bin/bash
# Expected nginx readinessProbe: TCP socket on port 80, period 10s
resource=$(kubectl get pod health-pod -n workloads -o json) || exit 1

if ! jq -e '
    any(.spec.containers[]?;
      . as $c | (.image | test("^(docker\\.io/(library/)?|index\\.docker\\.io/library/|library/)?nginx(:latest)?$")) and
      (.readinessProbe as $p |
        ($p.tcpSocket | type) == "object" and
        $p.periodSeconds == 10 and
        ($p.tcpSocket.port == 80 or
        (($p.tcpSocket.port | type) == "string" and
         any($c.ports[]?; .name == $p.tcpSocket.port and .containerPort == 80)))))
' <<< "$resource" >/dev/null; then
    echo "Expected nginx readinessProbe: TCP socket on port 80, period 10s"
    jq -c '[.spec.containers[]? | {name, image, ports, readinessProbe}]' <<< "$resource" >&2
    exit 1
fi
