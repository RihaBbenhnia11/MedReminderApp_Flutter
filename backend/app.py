from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from services.service_base_donnees import creer_tables

from routes.routes_authentification import router as router_authentification
from routes.routes_medicaments import router as router_medicaments
from routes.routes_rappels import router as router_rappels
from routes.routes_interactions import router as router_interactions
from routes.routes_conseils import router as router_conseils

app = FastAPI(
    title="MedReminder Intelligent API",
    description="Backend pour rappels de médicaments, LightGBM et conseils LLM",
    version="1.0.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.on_event("startup")
def demarrer_application():
    creer_tables()


@app.get("/")
def accueil():
    return {
        "message": "API MedReminder Intelligent fonctionne correctement"
    }


app.include_router(router_authentification)
app.include_router(router_medicaments)
app.include_router(router_rappels)
app.include_router(router_interactions)
app.include_router(router_conseils)