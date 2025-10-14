from fastapi import FastAPI
from fastapi.responses import JSONResponse
from pydevops.api.routes.monitoring_routes import router as monitoring_router
from pydevops.api.routes.server_routes import router as server_router
from pydevops.core.logger import get_logger

logger = get_logger(__name__)

# Création de l'application FastAPI
app = FastAPI(
    title="PyDevOps API",
    description="API REST pour la surveillance et la gestion des serveurs",
    version="1.0.0",
)

# Inclusion des routes
app.include_router(monitoring_router, prefix="/monitoring", tags=["Monitoring"])
app.include_router(server_router, prefix="/servers", tags=["Servers"])

@app.get("/")
def root():
    """Endpoint racine"""
    logger.info("Accès à la racine de l’API")
    return JSONResponse(content={"message": "Bienvenue sur PyDevOps API "})
