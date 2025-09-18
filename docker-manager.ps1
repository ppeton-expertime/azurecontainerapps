# Script PowerShell pour gérer Docker avec l'API FastAPI
# Usage: .\docker-manager.ps1 [action]
# Actions: build, run, stop, logs, clean, test

param(
    [Parameter(Position=0)]
    [ValidateSet("build", "run", "stop", "logs", "clean", "test", "push", "deploy", "help")]
    [string]$Action = "help"
)

$ImageName = "fastapi-random-api"
$ContainerName = "fastapi-api"
$Port = "8000"

# Fonction pour charger les variables d'environnement depuis le fichier .env
function Load-EnvVariables {
    $envFile = ".\.env"
    if (Test-Path $envFile) {
        Get-Content $envFile | ForEach-Object {
            if ($_ -match "^([^#].*)=(.*)$") {
                $name = $matches[1].Trim()
                $value = $matches[2].Trim()
                [Environment]::SetEnvironmentVariable($name, $value, "Process")
            }
        }
        return $true
    } else {
        Write-Host "⚠️  Fichier .env non trouvé" -ForegroundColor Yellow
        return $false
    }
}

function Show-Help {
    Write-Host "=== Gestionnaire Docker pour l'API FastAPI ===" -ForegroundColor Green
    Write-Host ""
    Write-Host "Usage: .\docker-manager.ps1 [action]" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Actions disponibles:" -ForegroundColor Cyan
    Write-Host "  build   - Construire l'image Docker" -ForegroundColor White
    Write-Host "  run     - Lancer le conteneur" -ForegroundColor White
    Write-Host "  stop    - Arrêter le conteneur" -ForegroundColor White
    Write-Host "  logs    - Afficher les logs du conteneur" -ForegroundColor White
    Write-Host "  test    - Tester l'API dans le conteneur" -ForegroundColor White
    Write-Host "  push    - Pousser l'image vers Azure Container Registry" -ForegroundColor White
    Write-Host "  deploy  - Construire, tagger et pousser vers ACR" -ForegroundColor White
    Write-Host "  clean   - Nettoyer (arrêter et supprimer le conteneur)" -ForegroundColor White
    Write-Host "  help    - Afficher cette aide" -ForegroundColor White
    Write-Host ""
    Write-Host "Exemples:" -ForegroundColor Cyan
    Write-Host "  .\docker-manager.ps1 build" -ForegroundColor Gray
    Write-Host "  .\docker-manager.ps1 run" -ForegroundColor Gray
    Write-Host "  .\docker-manager.ps1 push" -ForegroundColor Gray
    Write-Host "  .\docker-manager.ps1 deploy" -ForegroundColor Gray
}

function Test-Docker {
    try {
        docker --version | Out-Null
        return $true
    } catch {
        Write-Host "❌ Docker n'est pas installé ou n'est pas accessible" -ForegroundColor Red
        Write-Host "Veuillez installer Docker Desktop et vous assurer qu'il est démarré" -ForegroundColor Yellow
        return $false
    }
}

function Build-Image {
    Write-Host "🔨 Construction de l'image Docker..." -ForegroundColor Cyan
    
    if (-not (Test-Docker)) { return }
    
    try {
        docker build -t $ImageName .
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Image construite avec succès" -ForegroundColor Green
            docker images | Select-String $ImageName
        } else {
            Write-Host "❌ Erreur lors de la construction de l'image" -ForegroundColor Red
        }
    } catch {
        Write-Host "❌ Erreur: $($_.Exception.Message)" -ForegroundColor Red
    }
}

function Run-Container {
    Write-Host "🚀 Lancement du conteneur..." -ForegroundColor Cyan
    
    if (-not (Test-Docker)) { return }
    
    # Vérifier si le conteneur existe déjà
    $existingContainer = docker ps -a -q -f name=$ContainerName
    if ($existingContainer) {
        Write-Host "⚠️  Un conteneur '$ContainerName' existe déjà" -ForegroundColor Yellow
        $running = docker ps -q -f name=$ContainerName
        if ($running) {
            Write-Host "📦 Le conteneur est déjà en cours d'exécution" -ForegroundColor Green
            Write-Host "URL: http://localhost:$Port" -ForegroundColor Cyan
            return
        } else {
            Write-Host "🔄 Redémarrage du conteneur existant..." -ForegroundColor Yellow
            docker start $ContainerName
        }
    } else {
        # Créer et lancer un nouveau conteneur
        try {
            docker run -d -p ${Port}:8000 --name $ContainerName $ImageName
            if ($LASTEXITCODE -eq 0) {
                Write-Host "✅ Conteneur lancé avec succès" -ForegroundColor Green
            } else {
                Write-Host "❌ Erreur lors du lancement du conteneur" -ForegroundColor Red
                return
            }
        } catch {
            Write-Host "❌ Erreur: $($_.Exception.Message)" -ForegroundColor Red
            return
        }
    }
    
    Write-Host "📦 Conteneur en cours d'exécution" -ForegroundColor Green
    Write-Host "URL de l'API: http://localhost:$Port" -ForegroundColor Cyan
    Write-Host "Documentation: http://localhost:$Port/docs" -ForegroundColor Cyan
    
    # Attendre quelques secondes que l'API soit prête
    Write-Host "⏳ Attente du démarrage de l'API..." -ForegroundColor Yellow
    Start-Sleep -Seconds 3
}

