#!/bin/bash

# Script de test de la structure du projet TP2
echo "Test de la structure du projet TP2 Kubernetes"
echo "================================================"

# Vérifier la structure des dossiers
echo "Vérification de la structure des dossiers..."
if [ -d "manifests" ] && [ -d "app" ] && [ -d "scripts" ] && [ -d "docs" ]; then
    echo "Structure des dossiers OK"
else
    echo "Structure des dossiers manquante"
    exit 1
fi

# Vérifier les manifests Kubernetes
echo "Vérification des manifests Kubernetes..."
if [ -f "manifests/namespace.yaml" ] && [ -f "manifests/api-deployment.yaml" ] && [ -f "manifests/api-service.yaml" ] && [ -f "manifests/frontend-deployment.yaml" ] && [ -f "manifests/frontend-service.yaml" ]; then
    echo "Manifests Kubernetes OK"
else
    echo "Manifests Kubernetes manquants"
    exit 1
fi

# Vérifier le code de l'API
echo "Vérification du code de l'API..."
if [ -f "app/api/Dockerfile" ] && [ -f "app/api/package.json" ] && [ -f "app/api/server.js" ]; then
    echo "Code API OK"
else
    echo "Code API manquant"
    exit 1
fi

# Vérifier le code du frontend
echo "Vérification du code du frontend..."
if [ -f "app/frontend/Dockerfile" ] && [ -f "app/frontend/index.html" ] && [ -f "app/frontend/style.css" ]; then
    echo "Code frontend OK"
else
    echo "Code frontend manquant"
    exit 1
fi

# Vérifier les scripts
echo "Vérification des scripts..."
if [ -f "scripts/build-and-push.sh" ] && [ -f "scripts/deploy.sh" ] && [ -f "scripts/rolling-update.sh" ] && [ -f "scripts/rollback.sh" ]; then
    echo "Scripts OK"
else
    echo "Scripts manquants"
    exit 1
fi

# Vérifier la documentation
echo "Vérification de la documentation..."
if [ -f "docs/TP2_Documentation.md" ] && [ -f "README.md" ]; then
    echo "Documentation OK"
else
    echo "Documentation manquante"
    exit 1
fi

echo ""
echo "Tous les tests sont passés ! La structure du projet est complète."
echo ""
echo "Résumé des composants :"
echo "   - Namespace : tp2-platform"
echo "   - API : Node.js/Express (3 réplicas)"
echo "   - Frontend : Nginx + HTML/CSS/JS (2 réplicas)"
echo "   - Services : ClusterIP + NodePort"
echo "   - Probes : Startup, Readiness, Liveness"
echo "   - Sécurité : Utilisateur non-root, multi-stage"
echo ""
echo "Prêt pour le déploiement !"
