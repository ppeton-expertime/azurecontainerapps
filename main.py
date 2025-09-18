from fastapi import FastAPI, HTTPException, Query
from pydantic import BaseModel, Field, field_validator, model_validator
from pydantic_core import ValidationError
from typing import List, Self
import random
from datetime import datetime
import re

app = FastAPI(
    title="API FastAPI pour génération de nombres aléatoires",
    description="API qui génère un nombre aléatoire basé sur des critères géographiques et temporels",
    version="1.0.0"
)

class RequestModel(BaseModel):
    date_debut: str = Field(..., description="Date de début au format YYYY-MM-DD")
    date_fin: str = Field(..., description="Date de fin au format YYYY-MM-DD")
    cp_list: List[str] = Field(..., description="Liste des codes postaux français (5 chiffres)")
    segment: str = Field(..., description="ID du segment (ID_01 à ID_97)")
    
    @field_validator('date_debut', 'date_fin')
    @classmethod
    def validate_date_format(cls, v):
        try:
            datetime.strptime(v, '%Y-%m-%d')
            return v
        except ValueError:
            raise ValueError('La date doit être au format YYYY-MM-DD')
    
    @model_validator(mode='after')
    def validate_date_order(self) -> Self:
        date_debut = datetime.strptime(self.date_debut, '%Y-%m-%d')
        date_fin = datetime.strptime(self.date_fin, '%Y-%m-%d')
        if date_fin < date_debut:
            raise ValueError('La date de fin doit être postérieure à la date de début')
        return self
    
    @field_validator('cp_list')
    @classmethod
    def validate_postal_codes(cls, v):
        if not v:
            raise ValueError('La liste des codes postaux ne peut pas être vide')
        
        # Regex pour valider les codes postaux français (5 chiffres)
        cp_pattern = re.compile(r'^\d{5}$')
        
        for cp in v:
            if not cp_pattern.match(cp):
                raise ValueError(f'Code postal invalide: {cp}. Les codes postaux doivent contenir 5 chiffres.')
            
            # Vérification que le code postal commence par un chiffre valide (01-95, 2A, 2B)
            if not (cp.startswith(('01', '02', '03', '04', '05', '06', '07', '08', '09')) or
                    cp.startswith(tuple(f'{i:02d}' for i in range(10, 96))) or
                    cp.startswith('97')):  # DOM-TOM
                raise ValueError(f'Code postal français invalide: {cp}')
        
        return v
    
    @field_validator('segment')
    @classmethod
    def validate_segment(cls, v):
        # Regex pour valider le format ID_XX où XX est entre 01 et 97
        segment_pattern = re.compile(r'^ID_([0-9]{2})$')
        match = segment_pattern.match(v)
        
        if not match:
            raise ValueError('Le segment doit être au format ID_XX où XX est un nombre à 2 chiffres')
        
        segment_num = int(match.group(1))
        if not (1 <= segment_num <= 97):
            raise ValueError('Le segment doit être entre ID_01 et ID_97')
        
        return v

class ResponseModel(BaseModel):
    date_debut: str
    date_fin: str
    cp_list: List[str]
    segment: str
    nombre_aleatoire: int
    timestamp: str

@app.get("/")
async def root():
    return {
        "message": "API FastAPI pour génération de nombres aléatoires",
        "endpoints": {
            "POST /generate": "Génère un nombre aléatoire basé sur les paramètres fournis",
            "GET /health": "Vérifie l'état de santé de l'API"
        }
    }

@app.get("/health")
async def health_check():
    return {"status": "healthy", "timestamp": datetime.now().isoformat()}

@app.post("/generate", response_model=ResponseModel)
async def generate_random_number(request: RequestModel):
    """
    Génère un nombre aléatoire entre 0 et 999999 basé sur les paramètres fournis.
    
    - **date_debut**: Date de début au format YYYY-MM-DD
    - **date_fin**: Date de fin au format YYYY-MM-DD
    - **cp_list**: Liste des codes postaux français (5 chiffres)
    - **segment**: ID du segment (ID_01 à ID_97)
    """
    try:
        # Génération du nombre aléatoire entre 0 et 999999
        nombre_aleatoire = random.randint(0, 999999)
        
        # Création de la réponse
        response = ResponseModel(
            date_debut=request.date_debut,
            date_fin=request.date_fin,
            cp_list=request.cp_list,
            segment=request.segment,
            nombre_aleatoire=nombre_aleatoire,
            timestamp=datetime.now().isoformat()
        )
        
        return response
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Erreur interne: {str(e)}")

@app.get("/generate")
async def generate_random_number_get(
    date_debut: str = Query(..., description="Date de début (YYYY-MM-DD)"),
    date_fin: str = Query(..., description="Date de fin (YYYY-MM-DD)"),
    cp_list: str = Query(..., description="Codes postaux séparés par des virgules"),
    segment: str = Query(..., description="Segment (ID_01 à ID_97)")
):
    """
    Version GET de l'endpoint de génération (pour faciliter les tests).
    Les codes postaux doivent être séparés par des virgules.
    """
    try:
        # Conversion de la chaîne de codes postaux en liste
        cp_list_array = [cp.strip() for cp in cp_list.split(',')]
        
        # Création du modèle de requête
        request_model = RequestModel(
            date_debut=date_debut,
            date_fin=date_fin,
            cp_list=cp_list_array,
            segment=segment
        )
        
        # Génération du nombre aléatoire
        nombre_aleatoire = random.randint(0, 999999)
        
        response = ResponseModel(
            date_debut=request_model.date_debut,
            date_fin=request_model.date_fin,
            cp_list=request_model.cp_list,
            segment=request_model.segment,
            nombre_aleatoire=nombre_aleatoire,
            timestamp=datetime.now().isoformat()
        )
        
        return response
        
    except ValueError as e:
        raise HTTPException(status_code=400, detail=f"Erreur de validation: {str(e)}")
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Erreur interne: {str(e)}")

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
