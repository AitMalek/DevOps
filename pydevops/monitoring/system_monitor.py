import psutil
import time
import json
from pydevops.core.logger import get_logger
from pydevops.monitoring.alerts import AlertManager

logger = get_logger(__name__)

class SystemMonitor:
    """
    Collecte les métriques CPU, mémoire, disque et surveille les seuils.
    """

    def __init__(self, interval=5, thresholds=None):
        self.interval = interval
        self.thresholds = thresholds or {
            "cpu": 85,
            "memory": 80,
            "disk": 90
        }
        self.alert_manager = AlertManager()

    def collect_metrics(self):
        """Collecte les métriques système"""
        metrics = {
            "cpu_percent": psutil.cpu_percent(interval=1),
            "memory_percent": psutil.virtual_memory().percent,
            "disk_percent": psutil.disk_usage("/").percent,
        }
        logger.debug(f"Métriques collectées : {metrics}")
        return metrics

    def check_thresholds(self, metrics):
        """Vérifie si des seuils sont dépassés et déclenche des alertes"""
        alerts = []
        for key, value in metrics.items():
            if value > self.thresholds.get(key, 100):
                msg = f"Seuil {key.upper()} dépassé : {value}% (limite : {self.thresholds[key]}%)"
                logger.warning(msg)
                alerts.append({"type": key, "message": msg})
                self.alert_manager.save_alert(msg)
        return alerts

    def run_monitoring(self, duration=30):
        """Lance le monitoring continu pendant une durée donnée"""
        logger.info("🚀 Démarrage du monitoring système...")
        start_time = time.time()

        while time.time() - start_time < duration:
            metrics = self.collect_metrics()
            alerts = self.check_thresholds(metrics)

            if alerts:
                logger.info(f"⚠️ Alertes détectées : {alerts}")

            time.sleep(self.interval)

        logger.info("✅ Fin du monitoring système.")
