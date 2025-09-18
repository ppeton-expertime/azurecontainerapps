import requests
import json

# URL de base de l'API (à adapter selon votre déploiement)
BASE_URL = "http://localhost:8000"

def test_api():
    """Test de l'API FastAPI"""
    
    # Test 1: Endpoint de santé
    print("=== Test de l'endpoint de santé ===")
    response = requests.get(f"{BASE_URL}/health")
    print(f"Status: {response.status_code}")
    print(f"Response: {response.json()}")
    print()
    
    # Test 2: Endpoint racine
    print("=== Test de l'endpoint racine ===")
    response = requests.get(f"{BASE_URL}/")
    print(f"Status: {response.status_code}")
    print(f"Response: {response.json()}")
    print()
    
    # Test 3: Génération avec POST (données valides)
    print("=== Test POST avec données valides ===")
    data = {
        "date_debut": "2024-01-01",
        "date_fin": "2024-12-31",
        "cp_list": ["75001", "69001", "13001", "33000"],
        "segment": "ID_25"
    }
    
    response = requests.post(f"{BASE_URL}/generate", json=data)
    print(f"Status: {response.status_code}")
    print(f"Response: {json.dumps(response.json(), indent=2)}")
    print()
    
    # Test 4: Génération avec GET
    print("=== Test GET avec paramètres ===")
    params = {
        "date_debut": "2024-06-01",
        "date_fin": "2024-06-30",
        "cp_list": "75001,69001,13001",
        "segment": "ID_42"
    }
    
    response = requests.get(f"{BASE_URL}/generate", params=params)
    print(f"Status: {response.status_code}")
    print(f"Response: {json.dumps(response.json(), indent=2)}")
    print()
    
    # Test 5: Test avec données invalides (code postal incorrect)
    print("=== Test avec code postal invalide ===")
    data_invalid = {
        "date_debut": "2024-01-01",
        "date_fin": "2024-12-31",
        "cp_list": ["75001", "INVALID"],
        "segment": "ID_25"
    }
    
    response = requests.post(f"{BASE_URL}/generate", json=data_invalid)
    print(f"Status: {response.status_code}")
    print(f"Response: {response.json()}")
    print()
    
    # Test 6: Test avec segment invalide
    print("=== Test avec segment invalide ===")
    data_invalid_segment = {
        "date_debut": "2024-01-01",
        "date_fin": "2024-12-31",
        "cp_list": ["75001"],
        "segment": "ID_99"  # Invalide car > 97
    }
    
    response = requests.post(f"{BASE_URL}/generate", json=data_invalid_segment)
    print(f"Status: {response.status_code}")
    print(f"Response: {response.json()}")
    print()

def test_multiple_calls():
    """Test de plusieurs appels pour vérifier la randomisation"""
    print("=== Test de randomisation (5 appels) ===")
    
    data = {
        "date_debut": "2024-01-01",
        "date_fin": "2024-12-31",
        "cp_list": ["75001"],
        "segment": "ID_01"
    }
    
    nombres = []
    for i in range(5):
        response = requests.post(f"{BASE_URL}/generate", json=data)
        if response.status_code == 200:
            result = response.json()
            nombre = result["nombre_aleatoire"]
            nombres.append(nombre)
            print(f"Appel {i+1}: {nombre}")
        else:
            print(f"Erreur lors de l'appel {i+1}: {response.status_code}")
    
    print(f"Nombres générés: {nombres}")
    print(f"Tous différents: {len(set(nombres)) == len(nombres)}")

if __name__ == "__main__":
    try:
        test_api()
        test_multiple_calls()
    except requests.exceptions.ConnectionError:
        print("Erreur: Impossible de se connecter à l'API.")
        print("Assurez-vous que l'API est démarrée avec: python main.py")
    except Exception as e:
        print(f"Erreur inattendue: {e}")
