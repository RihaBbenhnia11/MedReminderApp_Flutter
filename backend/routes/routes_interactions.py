from fastapi import APIRouter, HTTPException
from pydantic import BaseModel

from services.service_base_donnees import get_connexion
from services.service_interaction import predire_interaction

router = APIRouter()


class InteractionSchema(BaseModel):
    utilisateur_id: int
    medicament_1: str
    medicament_2: str


@router.post("/verifier-interaction")
def verifier_interaction(data: InteractionSchema):
    try:
        resultat_prediction = predire_interaction(
            data.medicament_1,
            data.medicament_2
        )

        connexion = get_connexion()
        curseur = connexion.cursor()

        curseur.execute("""
            INSERT INTO verifications_interactions (
                utilisateur_id, medicament_1, medicament_2,
                resultat, confiance, modele
            )
            VALUES (?, ?, ?, ?, ?, ?)
        """, (
            data.utilisateur_id,
            resultat_prediction["medicament_1"],
            resultat_prediction["medicament_2"],
            resultat_prediction["resultat"],
            resultat_prediction["confiance"],
            resultat_prediction["modele"]
        ))

        connexion.commit()
        connexion.close()

        return {
            "message": "Vérification terminée",
            "interaction": resultat_prediction
        }

    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Erreur modèle IA : {str(e)}")