from pydevops.core.config import load_config
from pydevops.core.logger import DevOpsLogger
from pydevops.core.exceptions import ConfigurationError

try:
    config = load_config("development")
    print("Configuration chargée :", config)

    log = DevOpsLogger()
    log.info("Test du logger réussi")
    print("Log créé avec succès ")

except ConfigurationError as e:

    print("Erreur de configuration :", e)
