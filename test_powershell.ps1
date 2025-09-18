# Test simple de l'API FastAPI avec PowerShell

# Test 1: Endpoint de santé
Write-Host "=== Test de l'endpoint de santé ===" -ForegroundColor Green
try {
    $healthResponse = Invoke-RestMethod -Uri "http://127.0.0.1:8000/health" -Method GET
    Write-Host "✓ Health check réussi:" -ForegroundColor Green
    $healthResponse | ConvertTo-Json -Depth 3
}
catch {
    Write-Host "✗ Erreur health check: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n=== Test de l'endpoint racine ===" -ForegroundColor Green
try {
    $rootResponse = Invoke-RestMethod -Uri "http://127.0.0.1:8000/" -Method GET
    Write-Host "✓ Endpoint racine réussi:" -ForegroundColor Green
    $rootResponse | ConvertTo-Json -Depth 3
}
catch {
    Write-Host "✗ Erreur endpoint racine: $($_.Exception.Message)" -ForegroundColor Red
}

# Test 2: Génération avec POST (données valides)
Write-Host "`n=== Test POST avec données valides ===" -ForegroundColor Green
$postData = @{
    date_debut = "2024-01-01"
    date_fin = "2024-12-31"
    cp_list = @("75001", "69001", "13001", "33000")
    segment = "ID_25"
} | ConvertTo-Json

try {
    $postResponse = Invoke-RestMethod -Uri "http://127.0.0.1:8000/generate" -Method POST -Body $postData -ContentType "application/json"
    Write-Host "✓ POST réussi:" -ForegroundColor Green
    $postResponse | ConvertTo-Json -Depth 3
}
catch {
    Write-Host "✗ Erreur POST: $($_.Exception.Message)" -ForegroundColor Red
}

# Test 3: Génération avec GET
Write-Host "`n=== Test GET avec paramètres ===" -ForegroundColor Green
$getUrl = "http://127.0.0.1:8000/generate?date_debut=2024-06-01&date_fin=2024-06-30&cp_list=75001,69001&segment=ID_42"
try {
    $getResponse = Invoke-RestMethod -Uri $getUrl -Method GET
    Write-Host "✓ GET réussi:" -ForegroundColor Green
    $getResponse | ConvertTo-Json -Depth 3
}
catch {
    Write-Host "✗ Erreur GET: $($_.Exception.Message)" -ForegroundColor Red
}

# Test 4: Test avec données invalides
Write-Host "`n=== Test avec données invalides ===" -ForegroundColor Green
$invalidData = @{
    date_debut = "2024-01-01"
    date_fin = "2024-12-31"
    cp_list = @("75001", "INVALID")
    segment = "ID_25"
} | ConvertTo-Json

try {
    $invalidResponse = Invoke-RestMethod -Uri "http://127.0.0.1:8000/generate" -Method POST -Body $invalidData -ContentType "application/json"
    Write-Host "✗ Test invalide a réussi (ne devrait pas!)" -ForegroundColor Red
}
catch {
    Write-Host "✓ Validation correcte - erreur attendue: $($_.Exception.Message)" -ForegroundColor Green
}

Write-Host "`n=== Tous les tests terminés ===" -ForegroundColor Cyan
