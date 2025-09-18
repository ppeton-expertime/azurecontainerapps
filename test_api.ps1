# Script de test PowerShell pour l'API FastAPI
# Usage: .\test_api.ps1

$baseUrl = "http://localhost:8000"

Write-Host "=== Test de l'API FastAPI ===" -ForegroundColor Green
Write-Host "URL de base: $baseUrl" -ForegroundColor Yellow
Write-Host ""

# Test 1: Vérification de la santé de l'API
Write-Host "1. Test de santé de l'API..." -ForegroundColor Cyan
try {
    $healthResponse = Invoke-RestMethod -Uri "$baseUrl/health" -Method Get
    Write-Host "✅ API en ligne" -ForegroundColor Green
    Write-Host "Status: $($healthResponse.status)" -ForegroundColor White
    Write-Host "Timestamp: $($healthResponse.timestamp)" -ForegroundColor White
} catch {
    Write-Host "❌ Erreur: L'API n'est pas accessible" -ForegroundColor Red
    Write-Host "Assurez-vous que l'API est démarrée avec: python main.py ou uvicorn main:app --reload" -ForegroundColor Yellow
    exit 1
}

Write-Host ""

# Test 2: Test de l'endpoint racine
Write-Host "2. Test de l'endpoint racine..." -ForegroundColor Cyan
try {
    $rootResponse = Invoke-RestMethod -Uri "$baseUrl/" -Method Get
    Write-Host "✅ Endpoint racine accessible" -ForegroundColor Green
    Write-Host "Message: $($rootResponse.message)" -ForegroundColor White
} catch {
    Write-Host "❌ Erreur sur l'endpoint racine" -ForegroundColor Red
}

Write-Host ""

# Test 3: Test GET avec paramètres
Write-Host "3. Test GET avec paramètres..." -ForegroundColor Cyan
try {
    $getUri = "$baseUrl/generate?date_debut=2024-01-01&date_fin=2024-12-31&cp_list=75001,69001,13001&segment=ID_25"
    $getResponse = Invoke-RestMethod -Uri $getUri -Method Get
    Write-Host "✅ Test GET réussi" -ForegroundColor Green
    Write-Host "Nombre généré: $($getResponse.nombre_aleatoire)" -ForegroundColor White
    Write-Host "Codes postaux: $($getResponse.cp_list -join ', ')" -ForegroundColor White
    Write-Host "Segment: $($getResponse.segment)" -ForegroundColor White
} catch {
    Write-Host "❌ Erreur sur le test GET" -ForegroundColor Red
    Write-Host "Erreur: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""

# Test 4: Test POST avec JSON
Write-Host "4. Test POST avec JSON..." -ForegroundColor Cyan
try {
    $postBody = @{
        date_debut = "2024-06-01"
        date_fin = "2024-06-30"
        cp_list = @("75001", "69001", "13001", "33000")
        segment = "ID_42"
    } | ConvertTo-Json

    $postResponse = Invoke-RestMethod -Uri "$baseUrl/generate" -Method Post -Body $postBody -ContentType "application/json"
    Write-Host "✅ Test POST réussi" -ForegroundColor Green
    Write-Host "Nombre généré: $($postResponse.nombre_aleatoire)" -ForegroundColor White
    Write-Host "Période: $($postResponse.date_debut) à $($postResponse.date_fin)" -ForegroundColor White
    Write-Host "Codes postaux: $($postResponse.cp_list -join ', ')" -ForegroundColor White
    Write-Host "Segment: $($postResponse.segment)" -ForegroundColor White
    Write-Host "Timestamp: $($postResponse.timestamp)" -ForegroundColor White
} catch {
    Write-Host "❌ Erreur sur le test POST" -ForegroundColor Red
    Write-Host "Erreur: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""

# Test 5: Test avec données invalides
Write-Host "5. Test avec données invalides (doit échouer)..." -ForegroundColor Cyan
try {
    $invalidBody = @{
        date_debut = "2024-01-01"
        date_fin = "2024-12-31"
        cp_list = @("INVALID", "75001")
        segment = "ID_25"
    } | ConvertTo-Json

    $invalidResponse = Invoke-RestMethod -Uri "$baseUrl/generate" -Method Post -Body $invalidBody -ContentType "application/json"
    Write-Host "❌ Le test aurait dû échouer" -ForegroundColor Red
} catch {
    Write-Host "✅ Validation correcte - erreur attendue pour données invalides" -ForegroundColor Green
    $errorDetails = $_.ErrorDetails.Message | ConvertFrom-Json
    Write-Host "Message d'erreur: $($errorDetails.detail)" -ForegroundColor Yellow
}

Write-Host ""

# Test de randomisation
Write-Host "6. Test de randomisation (5 appels)..." -ForegroundColor Cyan
$nombres = @()
for ($i = 1; $i -le 5; $i++) {
    try {
        $randomBody = @{
            date_debut = "2024-01-01"
            date_fin = "2024-12-31"
            cp_list = @("75001")
            segment = "ID_01"
        } | ConvertTo-Json

        $randomResponse = Invoke-RestMethod -Uri "$baseUrl/generate" -Method Post -Body $randomBody -ContentType "application/json"
        $nombre = $randomResponse.nombre_aleatoire
        $nombres += $nombre
        Write-Host "Appel $i : $nombre" -ForegroundColor White
    } catch {
        Write-Host "❌ Erreur sur l'appel $i" -ForegroundColor Red
    }
}

$nombresUniques = $nombres | Sort-Object -Unique
Write-Host "Nombres générés: $($nombres -join ', ')" -ForegroundColor White
Write-Host "Nombres uniques: $($nombresUniques.Count)/$($nombres.Count)" -ForegroundColor White

Write-Host ""
Write-Host "=== Tests terminés ===" -ForegroundColor Green
Write-Host "Pour accéder à la documentation interactive:" -ForegroundColor Yellow
Write-Host "- Swagger UI: $baseUrl/docs" -ForegroundColor Cyan
Write-Host "- ReDoc: $baseUrl/redoc" -ForegroundColor Cyan