function Stop-Container {
    Write-Host "🛑 Arrêt du conteneur..." -ForegroundColor Cyan
    
    if (-not (Test-Docker)) { return }
    
    $running = docker ps -q -f name=$ContainerName
    if ($running) {
        docker stop $ContainerName
        Write-Host "✅ Conteneur arrêté" -ForegroundColor Green
    } else {
        Write-Host "⚠️  Le conteneur n'est pas en cours d'exécution" -ForegroundColor Yellow
    }
}

function Show-Logs {
    Write-Host "📋 Logs du conteneur..." -ForegroundColor Cyan
    
    if (-not (Test-Docker)) { return }
    
    $container = docker ps -a -q -f name=$ContainerName
    if ($container) {
        docker logs $ContainerName
    } else {
        Write-Host "⚠️  Le conteneur '$ContainerName' n'existe pas" -ForegroundColor Yellow
    }
}

function Test-API {
    Write-Host "🧪 Test de l'API dans le conteneur..." -ForegroundColor Cyan
    
    $running = docker ps -q -f name=$ContainerName
    if (-not $running) {
        Write-Host "⚠️  Le conteneur n'est pas en cours d'exécution" -ForegroundColor Yellow
        Write-Host "Lancez d'abord: .\docker-manager.ps1 run" -ForegroundColor Gray
        return
    }
    
    $baseUrl = "http://localhost:$Port"
    
    try {
        Write-Host "📍 Test de santé..." -ForegroundColor White
        $health = Invoke-RestMethod -Uri "$baseUrl/health" -Method Get -TimeoutSec 10
        Write-Host "✅ API accessible - Status: $($health.status)" -ForegroundColor Green
        
        Write-Host "📍 Test de génération..." -ForegroundColor White
        $body = @{
            date_debut = "2024-01-01"
            date_fin = "2024-12-31"
            cp_list = @("75001")
            segment = "ID_01"
        } | ConvertTo-Json
        
        $result = Invoke-RestMethod -Uri "$baseUrl/generate" -Method Post -Body $body -ContentType "application/json" -TimeoutSec 10
        Write-Host "✅ Génération réussie - Nombre: $($result.nombre_aleatoire)" -ForegroundColor Green
        
    } catch {
        Write-Host "❌ Erreur lors du test: $($_.Exception.Message)" -ForegroundColor Red
    }
}

function Clean-Docker {
    Write-Host "🧹 Nettoyage Docker..." -ForegroundColor Cyan
    
    if (-not (Test-Docker)) { return }
    
    # Arrêter le conteneur s'il est en cours d'exécution
    $running = docker ps -q -f name=$ContainerName
    if ($running) {
        Write-Host "🛑 Arrêt du conteneur..." -ForegroundColor Yellow
        docker stop $ContainerName
    }
    
    # Supprimer le conteneur s'il existe
    $container = docker ps -a -q -f name=$ContainerName
    if ($container) {
        Write-Host "🗑️  Suppression du conteneur..." -ForegroundColor Yellow
        docker rm $ContainerName
    }
    
    Write-Host "✅ Nettoyage terminé" -ForegroundColor Green
}

