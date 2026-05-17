from datetime import datetime, timedelta
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel

from services.service_base_donnees import get_connexion

router = APIRouter()


class MedicamentSchema(BaseModel):
    utilisateur_id: int
    nom: str
    dosage: str | None = None
    forme: str | None = None
    frequence: str | None = None
    heures: str | None = None
    date_debut: str | None = None
    date_fin: str | None = None
    notes: str | None = None


def creer_rappels_pour_medicament(
    utilisateur_id: int,
    medicament_id: int,
    nom_medicament: str,
    dosage: str | None,
    heures: str | None,
    date_debut: str | None,
    date_fin: str | None
):
    if not heures or not date_debut or not date_fin:
        return

    try:
        debut = datetime.strptime(date_debut, "%Y-%m-%d").date()
        fin = datetime.strptime(date_fin, "%Y-%m-%d").date()
    except ValueError:
        return

    liste_heures = [h.strip() for h in heures.split(",") if h.strip()]

    connexion = get_connexion()
    curseur = connexion.cursor()

    date_courante = debut

    while date_courante <= fin:
        for heure in liste_heures:
            curseur.execute("""
                INSERT INTO rappels (
                    utilisateur_id, medicament_id, nom_medicament,
                    dosage, date_prevue, heure_prevue, statut
                )
                VALUES (?, ?, ?, ?, ?, ?, ?)
            """, (
                utilisateur_id,
                medicament_id,
                nom_medicament,
                dosage,
                str(date_courante),
                heure,
                "en_attente"
            ))

        date_courante += timedelta(days=1)

    connexion.commit()
    connexion.close()


@router.get("/medicaments/{utilisateur_id}")
def liste_medicaments(utilisateur_id: int):
    connexion = get_connexion()
    curseur = connexion.cursor()

    curseur.execute(
        "SELECT * FROM medicaments WHERE utilisateur_id = ? ORDER BY id DESC",
        (utilisateur_id,)
    )

    medicaments = [dict(row) for row in curseur.fetchall()]
    connexion.close()

    return {
        "message": "Liste des médicaments",
        "medicaments": medicaments
    }


@router.post("/medicaments")
def ajouter_medicament(data: MedicamentSchema):
    connexion = get_connexion()
    curseur = connexion.cursor()

    curseur.execute("""
        INSERT INTO medicaments (
            utilisateur_id, nom, dosage, forme, frequence,
            heures, date_debut, date_fin, notes
        )
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    """, (
        data.utilisateur_id,
        data.nom,
        data.dosage,
        data.forme,
        data.frequence,
        data.heures,
        data.date_debut,
        data.date_fin,
        data.notes
    ))

    connexion.commit()
    medicament_id = curseur.lastrowid
    connexion.close()

    creer_rappels_pour_medicament(
        utilisateur_id=data.utilisateur_id,
        medicament_id=medicament_id,
        nom_medicament=data.nom,
        dosage=data.dosage,
        heures=data.heures,
        date_debut=data.date_debut,
        date_fin=data.date_fin
    )

    return {
        "message": "Médicament ajouté avec succès",
        "medicament_id": medicament_id
    }


@router.put("/medicaments/{medicament_id}")
def modifier_medicament(medicament_id: int, data: MedicamentSchema):
    connexion = get_connexion()
    curseur = connexion.cursor()

    curseur.execute(
        "SELECT id FROM medicaments WHERE id = ?",
        (medicament_id,)
    )

    medicament = curseur.fetchone()

    if medicament is None:
        connexion.close()
        raise HTTPException(status_code=404, detail="Médicament introuvable")

    curseur.execute("""
        UPDATE medicaments
        SET nom = ?, dosage = ?, forme = ?, frequence = ?,
            heures = ?, date_debut = ?, date_fin = ?, notes = ?
        WHERE id = ?
    """, (
        data.nom,
        data.dosage,
        data.forme,
        data.frequence,
        data.heures,
        data.date_debut,
        data.date_fin,
        data.notes,
        medicament_id
    ))

    curseur.execute("""
        DELETE FROM rappels
        WHERE medicament_id = ? AND statut = 'en_attente'
    """, (medicament_id,))

    connexion.commit()
    connexion.close()

    creer_rappels_pour_medicament(
        utilisateur_id=data.utilisateur_id,
        medicament_id=medicament_id,
        nom_medicament=data.nom,
        dosage=data.dosage,
        heures=data.heures,
        date_debut=data.date_debut,
        date_fin=data.date_fin
    )

    return {
        "message": "Médicament modifié avec succès"
    }


@router.delete("/medicaments/{medicament_id}")
def supprimer_medicament(medicament_id: int):
    connexion = get_connexion()
    curseur = connexion.cursor()

    curseur.execute(
        "DELETE FROM rappels WHERE medicament_id = ?",
        (medicament_id,)
    )

    curseur.execute(
        "DELETE FROM medicaments WHERE id = ?",
        (medicament_id,)
    )

    connexion.commit()
    connexion.close()

    return {
        "message": "Médicament supprimé avec succès"
    }