# ===========================================
# Stage 1: Build - Préparation des fichiers
# ===========================================
FROM nginx:alpine AS builder

# Copier les fichiers statiques
COPY index.html /usr/share/nginx/html/
COPY style.css /usr/share/nginx/html/

# ===========================================
# Stage 2: Runtime - Image finale optimisée
# ===========================================
FROM nginx:alpine AS runtime

# Créer un utilisateur non-root pour la sécurité
RUN addgroup -g 1001 -S nginx-user && \
    adduser -S nginx-user -u 1001

# Copier les fichiers depuis le stage builder
COPY --from=builder --chown=nginx-user:nginx-user /usr/share/nginx/html/ /usr/share/nginx/html/

# Configuration Nginx optimisée
RUN echo 'server { \
    listen 80; \
    server_name _; \
    root /usr/share/nginx/html; \
    index index.html; \
    \
    location / { \
        try_files $uri $uri/ /index.html; \
    } \
    \
    location /health { \
        access_log off; \
        return 200 "healthy\n"; \
        add_header Content-Type text/plain; \
    } \
    \
    # Headers de sécurité \
    add_header X-Frame-Options "SAMEORIGIN" always; \
    add_header X-Content-Type-Options "nosniff" always; \
    add_header X-XSS-Protection "1; mode=block" always; \
    \
    # Cache pour les assets statiques \
    location ~* \.(css|js|png|jpg|jpeg|gif|ico|svg)$ { \
        expires 1y; \
        add_header Cache-Control "public, immutable"; \
    } \
}' > /etc/nginx/conf.d/default.conf

# Changer vers l'utilisateur non-root
USER nginx-user

# Exposer le port
EXPOSE 80

# Health check pour Docker
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost/health || exit 1

# Commande de démarrage
CMD ["nginx", "-g", "daemon off;"]
