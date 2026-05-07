# Stage 1: Build the Flutter web app
FROM ghcr.io/cirruslabs/flutter:stable AS build

WORKDIR /app
COPY . .
RUN flutter pub get
RUN flutter build web --release

# Stage 2: Serve with Nginx
FROM nginx:alpine
COPY --from=build /app/build/web /usr/share/nginx/html

# Write the Nginx config template. ${PORT} is substituted at runtime by
# envsubst (scoped to $PORT only), so $uri and $uri/ are preserved as-is.
RUN printf 'server {\n\
    listen ${PORT};\n\
    location / {\n\
        root /usr/share/nginx/html;\n\
        index index.html;\n\
        try_files $uri $uri/ /index.html;\n\
    }\n\
}\n' > /etc/nginx/templates/default.conf.template

# Remove the default site so our template is the only one loaded
RUN rm -f /etc/nginx/conf.d/default.conf

# The official nginx image runs envsubst on /etc/nginx/templates/*.template
# at startup. We override NGINX_ENVSUBST_OUTPUT_DIR and pass only $PORT so
# that $uri in the try_files directive is never touched by envsubst.
ENV NGINX_ENVSUBST_TEMPLATE_SUFFIX=".template"
ENV PORT=8080

# Use the image's built-in entrypoint which calls envsubst then starts nginx.
# We wrap it to scope envsubst to PORT only, preventing $uri from being erased.
COPY docker-entrypoint.sh /docker-entrypoint.sh
RUN chmod +x /docker-entrypoint.sh

EXPOSE 8080
ENTRYPOINT ["/docker-entrypoint.sh"]
CMD ["nginx", "-g", "daemon off;"]
