# API FastAPI - Générateur de Nombres Aléatoires

Cette API FastAPI génère des nombres aléatoires entre 0 et 999999 basés sur des critères géographiques et temporels.

## Fonctionnalités

- **Validation stricte** des paramètres d'entrée
- **Deux endpoints** : POST et GET pour plus de flexibilité
- **Documentation automatique** avec Swagger UI
- **Gestion d'erreurs** complète
- **Validation des codes postaux français**
- **Validation des segments** (ID_01 à ID_97)

## Installation et Lancement

### Prérequis
- Python 3.11 ou supérieur
- Docker Desktop (pour la containerisation)
- Azure Container Registry (pour le déploiement)

### Configuration
1. Créez un fichier `.env` à la racine du projet pour Azure Container Registry (optionnel) :
```properties
AZURE_CONTAINER_REGISTRY_URL=your-registry.azurecr.io
AZURE_CONTAINER_ADMIN_USERNAME=your-username
AZURE_CONTAINER_ADMIN_PASSWORD=your-password
```

2. Installez les dépendances :
```bash
pip install -r requirements.txt
```

3. Lancez l'API (plusieurs options) :

### Option 1 : Lancement direct
```bash
python main.py
```

### Option 2 : Avec uvicorn (recommandé pour le développement)
```bash
uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

### Option 3 : En arrière-plan avec uvicorn
```bash
uvicorn main:app --host 0.0.0.0 --port 8000 --reload &
```

### Option 4 : Sur Windows avec PowerShell
```powershell
python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

L'API sera accessible sur `http://localhost:8000` ou `http://127.0.0.1:8000`

## Accès à la Documentation

Une fois l'API lancée, vous pouvez accéder à :
- **Documentation Swagger UI** : `http://localhost:8000/docs`
- **Documentation ReDoc** : `http://localhost:8000/redoc`
- **Schéma OpenAPI JSON** : `http://localhost:8000/openapi.json`

## Endpoints

### GET /
Point d'entrée principal avec informations sur l'API.

### GET /health
Vérification de l'état de santé de l'API.

### POST /generate
Génère un nombre aléatoire basé sur les paramètres fournis.

**Paramètres requis :**
- `date_debut` : Date de début au format YYYY-MM-DD
- `date_fin` : Date de fin au format YYYY-MM-DD (doit être >= date_debut)
- `cp_list` : Liste des codes postaux français (5 chiffres)
- `segment` : ID du segment (ID_01 à ID_97)

**Exemple de requête POST :**
```json
{
  "date_debut": "2024-01-01",
  "date_fin": "2024-12-31",
  "cp_list": ["75001", "69001", "13001"],
  "segment": "ID_25"
}
```

### GET /generate
Version GET pour faciliter les tests (codes postaux séparés par des virgules).

**Exemple :**
```
GET /generate?date_debut=2024-01-01&date_fin=2024-12-31&cp_list=75001,69001,13001&segment=ID_25
```

## Validation des Données

### Codes Postaux
- Doivent contenir exactement 5 chiffres
- Doivent être des codes postaux français valides (01-95, 97 pour DOM-TOM)

### Segments
- Format : ID_XX où XX est un nombre entre 01 et 97
- Exemples valides : ID_01, ID_25, ID_97
- Exemples invalides : ID_00, ID_98, ID_ABC

### Dates
- Format : YYYY-MM-DD
- La date de fin doit être postérieure ou égale à la date de début

## Réponse

```json
{
  "date_debut": "2024-01-01",
  "date_fin": "2024-12-31",
  "cp_list": ["75001", "69001", "13001"],
  "segment": "ID_25",
  "nombre_aleatoire": 456789,
  "timestamp": "2024-01-15T10:30:45.123456"
}
```

## Test Rapide

### 1. Test de santé de l'API
```bash
curl http://localhost:8000/health
```

### 2. Test avec PowerShell (Windows)
```powershell
# Test simple GET
Invoke-RestMethod -Uri "http://localhost:8000/health" -Method Get

# Test de génération avec paramètres GET
$uri = "http://localhost:8000/generate?date_debut=2024-01-01&date_fin=2024-12-31&cp_list=75001,69001&segment=ID_25"
Invoke-RestMethod -Uri $uri -Method Get

# Test POST avec données JSON
$body = @{
    date_debut = "2024-01-01"
    date_fin = "2024-12-31"
    cp_list = @("75001", "69001", "13001")
    segment = "ID_25"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:8000/generate" -Method Post -Body $body -ContentType "application/json"
```

