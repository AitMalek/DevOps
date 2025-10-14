"""
logger.py - Système de journalisation pour PyDevOps Suite
"""

import logging
import json
from logging.handlers import RotatingFileHandler
from datetime import datetime
from pathlib import Path


class DevOpsLogger:
    """Logger DevOps avec rotation et format JSON."""

    def __init__(self, name: str = "PyDevOps", log_dir: str = "logs", max_size: int = 5_000_000, backup_count: int = 3):
        """
        Initialise le logger.
        :param name: Nom du logger
        :param log_dir: Dossier où les logs seront enregistrés
        :param max_size: Taille max d’un fichier log avant rotation
        :param backup_count: Nombre max de fichiers de sauvegarde
        """
        self.name = name
        self.log_dir = Path(log_dir)
        self.log_dir.mkdir(exist_ok=True)

        log_file = self.log_dir / f"{self.name.lower()}.log"

        handler = RotatingFileHandler(log_file, maxBytes=max_size, backupCount=backup_count)
        handler.setFormatter(logging.Formatter('%(message)s'))

        self.logger = logging.getLogger(self.name)
        self.logger.setLevel(logging.INFO)
        self.logger.addHandler(handler)

    def _format_log(self, level: str, message: str):
        """Retourne un log formaté en JSON."""
        return json.dumps({
            "timestamp": datetime.now().isoformat(),
            "level": level,
            "logger": self.name,
            "message": message
        }, ensure_ascii=False)

    def info(self, message: str):
        self.logger.info(self._format_log("INFO", message))

    def warning(self, message: str):
        self.logger.warning(self._format_log("WARNING", message))

    def error(self, message: str):
        self.logger.error(self._format_log("ERROR", message))
