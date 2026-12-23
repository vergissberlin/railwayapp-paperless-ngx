# Thin wrapper so Renovate can track the Gotenberg version in this repo.
FROM gotenberg/gotenberg:9.16.0

# The Chromium route converts .eml files. Block external content such as tracking pixels or JavaScript.
CMD ["gotenberg", "--chromium-disable-javascript=true", "--chromium-allow-list=^file:///tmp/.*"]

EXPOSE 3000
