import sqlite3
from pathlib import Path

CHEMIN_BASE = Path(__file__).resolve().parent.parent / "base_donnees.db"


def get_connexion():
    connexion = sqlite3.connect(CHEMIN_BASE)
    connexion.row_factory = sqlite3.Row
    return connexion


def creer_tables():
    connexion = get_connexion()
    curseur = connexion.cursor()

    curseur.execute("""
    CREATE TABLE IF NOT EXISTS utilisateurs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        mot_de_passe TEXT NOT NULL,
        age INTEGER,
        date_creation TEXT DEFAULT CURRENT_TIMESTAMP
    )
    """)

    curseur.execute("""
    CREATE TABLE IF NOT EXISTS medicaments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        utilisateur_id INTEGER NOT NULL,
        nom TEXT NOT NULL,
        dosage TEXT,
        forme TEXT,
        frequence TEXT,
        heures TEXT,
        date_debut TEXT,
        date_fin TEXT,
        notes TEXT,
        date_creation TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY(utilisateur_id) REFERENCES utilisateurs(id)
    )
    """)

    curseur.execute("""
    CREATE TABLE IF NOT EXISTS rappels (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        utilisateur_id INTEGER NOT NULL,
        medicament_id INTEGER NOT NULL,
        nom_medicament TEXT,
        dosage TEXT,
        date_prevue TEXT,
        heure_prevue TEXT,
        heure_reelle TEXT,
        statut TEXT DEFAULT 'en_attente',
        minutes_report INTEGER DEFAULT 0,
        notification_id INTEGER,
        date_creation TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY(utilisateur_id) REFERENCES utilisateurs(id),
        FOREIGN KEY(medicament_id) REFERENCES medicaments(id)
    )
    """)

    curseur.execute("""
    CREATE TABLE IF NOT EXISTS verifications_interactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        utilisateur_id INTEGER NOT NULL,
        medicament_1 TEXT,
        medicament_2 TEXT,
        resultat TEXT,
        confiance REAL,
        modele TEXT,
        date_verification TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY(utilisateur_id) REFERENCES utilisateurs(id)
    )
    """)

    curseur.execute("""
    CREATE TABLE IF NOT EXISTS conseils_ia (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        utilisateur_id INTEGER NOT NULL,
        type_conseil TEXT,
        contenu TEXT,
        contexte TEXT,
        date_creation TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY(utilisateur_id) REFERENCES utilisateurs(id)
    )
    """)

    connexion.commit()
    connexion.close()