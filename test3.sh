#!/bin/sh
# Third connectivity test: which added header makes a POST hang? Runs during the build, not proxied.
t() { # name, curl args... (every request should return 200)
  n=$1; shift
  r=$(curl -s -o /dev/null -m 8 -w '%{http_code} %{time_total}s' -d 'a=b' "$@" http://portquiz.net:8080/)
  case $r in "200 "*) s=OK  ;; *) s=DIFF ;; esac
  printf '%s %-4s %s | expected 200 | got %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$s" "$n" "$r"
}
F='x-forwarded-proto: http'; R='x-request-id: 6f1c2a52-0d0e-4c53-9d0a-2f6f0f2f7c11'; E='x-envoy-expected-rq-timeout-ms: 3600000'
echo "START3 $(date -u +%Y-%m-%dT%H:%M:%SZ)"
t 'D0 no added headers'
t 'D1 x-forwarded-proto only'                  -H "$F"
t 'D2 x-request-id only'                       -H "$R"
t 'D3 x-envoy-expected-rq-timeout-ms only'     -H "$E"
t 'D4 x-forwarded-proto and x-request-id'      -H "$F" -H "$R"
t 'D5 all three'                               -H "$F" -H "$R" -H "$E"
t 'D6 all three, GET with the same body'       -X GET -H "$F" -H "$R" -H "$E"
echo "END3 $(date -u +%Y-%m-%dT%H:%M:%SZ)"
