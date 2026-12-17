#!/bin/sh
# Outbound HTTP connectivity test. Prints the expected and actual result of each request, then exits.
# Writes no files, so it works on a read-only filesystem. Code 000 = no reply within 15 s.
TSQ='MEQCAQEwMTANBglghkgBZQMEAgEFAAQgHPLpVROhI/XZd1Ff/c07uY91D5OM5OT3Q+9jdKxU/jUCCQCk+L7z5G/pdgEB/w=='   # RFC 3161 timestamp request for random data
CT='Content-Type: application/timestamp-query'

t() { # name, expected, curl args... (the timestamp request is always on stdin; only "@-" reads it)
  n=$1; e=$2; shift 2
  r=$(printf '%s' "$TSQ" | base64 -d | curl -s -o /dev/null -m 15 -w '%{http_code} %{size_download} bytes %{time_total}s ip=%{remote_ip}' "$@")
  case $r in "$e "*) s=OK  ;; *) s=DIFF ;; esac
  printf '%s %-4s %s | expected %s | got %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$s" "$n" "$e" "$r"
}

echo "START $(date -u +%Y-%m-%dT%H:%M:%SZ)"
t 'P0 path check, 503 means port 80 is proxied'  503 http://192.0.2.1/
t 'T1 timestamp request to ts.ssl.com:80'        200 -H "$CT" --data-binary @- http://ts.ssl.com/
t 'T2 GET to ts.ssl.com:80'                      400 http://ts.ssl.com/
t 'T3 ordinary POST to ts.ssl.com:80'            400 -d 'a=b' http://ts.ssl.com/
t 'T4 ordinary POST to example.com:80'           405 -d 'a=b' http://example.com/
t 'T5 timestamp request to portquiz.net:80'      200 -H "$CT" --data-binary @- http://portquiz.net/
t 'T6 timestamp request to portquiz.net:8080'    200 -H "$CT" --data-binary @- http://portquiz.net:8080/
t 'T7 timestamp request to HTTPS sectigo'        200 -H "$CT" --data-binary @- https://timestamp.sectigo.com/
t 'T8 timestamp request to digicert:80'          200 -H "$CT" --data-binary @- http://timestamp.digicert.com/
t 'T9 GET to neverssl.com:80'                    200 http://neverssl.com/
echo "END $(date -u +%Y-%m-%dT%H:%M:%SZ)"
