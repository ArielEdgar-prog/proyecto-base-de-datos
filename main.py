from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse
from pydantic import BaseModel, Field
from typing import Dict
from dao import ProyectoDAO
import os

app = FastAPI(
    title="API Control de Proyectos Academicos",
    description="Backend para la gestion y trazabilidad de proyectos de grado.",
    version="1.0.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

class EvaluacionInput(BaseModel):
    id_proyecto: int
    tipo_evaluacion: str
    nota: float = Field(..., ge=0, le=100)
    observaciones: str

class JuradoInput(BaseModel):
    id_proyecto: int
    id_docente: int

class BusquedaInput(BaseModel):
    filtros: Dict[str, str] = {}

TABLAS_VISIBLES = ["personas","facultades","carreras","materias","gestiones","clasificaciones","docentes","proyectos","estudiantes","evaluaciones","jurados","defensas","equipos"]

@app.get("/")
def home():
    return FileResponse("frontend_proyectos/index.html")

@app.get("/api/tablas")
def listar_tablas():
    return {"tablas": TABLAS_VISIBLES}

@app.get("/api/datos/{tabla}")
def obtener_datos_tabla(tabla: str):
    if tabla not in TABLAS_VISIBLES:
        raise HTTPException(status_code=404, detail="Tabla no encontrada")
    datos = ProyectoDAO.obtener_datos(tabla)
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=500, detail=datos["error"])
    return {"tabla": tabla, "data": datos}

@app.get("/api/datos/{tabla}/{id_valor}")
def obtener_por_id(tabla: str, id_valor: int):
    if tabla not in TABLAS_VISIBLES:
        raise HTTPException(status_code=404, detail="Tabla no encontrada")
    datos = ProyectoDAO.obtener_por_id(tabla, id_valor)
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=404, detail=datos["error"])
    return {"data": datos}

@app.post("/api/buscar/{tabla}")
def buscar_con_filtros(tabla: str, body: BusquedaInput):
    if tabla not in TABLAS_VISIBLES:
        raise HTTPException(status_code=404, detail="Tabla no encontrada")
    datos = ProyectoDAO.buscar_con_filtros(tabla, body.filtros)
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=500, detail=datos["error"])
    return {"tabla": tabla, "data": datos}

@app.get("/api/datos/{tabla}/activos")
def obtener_activos(tabla: str):
    if tabla not in TABLAS_VISIBLES:
        raise HTTPException(status_code=404, detail="Tabla no encontrada")
    datos = ProyectoDAO.obtener_activos(tabla)
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=500, detail=datos["error"])
    return {"tabla": tabla, "data": datos}

@app.get("/api/datos/{tabla}/inactivos")
def obtener_inactivos(tabla: str):
    if tabla not in TABLAS_VISIBLES:
        raise HTTPException(status_code=404, detail="Tabla no encontrada")
    datos = ProyectoDAO.obtener_inactivos(tabla)
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=500, detail=datos["error"])
    return {"tabla": tabla, "data": datos}

@app.get("/api/reporte-proyectos")
def obtener_reporte():
    reporte = ProyectoDAO.obtener_reporte_complejo()
    if isinstance(reporte, dict) and "error" in reporte:
        raise HTTPException(status_code=500, detail=reporte["error"])
    return {"data": reporte}

@app.get("/api/reporte-general")
def reporte_general():
    datos = ProyectoDAO.obtener_reporte_general()
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=500, detail=datos["error"])
    return {"data": datos}

@app.get("/api/reporte-por-fechas")
def reporte_por_fechas(inicio: str, fin: str):
    datos = ProyectoDAO.obtener_reporte_por_fechas(inicio, fin)
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=500, detail=datos["error"])
    return {"data": datos}

@app.get("/api/reporte-agrupado")
def reporte_agrupado():
    datos = ProyectoDAO.obtener_reporte_agrupado()
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=500, detail=datos["error"])
    return {"data": datos}

@app.get("/api/reporte-detallado/{id_proyecto}")
def reporte_detallado(id_proyecto: int):
    datos = ProyectoDAO.obtener_reporte_detallado(id_proyecto)
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=404, detail=datos["error"])
    return {"data": datos}

@app.get("/api/historial")
def historial():
    datos = ProyectoDAO.obtener_historial()
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=500, detail=datos["error"])
    return {"data": datos}

@app.get("/api/top10")
def top10():
    datos = ProyectoDAO.obtener_top10()
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=500, detail=datos["error"])
    return {"data": datos}

@app.get("/api/alertas")
def alertas():
    datos = ProyectoDAO.obtener_alertas()
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=500, detail=datos["error"])
    return {"data": datos}

@app.get("/api/estadisticas")
def estadisticas():
    datos = ProyectoDAO.obtener_estadisticas()
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=500, detail=datos["error"])
    return datos

@app.get("/api/consultas-sql")
def obtener_consultas_sql():
    ruta = os.path.join(os.path.dirname(__file__), "Procedimientos, vistas y datos de ejemplo.sql")
    if not os.path.exists(ruta):
        raise HTTPException(status_code=404, detail="Archivo SQL no encontrado")
    with open(ruta, "r", encoding="utf-8") as f:
        contenido = f.read()
    return {"sql": contenido}

@app.post("/api/registrar-evaluacion")
def registrar_evaluacion(eval_data: EvaluacionInput):
    exito, mensaje = ProyectoDAO.registrar_evaluacion(
        eval_data.id_proyecto, eval_data.tipo_evaluacion,
        eval_data.nota, eval_data.observaciones
    )
    if not exito:
        raise HTTPException(status_code=400, detail=mensaje)
    return {"status": "success", "mensaje": mensaje}

@app.post("/api/asignar-jurado")
def asignar_jurado(data: JuradoInput):
    exito, mensaje = ProyectoDAO.asignar_jurado(data.id_proyecto, data.id_docente)
    if not exito:
        raise HTTPException(status_code=400, detail=mensaje)
    return {"status": "success", "mensaje": mensaje}