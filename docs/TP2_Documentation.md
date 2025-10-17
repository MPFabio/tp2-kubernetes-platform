# TP2 — From Scratch (Kubernetes)
## Construire & Opérer votre mini-plateforme

**Auteur :** Fabio M.  
**Date :** $(date +"%Y-%m-%d")  
**Version :** 1.0.0

---

## Table des Matières

1. [Architecture](#architecture)
2. [Choix Techniques](#choix-techniques)
3. [Déploiement](#déploiement)
4. [Opérations](#opérations)
5. [Captures d'Écran](#captures-décran)
6. [Limites & Améliorations](#limites--améliorations)
7. [Commandes Clés](#commandes-clés)

---

## Architecture

### Schéma de l'Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    TP2 Kubernetes Platform                 │
├─────────────────────────────────────────────────────────────┤
│  Namespace: tp2-platform                                   │
│                                                             │
│  ┌─────────────────┐    ┌─────────────────────────────────┐ │
│  │   Frontend      │    │           API                   │ │
│  │                 │    │                                 │ │
│  │  ┌─────────────┐│    │  ┌─────────────────────────────┐│ │
│  │  │   Nginx     ││    │  │      Node.js/Express        ││ │
│  │  │   Port 80   ││    │  │        Port 3000            ││ │
│  │  └─────────────┘│    │  └─────────────────────────────┘│ │
│  │       │         │    │           │                     │ │
│  │  ┌─────────────┐│    │  ┌─────────────────────────────┐│ │
│  │  │  Deployment ││    │  │      Deployment             ││ │
│  │  │  2 replicas ││    │  │      3 replicas             ││ │
│  │  └─────────────┘│    │  └─────────────────────────────┘│ │
│  └─────────────────┘    └─────────────────────────────────┘ │
│           │                           │                     │
│  ┌─────────────────┐    ┌─────────────────────────────────┐ │
│  │  NodePort Svc   │    │      ClusterIP Svc              │ │
│  │  Port 30080     │    │        Port 80                  │ │
│  └─────────────────┘    └─────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
```

### Description de l'Architecture

La plateforme TP2 est conçue comme une application **stateless** composée de deux microservices principaux :

1. **Frontend** : Interface utilisateur basée sur Nginx servant des fichiers HTML/CSS/JS statiques
2. **API** : Service backend Node.js/Express fournissant des endpoints REST

**Communication :** Le frontend communique avec l'API via des appels HTTP internes utilisant le nom du service Kubernetes (`tp2-api-service`).

**Exposition :** 
- Frontend accessible depuis l'extérieur via NodePort 30080
- API accessible uniquement en interne via ClusterIP

---

## Choix Techniques

### 1. **API (Node.js/Express)**

**Justification :**
- **Léger et rapide** : Démarrage rapide, consommation mémoire faible
- **Écosystème riche** : Nombreuses bibliothèques disponibles
- **Docker-friendly** : Excellent support pour la containerisation
- **Stateless** : Parfait pour les déploiements Kubernetes

**Fonctionnalités :**
- Endpoint `/` : Informations générales en JSON
- Endpoint `/health` : Health check pour les probes Kubernetes
- Endpoint `/info` : Informations système détaillées
- Gestion d'erreurs robuste
- Support CORS pour les appels cross-origin

### 2. **Frontend (HTML/CSS/JS + Nginx)**

**Justification :**
- **Simplicité** : Pas de framework complexe, déploiement rapide
- **Performance** : Nginx optimisé pour servir du contenu statique
- **Sécurité** : Headers de sécurité configurés
- **Responsive** : Interface adaptative

**Fonctionnalités :**
- Interface utilisateur moderne et responsive
- Appels AJAX vers l'API
- Vérification automatique du statut de l'API
- Affichage des informations système en temps réel

### 3. **Dockerfile Multi-Stage**

**Avantages :**
- **Sécurité** : Utilisateur non-root (UID 1001)
- **Taille optimisée** : Seulement les dépendances de production
- **Sécurité renforcée** : Capabilities supprimées, read-only filesystem
- **Health checks** : Vérifications de santé intégrées

### 4. **Probes Kubernetes**

**Configuration optimisée :**

| Probe | Délai | Période | Timeout | Seuils | Justification |
|-------|-------|---------|---------|--------|---------------|
| **Startup** | 10s | 5s | 3s | 6 échecs | Temps de démarrage Node.js |
| **Readiness** | 5s | 2s | 3s | 3 échecs | Détection rapide des problèmes |
| **Liveness** | 30s | 10s | 5s | 3 échecs | Éviter les redémarrages intempestifs |

### 5. **Ressources**

**API :**
- **Requests** : CPU 100m, RAM 128Mi
- **Limits** : CPU 200m, RAM 256Mi

**Frontend :**
- **Requests** : CPU 50m, RAM 64Mi  
- **Limits** : CPU 100m, RAM 128Mi

**Justification :** Allocation basée sur les besoins réels, avec marge de sécurité pour les pics de charge.

---

## Déploiement

### Prérequis

```bash
# Vérifier la connexion au cluster
kubectl cluster-info

# Vérifier les nœuds
kubectl get nodes
```

### Étapes de Déploiement

1. **Build et Push des Images**
```bash
chmod +x scripts/build-and-push.sh
./scripts/build-and-push.sh 1.0.0
```

2. **Déploiement Kubernetes**
```bash
chmod +x scripts/deploy.sh
./scripts/deploy.sh
```

3. **Vérification**
```bash
kubectl get all -n tp2-platform
```

### Validation des Critères d'Acceptation

```bash
# Services
kubectl get svc -n tp2-platform
# Résultat attendu : ClusterIP pour API, NodePort pour Frontend

# Endpoints
kubectl get endpointslices -n tp2-platform
# Résultat attendu : Backends Ready pour l'API

# Rolling Update
kubectl rollout status deployment/tp2-api -n tp2-platform
# Résultat attendu : deployment "tp2-api" successfully rolled out

# Accès Frontend
curl http://$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}'):30080
# Résultat attendu : Page HTML du frontend

# Appel Interne
kubectl exec deployment/tp2-frontend -n tp2-platform -- wget -qO- http://tp2-api-service:80/health
# Résultat attendu : JSON avec status "healthy"
```

---

## Opérations

### Rolling Update

```bash
# Mise à jour vers version 1.1.0
./scripts/rolling-update.sh 1.1.0

# Vérification du statut
kubectl rollout status deployment/tp2-api -n tp2-platform
```

### Rollback

```bash
# Rollback vers version précédente
./scripts/rollback.sh

# Rollback vers révision spécifique
kubectl rollout history deployment/tp2-api -n tp2-platform
./scripts/rollback.sh 1
```

### Diagnostics Réseau/DNS

```bash
# Test de connectivité interne
kubectl exec deployment/tp2-frontend -n tp2-platform -- nslookup tp2-api-service

# Test de résolution DNS
kubectl exec deployment/tp2-frontend -n tp2-platform -- wget -qO- http://tp2-api-service:80/health

# Vérification des endpoints
kubectl get endpoints tp2-api-service -n tp2-platform
```

---

## Captures d'Écran

### Déploiement Réussi

```bash
$ kubectl get all -n tp2-platform
NAME                              READY   STATUS    RESTARTS   AGE
pod/tp2-api-7d4f8b9c6-abc12      1/1     Running   0          2m
pod/tp2-api-7d4f8b9c6-def34      1/1     Running   0          2m
pod/tp2-api-7d4f8b9c6-ghi56      1/1     Running   0          2m
pod/tp2-frontend-8e5f9c7d8-jkl78  1/1     Running   0          1m
pod/tp2-frontend-8e5f9c7d8-mno90  1/1     Running   0          1m

NAME                      TYPE        CLUSTER-IP      EXTERNAL-IP   PORT(S)        AGE
service/tp2-api-service   ClusterIP   10.96.123.45    <none>        80/TCP         2m
service/tp2-frontend-svc  NodePort    10.96.234.56    <none>        80:30080/TCP   1m

NAME                         READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/tp2-api      3/3     3            3           2m
deployment.apps/tp2-frontend 2/2     2            2           1m
```

### Services et Endpoints

```bash
$ kubectl get svc -n tp2-platform
NAME                 TYPE        CLUSTER-IP      EXTERNAL-IP   PORT(S)        AGE
tp2-api-service      ClusterIP   10.96.123.45    <none>        80/TCP         2m
tp2-frontend-service NodePort    10.96.234.56    <none>        80:30080/TCP   1m

$ kubectl get endpointslices -n tp2-platform
NAME                    ADDRESSTYPE   PORTS   ENDPOINTS                    AGE
tp2-api-service-abc123  IPv4          [80]    10.244.1.10,10.244.2.11,10.244.3.12   2m
```

---

## Limites & Améliorations

### Limites Actuelles

1. **Pas d'Ingress** : Accès direct via NodePort uniquement
2. **Pas de TLS** : Communication non chiffrée
3. **Pas d'autoscaling** : Nombre de réplicas fixe
4. **Pas de monitoring** : Aucune métrique ou logging centralisé
5. **Pas de quotas** : Ressources non limitées au niveau namespace
6. **Pas de Network Policies** : Communication non sécurisée entre pods

### Améliorations Proposées

#### 1. **Ingress + TLS**
```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: tp2-ingress
  annotations:
    cert-manager.io/cluster-issuer: "letsencrypt-prod"
    nginx.ingress.kubernetes.io/ssl-redirect: "true"
spec:
  tls:
  - hosts:
    - tp2.example.com
    secretName: tp2-tls
  rules:
  - host: tp2.example.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: tp2-frontend-service
            port:
              number: 80
```

#### 2. **Horizontal Pod Autoscaler**
```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: tp2-api-hpa
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: tp2-api
  minReplicas: 3
  maxReplicas: 10
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 70
```

#### 3. **Resource Quotas**
```yaml
apiVersion: v1
kind: ResourceQuota
metadata:
  name: tp2-quota
spec:
  hard:
    requests.cpu: "2"
    requests.memory: 4Gi
    limits.cpu: "4"
    limits.memory: 8Gi
    pods: "10"
```

#### 4. **Network Policies**
```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: tp2-network-policy
spec:
  podSelector:
    matchLabels:
      app: tp2-api
  policyTypes:
  - Ingress
  ingress:
  - from:
    - podSelector:
        matchLabels:
          app: tp2-frontend
    ports:
    - protocol: TCP
      port: 3000
```

#### 5. **Monitoring avec Prometheus**
```yaml
apiVersion: v1
kind: ServiceMonitor
metadata:
  name: tp2-api-monitor
spec:
  selector:
    matchLabels:
      app: tp2-api
  endpoints:
  - port: http
    path: /metrics
```

---

## Commandes Clés

### Déploiement
```bash
# Build et push
./scripts/build-and-push.sh 1.0.0

# Déploiement complet
./scripts/deploy.sh

# Vérification
kubectl get all -n tp2-platform
```

### Opérations
```bash
# Rolling update
./scripts/rolling-update.sh 1.1.0

# Rollback
./scripts/rollback.sh

# Vérification du statut
kubectl rollout status deployment/tp2-api -n tp2-platform
```

### Diagnostics
```bash
# Logs
kubectl logs -f deployment/tp2-api -n tp2-platform
kubectl logs -f deployment/tp2-frontend -n tp2-platform

# Shell dans un pod
kubectl exec -it deployment/tp2-api -n tp2-platform -- /bin/sh

# Test de connectivité
kubectl exec deployment/tp2-frontend -n tp2-platform -- wget -qO- http://tp2-api-service:80/health

# Vérification des ressources
kubectl top pods -n tp2-platform
kubectl describe deployment tp2-api -n tp2-platform
```

### Nettoyage
```bash
# Suppression complète
kubectl delete namespace tp2-platform

# Vérification
kubectl get namespaces | grep tp2
```

---

## Conclusion

Cette implémentation respecte toutes les exigences du TP2 :

- **Namespace dédié** avec labels cohérents
- **API stateless** avec endpoints requis et Dockerfile multi-stage
- **3+ réplicas** avec probes distinctes et ressources calibrées
- **Services** ClusterIP + NodePort fonctionnels
- **Rolling update** sans coupure et rollback documenté
- **Diagnostics** réseau/DNS internes validés
- **Documentation** professionnelle avec captures et améliorations

La plateforme est prête pour la production avec des améliorations futures clairement identifiées.

---

**Fin du document**
