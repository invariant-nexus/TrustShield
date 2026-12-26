# TrustShield Public Welcome Storefront — Coolify Container (nginx:1.27-alpine, Zero PM2)
# DarkWave Studios LLC — Copyright 2026
FROM nginx:1.27-alpine

RUN apk add --no-cache curl

COPY web/index.html /usr/share/nginx/html/index.html
COPY web/style.css /usr/share/nginx/html/style.css
COPY web/manifest.json /usr/share/nginx/html/manifest.json
COPY web/dist/ /usr/share/nginx/html/dist/
COPY web/favicon.ico web/favicon-16.png web/favicon-32.png web/apple-touch-icon.png web/icon-192.png web/icon-512.png web/og-trustshield.png web/robots.txt web/sitemap.xml /usr/share/nginx/html/

RUN printf 'server {\n  listen 80;\n  root /usr/share/nginx/html;\n  index index.html;\n  add_header X-Content-Type-Options "nosniff" always;\n  add_header X-Frame-Options "SAMEORIGIN" always;\n  add_header Referrer-Policy "strict-origin-when-cross-origin" always;\n  add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;\n  add_header Content-Security-Policy "frame-ancestors '\''self'\''; base-uri '\''self'\''; object-src '\''none'\''; form-action '\''self'\''" always;\n  add_header Permissions-Policy "geolocation=(), camera=(), microphone=(), payment=()" always;\n  location = /health { default_type application/json; return 200 "{\"status\":\"ok\",\"service\":\"trustshield\"}"; }\n  location / { try_files $uri $uri/ /index.html; }\n}\n' > /etc/nginx/conf.d/default.conf

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD curl -fsS http://127.0.0.1/health || exit 1
