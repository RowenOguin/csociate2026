#!/bin/sh
set -e

# Substitute only ${PORT} in the Nginx template, leaving $uri and other
# Nginx variables untouched. The official nginx:alpine image's built-in
# entrypoint passes all env vars to envsubst, which would erase $uri.
TEMPLATE=/etc/nginx/templates/default.conf.template
OUTPUT=/etc/nginx/conf.d/default.conf

mkdir -p "$(dirname "$OUTPUT")"
envsubst '${PORT}' < "$TEMPLATE" > "$OUTPUT"

exec "$@"
