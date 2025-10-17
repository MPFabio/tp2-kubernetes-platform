#!/bin/bash

# Script de déploiement Kubernetes
# Usage: ./deploy.sh

set -e

echo "Déploiement de la plateforme TP2 Kubernetes"
echo "=============================================="

# Vérifier que kubectl est disponible
if ! command -v kubectl &> /dev/null; then
    echo "kubectl n'est pas installé ou n'est pas dans le PATH"
    exit 1
fi

# Vérifier la connexion au cluster
echo "Vérification de la connexion au cluster..."
if ! kubectl cluster-info &> /dev/null; then
    echo "Impossible de se connecter au cluster Kubernetes"
    exit 1
fi
echo "Connexion au cluster OK"

# Créer le namespace
echo "Création du namespace..."
kubectl apply -f manifests/namespace.yaml

# Déployer l'API
echo "Déploiement de l'API..."
kubectl apply -f manifests/api-deployment.yaml
kubectl apply -f manifests/api-service.yaml

# Attendre que l'API soit prête
echo "Attente que l'API soit prête..."
kubectl wait --for=condition=available --timeout=300s deployment/tp2-api -n tp2-platform

# Déployer le Frontend
echo "Déploiement du Frontend..."
kubectl apply -f manifests/frontend-deployment.yaml
kubectl apply -f manifests/frontend-service.yaml

# Attendre que le Frontend soit prêt
echo "Attente que le Frontend soit prêt..."
kubectl wait --for=condition=available --timeout=300s deployment/tp2-frontend -n tp2-platform

# Afficher le statut
echo ""
echo "Statut des déploiements:"
kubectl get deployments -n tp2-platform

echo ""
echo "Services:"
kubectl get services -n tp2-platform

echo ""
echo "Accès au Frontend:"
NODE_IP=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
echo "   URL: http://$NODE_IP:30080"

echo ""
echo "Déploiement terminé avec succès!"
echo ""
echo "Commandes utiles:"
echo "   kubectl get pods -n tp2-platform"
echo "   kubectl logs -f deployment/tp2-api -n tp2-platform"
echo "   kubectl logs -f deployment/tp2-frontend -n tp2-platform"
