import hashlib


def crypter_mot_de_passe(mot_de_passe: str) -> str:
    return hashlib.sha256(mot_de_passe.encode("utf-8")).hexdigest()


def verifier_mot_de_passe(mot_de_passe: str, mot_de_passe_crypte: str) -> bool:
    return crypter_mot_de_passe(mot_de_passe) == mot_de_passe_crypte