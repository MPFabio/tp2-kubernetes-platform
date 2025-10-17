# Script de déploiement Kubernetes pour PowerShell
# Usage: .\deploy.ps1

Write-Host "Déploiement de la plateforme TP2 Kubernetes" -ForegroundColor Green
Write-Host "==============================================" -ForegroundColor Green

# Vérifier que kubectl est disponible
try {
    kubectl version --client | Out-Null
    Write-Host "kubectl trouvé" -ForegroundColor Green
} catch {
    Write-Host "kubectl n'est pas installé ou n'est pas dans le PATH" -ForegroundColor Red
    exit 1
}

# Vérifier la connexion au cluster
Write-Host "Vérification de la connexion au cluster..." -ForegroundColor Yellow
try {
    kubectl cluster-info | Out-Null
    Write-Host "Connexion au cluster OK" -ForegroundColor Green
} catch {
    Write-Host "Impossible de se connecter au cluster Kubernetes" -ForegroundColor Red
    exit 1
}

# Créer le namespace
Write-Host "Création du namespace..." -ForegroundColor Yellow
kubectl apply -f manifests/namespace.yaml

# Déployer l'API
Write-Host "Déploiement de l'API..." -ForegroundColor Yellow
kubectl apply -f manifests/api-deployment.yaml
kubectl apply -f manifests/api-service.yaml

# Attendre que l'API soit prête
Write-Host "Attente que l'API soit prête..." -ForegroundColor Yellow
kubectl wait --for=condition=available --timeout=300s deployment/tp2-api -n tp2-platform

# Déployer le Frontend
Write-Host "Déploiement du Frontend..." -ForegroundColor Yellow
kubectl apply -f manifests/frontend-deployment.yaml
kubectl apply -f manifests/frontend-service.yaml

# Attendre que le Frontend soit prêt
Write-Host "Attente que le Frontend soit prêt..." -ForegroundColor Yellow
kubectl wait --for=condition=available --timeout=300s deployment/tp2-frontend -n tp2-platform

# Afficher le statut
Write-Host ""
Write-Host "Statut des déploiements:" -ForegroundColor Cyan
kubectl get deployments -n tp2-platform

Write-Host ""
Write-Host "Services:" -ForegroundColor Cyan
kubectl get services -n tp2-platform

Write-Host ""
Write-Host "Accès au Frontend:" -ForegroundColor Cyan
$NODE_IP = kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}'
Write-Host "   URL: http://$NODE_IP:30080" -ForegroundColor White

Write-Host ""
Write-Host "Déploiement terminé avec succès!" -ForegroundColor Green
Write-Host ""
Write-Host "Commandes utiles:" -ForegroundColor Cyan
Write-Host "   kubectl get pods -n tp2-platform"
Write-Host "   kubectl logs -f deployment/tp2-api -n tp2-platform"
Write-Host "   kubectl logs -f deployment/tp2-frontend -n tp2-platform"
