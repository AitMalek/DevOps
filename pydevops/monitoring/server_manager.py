
"""
Server management module for PyDevOps Suite.

Provides:
- Server base class (encapsulation, services lifecycle)
- Specialized servers: WebServer, DatabaseServer
- Polymorphic deploy() implementations
"""

from __future__ import annotations
from typing import Dict, List, Optional
from dataclasses import dataclass, field
import subprocess
import shlex
from pydevops.core.logger import DevOpsLogger
from pydevops.core.exceptions import DeploymentError, MonitoringError

logger = DevOpsLogger("ServerManager")


class InvalidServiceError(DeploymentError):
    """Raised when an operation references an unknown service."""


@dataclass
class Server:
    """
    Base Server class.

    Attributes:
        name: server friendly name
        ip: server IP address (string)
        environment: e.g. "dev", "staging", "prod"
        _services: internal map service_name -> state ("stopped"|"running")
        _credentials: sensitive data stored privately
    """
    name: str
    ip: str
    environment: str = "dev"
    _services: Dict[str, str] = field(default_factory=dict, repr=False)
    _credentials: Dict[str, str] = field(default_factory=dict, repr=False)

    def add_service(self, service_name: str):
        """Add a service in stopped state."""
        if service_name in self._services:
            logger.warning(f"Service '{service_name}' already exists on {self.name}")
            return
        self._services[service_name] = "stopped"
        logger.info(f"Service '{service_name}' added to {self.name}")

    def remove_service(self, service_name: str):
        """Remove a service (if exists)."""
        if service_name not in self._services:
            raise InvalidServiceError(f"Service '{service_name}' not found on {self.name}")
        del self._services[service_name]
        logger.info(f"Service '{service_name}' removed from {self.name}")

    def list_services(self) -> Dict[str, str]:
        """Return a copy of services and their states."""
        return dict(self._services)

    def start_service(self, service_name: str):
        """Start a service; change state to running."""
        if service_name not in self._services:
            raise InvalidServiceError(f"Service '{service_name}' not found on {self.name}")
        if self._services[service_name] == "running":
            logger.warning(f"Service '{service_name}' already running on {self.name}")
            return
        try:
            # simulate or run the actual start command via overridable method
            self._execute_command(self._start_command(service_name))
            self._services[service_name] = "running"
            logger.info(f"Service '{service_name}' started on {self.name}")
        except Exception as e:
            logger.error(f"Failed to start '{service_name}' on {self.name}: {e}")
            raise DeploymentError(f"Failed to start service '{service_name}': {e}")

    def stop_service(self, service_name: str):
        """Stop a service; change state to stopped."""
        if service_name not in self._services:
            raise InvalidServiceError(f"Service '{service_name}' not found on {self.name}")
        if self._services[service_name] == "stopped":
            logger.warning(f"Service '{service_name}' already stopped on {self.name}")
            return
        try:
            self._execute_command(self._stop_command(service_name))
            self._services[service_name] = "stopped"
            logger.info(f"Service '{service_name}' stopped on {self.name}")
        except Exception as e:
            logger.error(f"Failed to stop '{service_name}' on {self.name}: {e}")
            raise DeploymentError(f"Failed to stop service '{service_name}': {e}")

    def restart_service(self, service_name: str):
        """Restart a service (stop then start)."""
        logger.info(f"Restarting service '{service_name}' on {self.name}")
        self.stop_service(service_name)
        self.start_service(service_name)

    # Methods to provide commands - simple implementations, can be overridden
    def _start_command(self, service_name: str) -> str:
        # default: use systemctl start <service> (but left generic)
        return f"echo start {shlex.quote(service_name)}"

    def _stop_command(self, service_name: str) -> str:
        return f"echo stop {shlex.quote(service_name)}"

    def _execute_command(self, command: str):
        """
        Execute a shell command. This method is intentionally small and overridable
        to make testing/mocking easy.
        """
        logger.info(f"Executing command on {self.name}: {command}")
        # using shell=False with shlex.split for safety
        result = subprocess.run(shlex.split(command), capture_output=True, text=True)
        if result.returncode != 0:
            raise DeploymentError(f"Command failed: {result.stderr.strip()}")
        return result.stdout.strip()

    # Credentials handling: encapsulation + safe accessor
    def set_credentials(self, **credentials: str):
        """Store credentials securely in-memory (not persisted)."""
        self._credentials.update(credentials)
        logger.info(f"Credentials updated for {self.name}")

    def get_credential(self, key: str) -> Optional[str]:
        """Access a credential value (internal use)."""
        return self._credentials.get(key)

    def masked_credentials(self) -> Dict[str, str]:
        """Return masked representation of credentials for logging/UI."""
        masked = {}
        for k, v in self._credentials.items():
            if v is None:
                masked[k] = None
            elif len(v) <= 4:
                masked[k] = "*" * len(v)
            else:
                masked[k] = v[0:2] + "*" * (len(v) - 4) + v[-2:]
        return masked

    # Polymorphic deploy method - to be implemented by subclasses
    def deploy(self) -> Dict[str, str]:
        """Deploy services on this server. Should be overridden."""
        raise NotImplementedError("Subclasses must implement deploy()")


class WebServer(Server):
    """Web server specialized behaviors."""

    def __init__(self, *args, http_port: int = 80, **kwargs):
        super().__init__(*args, **kwargs)
        self.http_port = http_port

    def _start_command(self, service_name: str) -> str:
        # example: start via systemctl or docker compose
        return f"echo 'starting web service {shlex.quote(service_name)} on port {self.http_port}'"

    def deploy(self) -> Dict[str, str]:
        """
        Deploy web services: iterate services and 'start' them.
        Returns a dict mapping service -> status.
        """
        results = {}
        for svc in list(self._services.keys()):
            try:
                if self._services[svc] != "running":
                    self.start_service(svc)
                results[svc] = "deployed"
            except Exception as e:
                results[svc] = f"failed: {e}"
                logger.error(f"Deploy error on {self.name} for {svc}: {e}")
        return results


class DatabaseServer(Server):
    """Database server specialized behaviors."""

    def __init__(self, *args, engine: str = "postgres", **kwargs):
        super().__init__(*args, **kwargs)
        self.engine = engine

    def _start_command(self, service_name: str) -> str:
        return f"echo 'starting db service {shlex.quote(service_name)} using {self.engine}'"

    def deploy(self) -> Dict[str, str]:
        """
        Deploy db services: ensure order or pre-checks can be added.
        Returns a dict mapping service -> status.
        """
        results = {}
        for svc in list(self._services.keys()):
            try:
                # Example pre-check: ensure engine is supported
                if self.engine not in ("postgres", "mysql", "mongodb"):
                    raise DeploymentError(f"Unsupported engine: {self.engine}")
                if self._services[svc] != "running":
                    self.start_service(svc)
                results[svc] = "deployed"
            except Exception as e:
                results[svc] = f"failed: {e}"
                logger.error(f"Deploy error on {self.name} for {svc}: {e}")
        return results
