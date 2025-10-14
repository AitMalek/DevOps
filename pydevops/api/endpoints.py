from fastapi import APIRouter, HTTPException
from pydevops.monitoring.system_monitor import get_system_metrics
from pydevops.monitoring.alerts import AlertManager
from pydevops.deployment.pipeline import DeploymentPipeline

router = APIRouter()

# ---------------- SYSTEM MONITORING ENDPOINTS ---------------- #

@router.get("/monitoring/metrics", tags=["Monitoring"])
def metrics():
    """
    Retourne les métriques système (CPU, mémoire, disque)
    """
    try:
        data = get_system_metrics()
        return {"status": "success", "data": data}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/monitoring/alerts", tags=["Monitoring"])
def alerts():
    """
    Liste des alertes actives
    """
    return {"alerts": AlertManager().get_active_alerts()}


# ---------------- DEPLOYMENT ENDPOINTS ---------------- #

@router.post("/deployment/run", tags=["Deployment"])
def deploy_pipeline():
    """
    Lance le pipeline de déploiement
    """
    try:
        pipeline = DeploymentPipeline()
        result = pipeline.run()
        return {"status": "success", "result": result}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/deployment/rollback", tags=["Deployment"])
def rollback():
    """
    Effectue un rollback du déploiement en cas d’échec
    """
    try:
        pipeline = DeploymentPipeline()
        pipeline.rollback()
        return {"status": "success", "message": "Rollback effectué avec succès"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
