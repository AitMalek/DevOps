
import pytest
from pydevops.monitoring.server_manager import Server, WebServer, DatabaseServer, InvalidServiceError, DeploymentError

def test_add_and_list_services(web_server):
    services = web_server.list_services()
    assert "nginx" in services and "api" in services
    assert services["nginx"] == "stopped"

def test_start_stop_service_monkeypatch(web_server, monkeypatch):
    # monkeypatch the _execute_command to avoid real subprocess calls
    def fake_exec(cmd):
        return "ok"
    monkeypatch.setattr(web_server, "_execute_command", fake_exec)
    web_server.start_service("nginx")
    assert web_server.list_services()["nginx"] == "running"
    web_server.stop_service("nginx")
    assert web_server.list_services()["nginx"] == "stopped"

def test_start_nonexistent_service_raises(web_server):
    with pytest.raises(InvalidServiceError):
        web_server.start_service("does-not-exist")

def test_restart_service_calls_stop_and_start(web_server, monkeypatch):
    calls = []
    def fake_exec(cmd):
        calls.append(cmd)
        return "ok"
    monkeypatch.setattr(web_server, "_execute_command", fake_exec)
    # ensure service present
    web_server.start_service("api")
    assert web_server.list_services()["api"] == "running"
    web_server.restart_service("api")
    # restart should have produced stop then start commands (two calls)
    assert len(calls) >= 2
    assert web_server.list_services()["api"] == "running"

@pytest.mark.parametrize("engine,expect_fail", [
    ("postgres", False),
    ("mysql", False),
    ("unsupported-engine", True),
])
def test_database_deploy_engine_validation(engine, monkeypatch):
    db = DatabaseServer(name="db-test", ip="127.0.0.1", engine=engine)
    db.add_service("postgres")
    # patch execute to avoid calling shell
    monkeypatch.setattr(db, "_execute_command", lambda cmd: "ok")
    if expect_fail:
        # deployment should mark service as failed due to engine
        res = db.deploy()
        assert "failed" in next(iter(res.values()))
    else:
        res = db.deploy()
        assert next(iter(res.values())) == "deployed"

def test_credentials_masking(web_server):
    masked = web_server.masked_credentials()
    assert "api_key" in masked
    # masked value should hide part of secret
    assert masked["api_key"] != web_server.get_credential("api_key")
    # password shorter case still masked
    assert masked["password"] != web_server.get_credential("password")

def test_deploy_with_failure(monkeypatch):
    w = WebServer(name="w", ip="1.1.1.1")
    w.add_service("svc1")
    # simulate failure when executing command
    def fail_exec(cmd):
        raise DeploymentError("boom")
    monkeypatch.setattr(w, "_execute_command", fail_exec)
    res = w.deploy()
    assert "svc1" in res
    assert res["svc1"].startswith("failed")