### 3. Test avec curl
```bash
# Test de santé
curl http://localhost:8000/health

# Test GET avec paramètres
curl "http://localhost:8000/generate?date_debut=2024-01-01&date_fin=2024-12-31&cp_list=75001,69001&segment=ID_25"

# Test POST avec JSON
curl -X POST "http://localhost:8000/generate" \
     -H "Content-Type: application/json" \
     -d '{
       "date_debut": "2024-01-01",
       "date_fin": "2024-12-31",
       "cp_list": ["75001", "69001", "13001"],
       "segment": "ID_25"
     }'
```

## Documentation Interactive

Une fois l'API lancée, vous pouvez accéder à :
- **Swagger UI** : `http://localhost:8000/docs`
- **ReDoc** : `http://localhost:8000/redoc`

## Tests

### Script de test Python
Exécutez le fichier de test Python pour vérifier le bon fonctionnement :
```bash
python test_api.py
```

### Script de test PowerShell (Windows)
Pour les utilisateurs Windows, utilisez le script PowerShell :
```powershell
.\test_api.ps1
```

Ces scripts testent :
- Tous les endpoints
- La validation des données
- La génération de nombres aléatoires
- Les cas d'erreur

## Déploiement avec Docker

### Prérequis
- Docker Desktop installé et démarré sur votre machine
- Vérifiez que Docker fonctionne : `docker --version`

### Construction de l'image Docker
```bash
# Construction de l'image
docker build -t fastapi-random-api .

# Vérification que l'image a été créée
docker images | grep fastapi-random-api
```

### Script de gestion Docker (PowerShell)
Pour simplifier la gestion Docker sur Windows, utilisez le script PowerShell :
```powershell
# Construire l'image
.\docker-manager.ps1 build

# Lancer le conteneur
.\docker-manager.ps1 run

# Tester l'API
.\docker-manager.ps1 test

# Voir les logs
.\docker-manager.ps1 logs

# Arrêter le conteneur
.\docker-manager.ps1 stop

# Pousser vers Azure Container Registry
.\docker-manager.ps1 push

# Déploiement complet (build + push vers ACR)
.\docker-manager.ps1 deploy

# Nettoyer (arrêter et supprimer)
.\docker-manager.ps1 clean
```

### Push vers Azure Container Registry
Pour pousser l'image vers Azure Container Registry, assurez-vous d'avoir un fichier `.env` avec vos identifiants ACR :
```properties
AZURE_CONTAINER_REGISTRY_URL=your-registry.azurecr.io
AZURE_CONTAINER_ADMIN_USERNAME=your-username
AZURE_CONTAINER_ADMIN_PASSWORD=your-password
```

Puis utilisez :
```powershell
# Construction et push en une seule commande
.\docker-manager.ps1 deploy

# Ou étape par étape
.\docker-manager.ps1 build
.\docker-manager.ps1 push
```

### Lancement du conteneur
```bash
# Lancement en mode détaché sur le port 8000
docker run -d -p 8000:8000 --name fastapi-api fastapi-random-api

# Vérification que le conteneur fonctionne
docker ps

# Consultation des logs
docker logs fastapi-api
```

### Commandes Docker utiles
```bash
# Arrêter le conteneur
docker stop fastapi-api

# Redémarrer le conteneur
docker start fastapi-api

# Supprimer le conteneur
docker rm fastapi-api

# Supprimer l'image
docker rmi fastapi-random-api

# Accéder au shell du conteneur (pour débogage)
docker exec -it fastapi-api /bin/bash
```

### Test de l'API dans Docker
Une fois le conteneur lancé, l'API sera accessible sur :
- http://localhost:8000
- Documentation : http://localhost:8000/docs

```bash
# Test rapide avec curl
curl http://localhost:8000/health
```

## Déploiement sur Azure Container Apps

Pour déployer cette API sur Azure Container Apps :

1. **Poussez l'image vers Azure Container Registry :**
```bash
# Tag de l'image pour ACR
docker tag fastapi-random-api <your-registry>.azurecr.io/fastapi-random-api:latest

# Push vers ACR
docker push <your-registry>.azurecr.io/fastapi-random-api:latest
```

2. **Déployez sur Azure Container Apps via Azure CLI ou le portail Azure**

## Gestion des Erreurs

L'API retourne des codes d'erreur HTTP appropriés :
- **400** : Erreur de validation des paramètres
- **422** : Erreur de format des données
- **500** : Erreur interne du serveur

Chaque erreur inclut un message détaillé pour faciliter le débogage.
