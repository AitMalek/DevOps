
import pytest
from pydevops.monitoring.server_manager import WebServer, DatabaseServer

@pytest.fixture
def web_server():
    s = WebServer(name="web-01", ip="10.0.0.1", environment="dev", http_port=8080)
    s.add_service("nginx")
    s.add_service("api")
    s.set_credentials(api_key="abcd1234", password="secretpw")
    return s

@pytest.fixture
def db_server():
    s = DatabaseServer(name="db-01", ip="10.0.0.2", environment="staging", engine="postgres")
    s.add_service("postgres")
    s.set_credentials(db_user="admin", db_pass="dbsecret")
    return s
