# Static site served by nginx — runs anywhere with Docker.
FROM nginx:alpine
COPY . /usr/share/nginx/html
EXPOSE 80
