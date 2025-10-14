"""
config.py - Gestionnaire de configuration PyDevOps Suite
"""

import json
import os
from pathlib import Path
from pydevops.core.exceptions import ConfigurationError


def load_config(environment: str = "development"):
    """
    Charge le fichier de configuration correspondant à l'environnement.
    :param environment: dev, staging ou production
    :return: dictionnaire de configuration
    """
    config_dir = Path(__file__).resolve().parents[2] / "config"
    config_file = config_dir / f"{environment}.json"

    if not config_file.exists():
        raise ConfigurationError(f"Le fichier de configuration '{config_file}' est introuvable.")

    try:
        with open(config_file, "r", encoding="utf-8") as f:
            config = json.load(f)
    except json.JSONDecodeError as e:
        raise ConfigurationError(f"Erreur JSON dans le fichier {config_file}: {e}")

    # Support des variables d'environnement
    for key, value in config.items():
        config[key] = os.getenv(key.upper(), value)

    return config
