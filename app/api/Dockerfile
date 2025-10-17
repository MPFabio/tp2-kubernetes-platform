# ===========================================
# Stage 1: Build - Construction de l'application
# ===========================================
FROM node:current-alpine3.22 AS builder

# Définir le répertoire de travail
WORKDIR /app

# Copier les fichiers de dépendances
COPY package*.json ./

# Installer les dépendances (production + dev pour le build)
RUN npm ci --only=production && npm cache clean --force

# Copier le code source
COPY . .

# ===========================================
# Stage 2: Runtime - Image finale optimisée
# ===========================================
FROM node:current-alpine3.22

# Copier les node_modules depuis le stage builder
COPY --from=builder /app/node_modules ./node_modules

# Copier le code source
COPY . .

# Exposer le port
EXPOSE 3000

# Variables d'environnement
ENV NODE_ENV=production
ENV PORT=3000

# Health check pour Docker
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD node -e "require('http').get('http://localhost:3000/health', (res) => { process.exit(res.statusCode === 200 ? 0 : 1) })"

# Commande de démarrage
CMD ["server.js"]