function Push-ToACR {
    Write-Host "🚀 Push vers Azure Container Registry..." -ForegroundColor Cyan
    
    if (-not (Test-Docker)) { return }
    
    # Charger les variables d'environnement
    if (-not (Load-EnvVariables)) {
        Write-Host "❌ Impossible de charger les variables d'environnement depuis .env" -ForegroundColor Red
        return
    }
    
    $acrUrl = $env:AZURE_CONTAINER_REGISTRY_URL
    $acrUsername = $env:AZURE_CONTAINER_ADMIN_USERNAME
    $acrPassword = $env:AZURE_CONTAINER_ADMIN_PASSWORD
    
    if (-not $acrUrl -or -not $acrUsername -or -not $acrPassword) {
        Write-Host "❌ Variables d'environnement manquantes dans .env:" -ForegroundColor Red
        Write-Host "   AZURE_CONTAINER_REGISTRY_URL: $($acrUrl -ne $null)" -ForegroundColor Yellow
        Write-Host "   AZURE_CONTAINER_ADMIN_USERNAME: $($acrUsername -ne $null)" -ForegroundColor Yellow
        Write-Host "   AZURE_CONTAINER_ADMIN_PASSWORD: $($acrPassword -ne $null)" -ForegroundColor Yellow
        return
    }
    
    # Vérifier que l'image locale existe
    $localImage = docker images -q $ImageName
    if (-not $localImage) {
        Write-Host "❌ Image locale '$ImageName' non trouvée" -ForegroundColor Red
        Write-Host "Construisez d'abord l'image avec: .\docker-manager.ps1 build" -ForegroundColor Yellow
        return
    }
    
    $remoteImageName = "$acrUrl/$ImageName"
    $timestamp = Get-Date -Format "yyyyMMdd-HHmm"
    
    try {
        # Connexion à ACR
        Write-Host "🔐 Connexion à Azure Container Registry..." -ForegroundColor Yellow
        $loginResult = docker login $acrUrl --username $acrUsername --password $acrPassword 2>&1
        if ($LASTEXITCODE -ne 0) {
            Write-Host "❌ Échec de la connexion à ACR" -ForegroundColor Red
            Write-Host $loginResult -ForegroundColor Red
            return
        }
        Write-Host "✅ Connexion réussie à ACR" -ForegroundColor Green
        
        # Tag de l'image avec la version latest
        Write-Host "🏷️  Tag de l'image pour ACR..." -ForegroundColor Yellow
        docker tag $ImageName "${remoteImageName}:latest"
        docker tag $ImageName "${remoteImageName}:${timestamp}"
        
        if ($LASTEXITCODE -ne 0) {
            Write-Host "❌ Échec du tag de l'image" -ForegroundColor Red
            return
        }
        
        # Push vers ACR
        Write-Host "📤 Push de l'image vers ACR..." -ForegroundColor Yellow
        Write-Host "   -> ${remoteImageName}:latest" -ForegroundColor Gray
        docker push "${remoteImageName}:latest"
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Push 'latest' réussi" -ForegroundColor Green
        } else {
            Write-Host "❌ Échec du push 'latest'" -ForegroundColor Red
            return
        }
        
        Write-Host "   -> ${remoteImageName}:${timestamp}" -ForegroundColor Gray
        docker push "${remoteImageName}:${timestamp}"
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Push avec timestamp réussi" -ForegroundColor Green
        } else {
            Write-Host "❌ Échec du push avec timestamp" -ForegroundColor Red
            return
        }
        
        Write-Host "🎉 Image poussée avec succès vers ACR!" -ForegroundColor Green
        Write-Host "Images disponibles:" -ForegroundColor Cyan
        Write-Host "   - ${remoteImageName}:latest" -ForegroundColor White
        Write-Host "   - ${remoteImageName}:${timestamp}" -ForegroundColor White
        
    } catch {
        Write-Host "❌ Erreur lors du push: $($_.Exception.Message)" -ForegroundColor Red
    }
}

function Deploy-ToACR {
    Write-Host "🚀 Déploiement complet vers Azure Container Registry..." -ForegroundColor Cyan
    
    # 1. Construction de l'image
    Write-Host "📋 Étape 1/3: Construction de l'image" -ForegroundColor Yellow
    Build-Image
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Échec de la construction, arrêt du déploiement" -ForegroundColor Red
        return
    }
    
    # 2. Push vers ACR
    Write-Host "📋 Étape 2/3: Push vers ACR" -ForegroundColor Yellow
    Push-ToACR
    
    # 3. Nettoyage des images locales taggées
    Write-Host "📋 Étape 3/3: Nettoyage des tags locaux" -ForegroundColor Yellow
    if (Load-EnvVariables) {
        $acrUrl = $env:AZURE_CONTAINER_REGISTRY_URL
        if ($acrUrl) {
            $remoteImageName = "$acrUrl/$ImageName"
            try {
                docker rmi "${remoteImageName}:latest" 2>$null
                docker rmi "${remoteImageName}:$(Get-Date -Format 'yyyyMMdd-HHmm')" 2>$null
                Write-Host "✅ Tags locaux nettoyés" -ForegroundColor Green
            } catch {
                # Ignorer les erreurs de nettoyage
            }
        }
    }
    
    Write-Host "🎉 Déploiement terminé!" -ForegroundColor Green
}

# Exécution de l'action demandée
switch ($Action) {
    "build" { Build-Image }
    "run" { Run-Container }
    "stop" { Stop-Container }
    "logs" { Show-Logs }
    "test" { Test-API }
    "push" { Push-ToACR }
    "deploy" { Deploy-ToACR }
    "clean" { Clean-Docker }
    "help" { Show-Help }
    default { Show-Help }
}
