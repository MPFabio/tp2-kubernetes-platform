# TP2 — From Scratch (Kubernetes)

## Plateforme Front + API Stateless

Ce projet implémente une mini-plateforme Kubernetes complète avec un frontend et une API stateless, respectant toutes les exigences du TP2.

## Structure du Projet

```
TP2_From_Scratch/
├── manifests/              # Manifests Kubernetes
│   ├── namespace.yaml
│   ├── api-deployment.yaml
│   ├── api-service.yaml
│   ├── frontend-deployment.yaml
│   └── frontend-service.yaml
├── app/                    # Code source des applications
│   ├── api/               # API Node.js/Express
│   │   ├── Dockerfile
│   │   ├── package.json
│   │   └── server.js
│   └── frontend/          # Frontend HTML/CSS/JS + Nginx
│       ├── Dockerfile
│       ├── index.html
│       └── style.css
├── scripts/               # Scripts d'automatisation
│   ├── build-and-push.sh
│   ├── deploy.sh
│   ├── rolling-update.sh
│   └── rollback.sh
└── docs/                  # Documentation
    └── TP2_Documentation.md
```

## Architecture

- **API** : Node.js/Express (3 réplicas, ClusterIP)
- **Frontend** : Nginx + HTML/CSS/JS (2 réplicas, NodePort 30080)
- **Namespace** : `tp2-platform`
- **Images** : Multi-stage Dockerfiles avec utilisateur non-root

## Déploiement Rapide

### 1. Build et Push des Images

```bash
# Rendre les scripts exécutables
chmod +x scripts/*.sh

# Build et push (remplacer 'fabiomp' par votre Docker Hub username)
./scripts/build-and-push.sh 1.0.0
```

### 2. Déploiement Kubernetes

```bash
# Déploiement complet
./scripts/deploy.sh
```

### 3. Vérification

```bash
# Vérifier le statut
kubectl get all -n tp2-platform

# Accéder au frontend
kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}'
# Puis ouvrir http://<NODE_IP>:30080
```

## Opérations

### Rolling Update

```bash
# Mise à jour vers une nouvelle version
./scripts/rolling-update.sh 1.1.0
```

### Rollback

```bash
# Retour à la version précédente
./scripts/rollback.sh
```

### Diagnostics

```bash
# Test de connectivité interne
kubectl exec deployment/tp2-frontend -n tp2-platform -- wget -qO- http://tp2-api-service:80/health

# Logs en temps réel
kubectl logs -f deployment/tp2-api -n tp2-platform
```

## Critères de Validation

- **Services** : `kubectl get svc` → ClusterIP + NodePort
- **Endpoints** : `kubectl get endpointslices` → Backends Ready
- **Rolling Update** : `kubectl rollout status` → Success
- **Accès Frontend** : `curl http://<NODE_IP>:30080` → HTML
- **Appel Interne** : `kubectl exec ... -- wget ...` → JSON

## Fonctionnalités

### API Endpoints

- `GET /` : Informations générales
- `GET /health` : Health check pour Kubernetes
- `GET /info` : Informations système détaillées

### Frontend

- Interface utilisateur moderne et responsive
- Vérification automatique du statut de l'API
- Affichage des informations système en temps réel
- Appels AJAX vers l'API interne

### Kubernetes

- **Probes** : Startup, Readiness, Liveness configurées
- **Ressources** : Requests et limits calibrées
- **Sécurité** : Utilisateur non-root, capabilities supprimées
- **Rolling Update** : Mise à jour sans coupure

## Documentation

Consultez `docs/TP2_Documentation.md` pour la documentation technique complète incluant :

- Architecture détaillée avec schémas
- Justification des choix techniques
- Guide de déploiement pas à pas
- Opérations (rolling update, rollback, diagnostics)
- Captures d'écran et validations
- Limites et améliorations proposées

## Prérequis

- Kubernetes cluster (minikube, kind, ou cloud)
- Docker (pour build des images)
- kubectl configuré
- Accès à Docker Hub (ou registry privé)

## Objectifs Atteints

- [x] Namespace dédié avec labels cohérents
- [x] API stateless avec endpoints requis
- [x] Dockerfile multi-stage et utilisateur non-root
- [x] 3+ réplicas avec probes distinctes
- [x] Services ClusterIP + NodePort
- [x] Rolling update sans coupure
- [x] Diagnostics réseau/DNS internes
- [x] Documentation professionnelle

## Support

Pour toute question ou problème, consultez la documentation technique ou les logs Kubernetes :

```bash
kubectl logs -f deployment/tp2-api -n tp2-platform
kubectl describe pod <pod-name> -n tp2-platform
```

---

**TP2 From Scratch - Kubernetes Platform v1.0.0**
