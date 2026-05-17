import requests


def generer_conseil_llm(
    nom_utilisateur: str,
    type_conseil: str,
    contexte: str
) -> str:
    prompt = f"""
Tu es un assistant de prévention médicale dans une application de rappel de médicaments.

Règles importantes :
- Ne donne pas de diagnostic.
- Ne dis jamais d'arrêter un médicament.
- Ne conseille jamais de doubler une dose.
- Donne un conseil court, clair et prudent.
- Termine toujours par conseiller de demander l'avis d'un médecin ou pharmacien.

Utilisateur : {nom_utilisateur}
Type de conseil : {type_conseil}
Contexte : {contexte}

Génère un conseil personnalisé en français, maximum 5 lignes.
"""

    try:
        response = requests.post(
            "http://localhost:11434/api/generate",
            json={
                "model": "llama3.2:1b",
                "prompt": prompt,
                "stream": False
            },
            timeout=60
        )

        if response.status_code == 200:
            data = response.json()
            return data.get("response", "").strip()

        return "Conseil indisponible pour le moment. Veuillez demander l'avis d'un médecin ou pharmacien."

    except Exception:
        return "Le service de conseil IA est temporairement indisponible. Ne modifiez pas votre traitement sans avis médical."