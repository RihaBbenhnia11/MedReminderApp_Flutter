from fastapi import APIRouter
from pydantic import BaseModel

from services.service_base_donnees import get_connexion
from services.service_conseil_ia import generer_conseil_llm

router = APIRouter()


class ConseilSchema(BaseModel):
    utilisateur_id: int
    nom_utilisateur: str
    type_conseil: str
    contexte: str


@router.post("/generer-conseil")
def generer_conseil(data: ConseilSchema):
    conseil = generer_conseil_llm(
        nom_utilisateur=data.nom_utilisateur,
        type_conseil=data.type_conseil,
        contexte=data.contexte
    )

    connexion = get_connexion()
    curseur = connexion.cursor()

    curseur.execute("""
        INSERT INTO conseils_ia (
            utilisateur_id, type_conseil, contenu, contexte
        )
        VALUES (?, ?, ?, ?)
    """, (
        data.utilisateur_id,
        data.type_conseil,
        conseil,
        data.contexte
    ))

    connexion.commit()
    conseil_id = curseur.lastrowid
    connexion.close()

    return {
        "message": "Conseil généré",
        "conseil_id": conseil_id,
        "conseil": conseil
    }