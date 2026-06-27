from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from dao import ProyectoDAO

# Inicialización de la aplicación FastAPI
app = FastAPI(
    title="API Control de Proyectos Académicos",
    description="Backend para la gestión y trazabilidad de proyectos de grado.",
    version="1.0.0"
)

# Configuración de CORS para permitir la conexión desde nuestro futuro HTML
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Modelo de validación de datos (Capa de Seguridad Frontend)
class EvaluacionInput(BaseModel):
    id_proyecto: int
    tipo_evaluacion: str
    nota: float = Field(..., ge=0, le=100, description="La nota debe estar entre 0 y 100")
    observaciones: str

@app.get("/")
def home():
    return {"mensaje": "Servidor FastAPI Operativo. Dirígete a /docs para ver la interfaz gráfica."}

@app.get("/api/reporte-proyectos")
def obtener_reporte():
    reporte = ProyectoDAO.obtener_reporte_complejo()
    if isinstance(reporte, dict) and "error" in reporte:
        raise HTTPException(status_code=500, detail=reporte["error"])
    return {"data": reporte}

@app.post("/api/registrar-evaluacion")
def registrar_evaluacion(eval_data: EvaluacionInput):
    exito, mensaje = ProyectoDAO.registrar_evaluacion(
        eval_data.id_proyecto, 
        eval_data.tipo_evaluacion, 
        eval_data.nota, 
        eval_data.observaciones
    )
    
    if not exito:
        raise HTTPException(status_code=400, detail=mensaje)
        
    return {"status": "success", "mensaje": mensaje}