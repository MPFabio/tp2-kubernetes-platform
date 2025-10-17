#!/bin/bash

# Script de rollback de l'API
# Usage: ./rollback.sh [revision]

set -e

REVISION=${1:-"0"}  # 0 = rollback vers la version précédente

echo "Rollback de l'API vers la révision $REVISION"
echo "============================================="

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

echo "Historique des déploiements:"
kubectl rollout history deployment/tp2-api -n tp2-platform

echo ""
echo "Effectuation du rollback..."

if [ "$REVISION" = "0" ]; then
    echo "Rollback vers la version précédente..."
    kubectl rollout undo deployment/tp2-api -n tp2-platform
else
    echo "Rollback vers la révision $REVISION..."
    kubectl rollout undo deployment/tp2-api --to-revision=$REVISION -n tp2-platform
fi

echo "Attente de la finalisation du rollback..."
kubectl rollout status deployment/tp2-api -n tp2-platform --timeout=300s

echo ""
echo "Statut du déploiement après rollback:"
kubectl get deployment tp2-api -n tp2-platform

echo ""
echo "Vérification des pods:"
kubectl get pods -l app=tp2-api -n tp2-platform

echo ""
echo "Rollback terminé avec succès!"
echo ""
echo "Nouvel historique des déploiements:"
kubectl rollout history deployment/tp2-api -n tp2-platform
