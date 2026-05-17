from functools import lru_cache
from pathlib import Path

import joblib
import pandas as pd


CHEMIN_MODELE = Path(__file__).resolve().parent.parent / "modeles_ia" / "modele_lightgbm.pkl"


@lru_cache(maxsize=1)
def charger_modele():
    if not CHEMIN_MODELE.exists():
        raise FileNotFoundError(f"Modèle introuvable : {CHEMIN_MODELE}")

    bundle = joblib.load(CHEMIN_MODELE)

    if not isinstance(bundle, dict):
        raise ValueError("Le fichier modele_lightgbm.pkl doit contenir un dictionnaire avec modele, drug_encoder, level_encoder")

    if "modele" not in bundle or "drug_encoder" not in bundle or "level_encoder" not in bundle:
        raise ValueError("Le modèle doit contenir : modele, drug_encoder, level_encoder")

    return bundle


def normaliser_medicaments(medicament_1: str, medicament_2: str):
    med1 = medicament_1.strip().lower()
    med2 = medicament_2.strip().lower()

    paire = sorted([med1, med2])

    return paire[0], paire[1]


def predire_interaction(medicament_1: str, medicament_2: str):
    bundle = charger_modele()

    modele = bundle["modele"]
    drug_encoder = bundle["drug_encoder"]
    level_encoder = bundle["level_encoder"]

    med1, med2 = normaliser_medicaments(medicament_1, medicament_2)

    classes_medicaments = set(drug_encoder.classes_)

    if med1 not in classes_medicaments:
        raise ValueError(f"Médicament inconnu dans la base : {med1}")

    if med2 not in classes_medicaments:
        raise ValueError(f"Médicament inconnu dans la base : {med2}")

    med1_encode = drug_encoder.transform([med1])[0]
    med2_encode = drug_encoder.transform([med2])[0]

    X = pd.DataFrame([{
        "Drug_A_encoded": med1_encode,
        "Drug_B_encoded": med2_encode
    }])

    prediction_encode = modele.predict(X)[0]
    resultat = level_encoder.inverse_transform([prediction_encode])[0]

    confiance = None

    if hasattr(modele, "predict_proba"):
        probabilites = modele.predict_proba(X)[0]
        confiance = float(max(probabilites))

    return {
        "medicament_1": med1,
        "medicament_2": med2,
        "resultat": resultat,
        "confiance": confiance,
        "modele": "LightGBM"
    }