from fastapi import APIRouter, HTTPException
from pydantic import BaseModel, EmailStr

from services.service_base_donnees import get_connexion
from services.service_securite import crypter_mot_de_passe, verifier_mot_de_passe

router = APIRouter()


class InscriptionSchema(BaseModel):
    nom: str
    email: EmailStr
    mot_de_passe: str
    age: int | None = None


class ConnexionSchema(BaseModel):
    email: EmailStr
    mot_de_passe: str


@router.post("/inscription")
def inscription(data: InscriptionSchema):
    connexion = get_connexion()
    curseur = connexion.cursor()

    curseur.execute(
        "SELECT id FROM utilisateurs WHERE email = ?",
        (data.email,)
    )
    utilisateur_existe = curseur.fetchone()

    if utilisateur_existe:
        connexion.close()
        raise HTTPException(status_code=400, detail="Cet email existe déjà")

    mot_de_passe_crypte = crypter_mot_de_passe(data.mot_de_passe)

    curseur.execute("""
        INSERT INTO utilisateurs (nom, email, mot_de_passe, age)
        VALUES (?, ?, ?, ?)
    """, (data.nom, data.email, mot_de_passe_crypte, data.age))

    connexion.commit()
    utilisateur_id = curseur.lastrowid
    connexion.close()

    return {
        "message": "Inscription réussie",
        "utilisateur": {
            "id": utilisateur_id,
            "nom": data.nom,
            "email": data.email,
            "age": data.age
        }
    }


@router.post("/connexion")
def connexion_utilisateur(data: ConnexionSchema):
    connexion = get_connexion()
    curseur = connexion.cursor()

    curseur.execute(
        "SELECT * FROM utilisateurs WHERE email = ?",
        (data.email,)
    )
    utilisateur = curseur.fetchone()
    connexion.close()

    if utilisateur is None:
        raise HTTPException(status_code=404, detail="Utilisateur introuvable")

    if not verifier_mot_de_passe(data.mot_de_passe, utilisateur["mot_de_passe"]):
        raise HTTPException(status_code=401, detail="Mot de passe incorrect")

    return {
        "message": "Connexion réussie",
        "utilisateur": {
            "id": utilisateur["id"],
            "nom": utilisateur["nom"],
            "email": utilisateur["email"],
            "age": utilisateur["age"]
        }
    }