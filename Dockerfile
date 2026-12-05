FROM nginx:1.31.10

# Ferramentas ping e curl
RUN apt-get update \
    && apt-get install -y --no-install-recommends iputils-ping curl \
    && rm -rf /var/lib/apt/lists/*

# Load balance de camada 4 (stream): 8080 -> webserver:80
COPY <<'EOF' /etc/nginx/nginx.conf
user  nginx;
worker_processes  auto;
error_log  /var/log/nginx/error.log notice;
pid        /run/nginx.pid;

events {
    worker_connections  1024;
}

stream {
    upstream wordpress {
        server webserver:80;
    }

    server {
        listen 8080;
        proxy_pass wordpress;
    }
}
EOF

EXPOSE 8080
