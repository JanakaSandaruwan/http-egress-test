FROM curlimages/curl:8.24.0
COPY test.sh /test.sh
# Choreo requires a numeric user ID between 10000 and 20000
USER 10014
ENTRYPOINT ["sh", "/test.sh"]
