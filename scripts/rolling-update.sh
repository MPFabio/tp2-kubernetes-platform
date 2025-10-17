#!/bin/bash

# Script de rolling update de l'API
# Usage: ./rolling-update.sh [version]

set -e

VERSION=${1:-"1.1.0"}
REGISTRY="fabiomp"

echo "Rolling Update de l'API vers la version $VERSION"
echo "================================================="

# Vérifier que kubectl est disponible
if ! command -v kubectl &> /dev/null; then
    echo "kubectl n'est pas installé ou n'est pas dans le PATH"
    exit 1
fi

# Vérifier que le déploiement existe
if ! kubectl get deployment tp2-api -n tp2-platform &> /dev/null; then
    echo "Le déploiement tp2-api n'existe pas dans le namespace tp2-platform"
    exit 1
fi

echo "Mise à jour de l'image vers $REGISTRY/tp2-api:$VERSION..."

# Effectuer le rolling update
kubectl set image deployment/tp2-api api=$REGISTRY/tp2-api:$VERSION -n tp2-platform

echo "Attente de la finalisation du rolling update..."
kubectl rollout status deployment/tp2-api -n tp2-platform --timeout=300s

echo ""
echo "Statut du déploiement:"
kubectl get deployment tp2-api -n tp2-platform

echo ""
echo "Vérification des pods:"
kubectl get pods -l app=tp2-api -n tp2-platform

echo ""
echo "Rolling update terminé avec succès!"
echo ""
echo "Commandes utiles:"
echo "   kubectl rollout history deployment/tp2-api -n tp2-platform"
echo "   kubectl rollout undo deployment/tp2-api -n tp2-platform  # Pour rollback"
