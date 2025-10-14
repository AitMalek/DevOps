import os
import subprocess
import venv
from pydevops.core.logger import get_logger

logger = get_logger(__name__)

class EnvironmentManager:
    """
    Gère la création et la configuration des environnements virtuels
    pour différents contextes (dev, staging, prod)
    """

    def __init__(self, env_name="development", base_dir="venv"):
        self.env_name = env_name
        self.env_dir = os.path.join(base_dir, env_name)
        self.requirements_file = "requirements.txt"

    def create_env(self):
        """Crée un environnement virtuel s’il n’existe pas déjà"""
        if not os.path.exists(self.env_dir):
            logger.info(f"Création de l'environnement virtuel : {self.env_dir}")
            venv.create(self.env_dir, with_pip=True)
        else:
            logger.info(f"L'environnement {self.env_name} existe déjà.")

    def install_dependencies(self):
        """Installe les dépendances depuis requirements.txt"""
        pip_path = os.path.join(self.env_dir, "bin", "pip") if os.name != "nt" else os.path.join(self.env_dir, "Scripts", "pip.exe")
        if not os.path.exists(self.requirements_file):
            logger.warning("Aucun fichier requirements.txt trouvé.")
            return

        logger.info(f"Installation des dépendances pour {self.env_name}...")
        subprocess.run([pip_path, "install", "-r", self.requirements_file], check=True)
        logger.info("✅ Installation terminée avec succès.")

    def setup_environment(self):
        """Crée l’environnement et installe les dépendances"""
        self.create_env()
        self.install_dependencies()

    def validate_requirements(self):
        """Vérifie si toutes les dépendances sont installées"""
        pip_path = os.path.join(self.env_dir, "bin", "pip") if os.name != "nt" else os.path.join(self.env_dir, "Scripts", "pip.exe")
        result = subprocess.run([pip_path, "check"], capture_output=True, text=True)
        if result.returncode == 0:
            logger.info("✅ Toutes les dépendances sont valides.")
        else:
            logger.warning(f"⚠️ Problèmes détectés : {result.stdout}")
