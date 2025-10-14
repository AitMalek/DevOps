import json
import os
from datetime import datetime
from pydevops.core.logger import get_logger

logger = get_logger(__name__)

class AlertManager:
    """
    Gère l’enregistrement et la récupération des alertes système.
    """

    def __init__(self, alert_file="alerts.json"):
        self.alert_file = alert_file
        if not os.path.exists(self.alert_file):
            with open(self.alert_file, "w") as f:
                json.dump([], f)

    def save_alert(self, message):
        """Sauvegarde une alerte dans un fichier JSON"""
        alert = {
            "timestamp": datetime.now().isoformat(),
            "message": message
        }
        try:
            with open(self.alert_file, "r+") as f:
                data = json.load(f)
                data.append(alert)
                f.seek(0)
                json.dump(data, f, indent=2)
            logger.info(f"Alerte enregistrée : {message}")
        except Exception as e:
            logger.error(f"Erreur lors de l’enregistrement de l’alerte : {e}")

    def get_alerts(self):
        """Retourne toutes les alertes enregistrées"""
        try:
            with open(self.alert_file, "r") as f:
                return json.load(f)
        except Exception as e:
            logger.error(f"Erreur de lecture du fichier d’alertes : {e}")
            return []

    def clear_alerts(self):
        """Efface toutes les alertes"""
        with open(self.alert_file, "w") as f:
            json.dump([], f)
        logger.info("🧹 Toutes les alertes ont été effacées.")
