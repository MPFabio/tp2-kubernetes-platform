#!/bin/bash

# Script de build et push des images Docker
# Usage: ./build-and-push.sh [version]

set -e

VERSION=${1:-"1.0.0"}
REGISTRY="fabiomp"

echo "Build et push des images Docker - Version $VERSION"
echo "=================================================="

# Fonction pour build et push une image
build_and_push() {
    local component=$1
    local dockerfile=$2
    local context=$3
    
    echo "Building $component..."
    docker build -f $dockerfile -t $REGISTRY/tp2-$component:$VERSION $context
    docker tag $REGISTRY/tp2-$component:$VERSION $REGISTRY/tp2-$component:latest
    
    echo "Pushing $component..."
    docker push $REGISTRY/tp2-$component:$VERSION
    docker push $REGISTRY/tp2-$component:latest
    
    echo "$component terminé"
    echo ""
}

# Build API
build_and_push "api" "app/api/Dockerfile" "app/api"

# Build Frontend
build_and_push "frontend" "app/frontend/Dockerfile" "app/frontend"

echo "Toutes les images ont été buildées et pushées avec succès!"
echo "Images disponibles:"
echo "   - $REGISTRY/tp2-api:$VERSION"
echo "   - $REGISTRY/tp2-frontend:$VERSION"
echo ""
echo "Prêt pour le déploiement Kubernetes!"
