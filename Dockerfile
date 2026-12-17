FROM curlimages/curl:8.24.0
COPY test.sh test2.sh test3.sh /
# Choreo requires a numeric user ID between 10000 and 20000
USER 10014
# Run once during the build too, to compare build-time and run-time networking (see the build log)
RUN sh /test3.sh
RUN sh /test2.sh
ENTRYPOINT ["sh", "/test2.sh"]
