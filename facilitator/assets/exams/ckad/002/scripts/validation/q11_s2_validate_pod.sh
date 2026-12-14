#!/bin/bash
# Expected busybox:1.36 running sleep 3600 (direct or simple shell form)
resource=$(kubectl get pod secure-app -n security -o json) || exit 1

if ! jq -e '
    def sleep_command:
      ((.command // []) + (.args // [])) as $cmd |
      if ($cmd | length) == 2 then
        ($cmd[0] | test("^(/bin/)?sleep$")) and $cmd[1] == "3600"
      elif ($cmd | length) == 3 then
        ($cmd[0] | test("^(/bin/)?(sh|ash)$")) and
        $cmd[1] == "-c" and
        ($cmd[2] | test("^\\s*(exec\\s+)?(/bin/)?sleep\\s+3600\\s*;?\\s*$"))
      else false end;
    any(.spec.containers[]?; (.image | test("^(docker\\.io/(library/)?|index\\.docker\\.io/library/|library/)?busybox:1\\.36$")) and sleep_command)
' <<< "$resource" >/dev/null; then
    echo "Expected busybox:1.36 running sleep 3600 (direct or simple shell form)"
    jq -c '[.spec.containers[]? | {name, image, command, args}]' <<< "$resource" >&2
    exit 1
fi
