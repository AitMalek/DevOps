import subprocess
from datetime import datetime
from pydevops.core.logger import get_logger
from pydevops.deployment.environments import EnvironmentManager

logger = get_logger(__name__)

class DeploymentPipeline:
    """
    Classe principale pour automatiser le déploiement :
    - Build
    - Tests
    - Déploiement
    - Rollback en cas d’échec
    """

    def __init__(self):
        self.steps = ["setup_environment", "run_tests", "deploy"]
        self.failed_step = None
        self.env_manager = EnvironmentManager()

    def run(self):
        """Exécute les étapes du pipeline dans l’ordre"""
        logger.info("🚀 Lancement du pipeline de déploiement...")
        results = {}

        for step in self.steps:
            try:
                method = getattr(self, step)
                logger.info(f"🔹 Exécution : {step}")
                result = method()
                results[step] = {"status": "success", "timestamp": datetime.now().isoformat()}
            except Exception as e:
                logger.error(f"❌ Échec à l’étape {step}: {e}")
                results[step] = {"status": "failed", "error": str(e)}
                self.failed_step = step
                self.rollback()
                break

        logger.info("✅ Pipeline terminé.")
        return results

    def setup_environment(self):
        """Création et validation de l’environnement virtuel"""
        self.env_manager.setup_environment()
        self.env_manager.validate_requirements()

    def run_tests(self):
        """Exécute la suite de tests unitaires"""
        logger.info("🧪 Lancement des tests unitaires...")
        subprocess.run(["pytest", "-v", "--disable-warnings"], check=True)
        logger.info("✅ Tests réussis.")

    def deploy(self):
        """Déploie l’application"""
        logger.info("📦 Déploiement de l’application...")
        # Exemple : exécution d’une commande de déploiement simulée
        result = subprocess.run(["echo", "Application déployée avec succès"], capture_output=True, text=True)
        logger.info(result.stdout.strip())

    def rollback(self):
        """Rollback automatique en cas d’échec"""
        logger.warning(f"⏪ Rollback déclenché suite à l’échec de l’étape : {self.failed_step}")
        # Exemple : rollback symbolique (à adapter à ton cas)
        result = subprocess.run(["echo", "Rollback effectué avec succès"], capture_output=True, text=True)
        logger.info(result.stdout.strip())
