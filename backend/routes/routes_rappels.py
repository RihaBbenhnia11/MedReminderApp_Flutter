from datetime import datetime, timedelta
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel

from services.service_base_donnees import get_connexion

router = APIRouter()


class ReporterRappelSchema(BaseModel):
    minutes_report: int


def mettre_a_jour_oublis(utilisateur_id: int):
    maintenant = datetime.now()
    limite = maintenant - timedelta(minutes=30)

    connexion = get_connexion()
    curseur = connexion.cursor()

    curseur.execute("""
        SELECT * FROM rappels
        WHERE utilisateur_id = ? AND statut IN ('en_attente', 'reporte')
    """, (utilisateur_id,))

    rappels = curseur.fetchall()

    for rappel in rappels:
        try:
            date_heure = datetime.strptime(
                f"{rappel['date_prevue']} {rappel['heure_prevue']}",
                "%Y-%m-%d %H:%M"
            )

            if date_heure < limite:
                curseur.execute("""
                    UPDATE rappels
                    SET statut = 'oublie'
                    WHERE id = ?
                """, (rappel["id"],))

        except ValueError:
            continue

    connexion.commit()
    connexion.close()


@router.get("/rappels/aujourdhui/{utilisateur_id}")
def rappels_aujourdhui(utilisateur_id: int):
    mettre_a_jour_oublis(utilisateur_id)

    aujourd_hui = datetime.now().date().isoformat()

    connexion = get_connexion()
    curseur = connexion.cursor()

    curseur.execute("""
        SELECT * FROM rappels
        WHERE utilisateur_id = ? AND date_prevue = ?
        ORDER BY heure_prevue ASC
    """, (utilisateur_id, aujourd_hui))

    rappels = [dict(row) for row in curseur.fetchall()]
    connexion.close()

    return {
        "message": "Rappels du jour",
        "rappels": rappels
    }


@router.put("/rappels/{rappel_id}/pris")
def marquer_rappel_pris(rappel_id: int):
    heure_reelle = datetime.now().strftime("%H:%M")

    connexion = get_connexion()
    curseur = connexion.cursor()

    curseur.execute(
        "SELECT id FROM rappels WHERE id = ?",
        (rappel_id,)
    )

    rappel = curseur.fetchone()

    if rappel is None:
        connexion.close()
        raise HTTPException(status_code=404, detail="Rappel introuvable")

    curseur.execute("""
        UPDATE rappels
        SET statut = 'pris', heure_reelle = ?
        WHERE id = ?
    """, (heure_reelle, rappel_id))

    connexion.commit()
    connexion.close()

    return {
        "message": "Médicament marqué comme pris"
    }


@router.put("/rappels/{rappel_id}/oublie")
def marquer_rappel_oublie(rappel_id: int):
    connexion = get_connexion()
    curseur = connexion.cursor()

    curseur.execute("""
        UPDATE rappels
        SET statut = 'oublie'
        WHERE id = ?
    """, (rappel_id,))

    connexion.commit()
    connexion.close()

    return {
        "message": "Rappel marqué comme oublié"
    }


@router.put("/rappels/{rappel_id}/reporter")
def reporter_rappel(rappel_id: int, data: ReporterRappelSchema):
    connexion = get_connexion()
    curseur = connexion.cursor()

    curseur.execute(
        "SELECT * FROM rappels WHERE id = ?",
        (rappel_id,)
    )

    rappel = curseur.fetchone()

    if rappel is None:
        connexion.close()
        raise HTTPException(status_code=404, detail="Rappel introuvable")

    date_heure = datetime.strptime(
        f"{rappel['date_prevue']} {rappel['heure_prevue']}",
        "%Y-%m-%d %H:%M"
    )

    nouvelle_date_heure = date_heure + timedelta(minutes=data.minutes_report)

    curseur.execute("""
        UPDATE rappels
        SET statut = 'reporte',
            date_prevue = ?,
            heure_prevue = ?,
            minutes_report = ?
        WHERE id = ?
    """, (
        nouvelle_date_heure.date().isoformat(),
        nouvelle_date_heure.strftime("%H:%M"),
        data.minutes_report,
        rappel_id
    ))

    connexion.commit()
    connexion.close()

    return {
        "message": "Rappel reporté avec succès",
        "nouvelle_heure": nouvelle_date_heure.strftime("%H:%M")
    }


@router.get("/rappels/statistiques/{utilisateur_id}")
def statistiques_rappels(utilisateur_id: int):
    connexion = get_connexion()
    curseur = connexion.cursor()

    curseur.execute("""
        SELECT statut, COUNT(*) as total
        FROM rappels
        WHERE utilisateur_id = ?
        GROUP BY statut
    """, (utilisateur_id,))
    stats_rappels = {row["statut"]: row["total"] for row in curseur.fetchall()}

    curseur.execute("""
        SELECT COUNT(*) as total FROM medicaments
        WHERE utilisateur_id = ?
    """, (utilisateur_id,))
    total_medicaments = curseur.fetchone()["total"]

    curseur.execute("""
        SELECT COUNT(*) as total FROM verifications_interactions
        WHERE utilisateur_id = ?
    """, (utilisateur_id,))
    total_interactions = curseur.fetchone()["total"]

    connexion.close()

    return {
        "total_medicaments": total_medicaments,
        "total_interactions": total_interactions,
        "pris": stats_rappels.get("pris", 0),
        "oublie": stats_rappels.get("oublie", 0),
        "reporte": stats_rappels.get("reporte", 0),
        "en_attente": stats_rappels.get("en_attente", 0)
    }