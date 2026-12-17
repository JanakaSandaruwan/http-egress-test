#!/bin/sh
# Second connectivity test: which part of a request makes it hang? Code 000 = no reply within 8 s.
t() { # name, expected, curl args...
  n=$1; e=$2; shift 2
  r=$(curl -s -o /dev/null -m 8 -w '%{http_code} %{size_download} bytes %{time_total}s ip=%{remote_ip}' "$@")
  case $r in "$e "*) s=OK  ;; *) s=DIFF ;; esac
  printf '%s %-4s %s | expected %s | got %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$s" "$n" "$e" "$r"
}
P=http://portquiz.net
# Headers an HTTP proxy typically adds. No spaces after the colon, so the list splits cleanly.
H='-H x-forwarded-proto:http -H x-request-id:6f1c2a52-0d0e-4c53-9d0a-2f6f0f2f7c11 -H x-envoy-expected-rq-timeout-ms:3600000'
echo "START2 $(date -u +%Y-%m-%dT%H:%M:%SZ)"
t 'P0 path check: 503 = proxied, 000 = direct'  503 http://192.0.2.1/
echo "-- port 80"
t 'A1 GET'                                    200 $P/
t 'A2 POST with body'                         200 -d 'a=b' $P/
t 'A3 POST without body'                      200 -d '' $P/
t 'A4 GET with body'                          200 -X GET -d 'a=b' $P/
t 'A5 PUT with body'                          200 -X PUT -d 'a=b' $P/
t 'A6 POST with body to example.com'          405 -d 'a=b' http://example.com/
t 'A7 POST with body and proxy-style headers' 200 $H -d 'a=b' $P/
echo "-- port 8080, not proxied"
t 'B1 GET'                                    200 $P:8080/
t 'B2 POST with body'                         200 -d 'a=b' $P:8080/
t 'B3 POST with body and proxy-style headers' 200 $H -d 'a=b' $P:8080/
echo "-- HTTPS"
t 'C1 POST with body'                         405 -d 'a=b' https://example.com/
echo "-- request headers as the server sees them on port 80"
curl -s -m 8 http://httpbingo.org/headers | tr -d '\n '; echo
echo "END2 $(date -u +%Y-%m-%dT%H:%M:%SZ)"
