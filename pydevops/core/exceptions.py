"""
exceptions.py - Gestion centralisée des erreurs PyDevOps Suite
"""

class PyDevOpsError(Exception):
    """Exception de base pour toutes les erreurs du projet PyDevOps."""
    pass


class ConfigurationError(PyDevOpsError):
    """Erreur liée à la configuration du système."""
    def __init__(self, message="Erreur dans la configuration"):
        super().__init__(message)


class MonitoringError(PyDevOpsError):
    """Erreur liée au module de monitoring."""
    def __init__(self, message="Erreur de monitoring détectée"):
        super().__init__(message)


class DeploymentError(PyDevOpsError):
    """Erreur liée au module de déploiement."""
    def __init__(self, message="Erreur pendant le déploiement"):
        super().__init__(message)
