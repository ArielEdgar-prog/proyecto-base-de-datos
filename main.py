# main.py - Servidor web con FastAPI
# Recibe peticiones del navegador y responde con datos JSON
# Cada función = una ruta URL que el navegador puede pedir

from fastapi import FastAPI, HTTPException           # Framework web
from fastapi.middleware.cors import CORSMiddleware    # Permite conexiones desde el navegador
from fastapi.responses import FileResponse           # Sirve archivos HTML
from pydantic import BaseModel, Field                # Modelos de datos con validación
from typing import Dict, Optional                          # Tipos de datos
from dao import ProyectoDAO                          # Capa de acceso a datos
import os                                            # Para rutas de archivos

# ============================================
# CONFIGURACIÓN DE LA APP
# ============================================

app = FastAPI(
    title="API Control de Proyectos Academicos",
    description="Backend para la gestion y trazabilidad de proyectos de grado.",
    version="1.0.0"
)

# CORS: Permite que el navegador se conecte al servidor
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],       # Permitir todos los orígenes
    allow_credentials=True,
    allow_methods=["*"],       # Permitir todos los métodos (GET, POST, etc.)
    allow_headers=["*"],       # Permitir todos los headers
)

# ============================================
# MODELOS DE DATOS (Pydantic)
# Definen qué campos recibe cada endpoint POST
# ============================================

class EvaluacionInput(BaseModel):
    """Campos para registrar una evaluación."""
    id_proyecto: int
    tipo_evaluacion: str
    nota: float = Field(..., ge=0, le=100)  # Nota entre 0 y 100
    observaciones: str

class JuradoInput(BaseModel):
    """Campos para asignar un jurado."""
    id_proyecto: int
    id_docente: int

class BusquedaInput(BaseModel):
    """Campos para buscar con filtros."""
    filtros: Dict[str, str] = {}

class PersonaInput(BaseModel):
    """Campos para registrar una persona."""
    nombre: str
    apellido: str
    email: str

class DocenteInput(BaseModel):
    """Campos para registrar un docente."""
    item: str
    id_persona: int
    especialidad: str
    username: str
    password: str

class EstudianteInput(BaseModel):
    """Campos para registrar un estudiante."""
    registro: str
    id_persona: int
    id_carrera: int
    id_proyecto: Optional[int] = None
    username: Optional[str] = None
    password: Optional[str] = None

class ProyectoInput(BaseModel):
    """Campos para registrar un proyecto."""
    titulo: str
    descripcion: str
    id_tutor: int
    estado: str = "Propuesta"
    id_materia: int = None
    id_gestion: int
    id_clasificacion: int = None

class MateriaInput(BaseModel):
    """Campos para registrar una materia."""
    nombre: str
    sigla: str
    id_carrera: int

class CarreraInput(BaseModel):
    """Campos para registrar una carrera."""
    nombre: str
    sigla: str
    id_facultad: int

# Lista de tablas que el frontend puede mostrar
TABLAS_VISIBLES = ["personas","facultades","carreras","materias","gestiones","clasificaciones","docentes","proyectos","estudiantes","evaluaciones","jurados","defensas","equipos","user_accounts"]

# ============================================
# ENDPOINTS GET (Leer datos)
# ============================================

@app.get("/")
def home():
    """Sirve el archivo index.html como página principal."""
    return FileResponse("frontend_proyectos/index.html")

@app.get("/api/tablas")
def listar_tablas():
    """Retorna la lista de tablas disponibles."""
    return {"tablas": TABLAS_VISIBLES}

@app.get("/api/datos/{tabla}")
def obtener_datos_tabla(tabla: str):
    """Trae todos los registros de una tabla."""
    if tabla not in TABLAS_VISIBLES:
        raise HTTPException(status_code=404, detail="Tabla no encontrada")
    datos = ProyectoDAO.obtener_datos(tabla)  # Llama al DAO
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=500, detail=datos["error"])
    return {"tabla": tabla, "data": datos}  # Retorna JSON

@app.get("/api/datos/{tabla}/{id_valor}")
def obtener_por_id(tabla: str, id_valor: int):
    """Busca un registro por ID."""
    if tabla not in TABLAS_VISIBLES:
        raise HTTPException(status_code=404, detail="Tabla no encontrada")
    datos = ProyectoDAO.obtener_por_id(tabla, id_valor)
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=404, detail=datos["error"])
    return {"data": datos}

@app.post("/api/buscar/{tabla}")
def buscar_con_filtros(tabla: str, body: BusquedaInput):
    """Busca registros con filtros dinámicos."""
    if tabla not in TABLAS_VISIBLES:
        raise HTTPException(status_code=404, detail="Tabla no encontrada")
    datos = ProyectoDAO.buscar_con_filtros(tabla, body.filtros)
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=500, detail=datos["error"])
    return {"tabla": tabla, "data": datos}

@app.get("/api/datos/{tabla}/activos")
def obtener_activos(tabla: str):
    """Trae solo registros activos."""
    if tabla not in TABLAS_VISIBLES:
        raise HTTPException(status_code=404, detail="Tabla no encontrada")
    datos = ProyectoDAO.obtener_activos(tabla)
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=500, detail=datos["error"])
    return {"tabla": tabla, "data": datos}

@app.get("/api/datos/{tabla}/inactivos")
def obtener_inactivos(tabla: str):
    """Trae solo registros inactivos."""
    if tabla not in TABLAS_VISIBLES:
        raise HTTPException(status_code=404, detail="Tabla no encontrada")
    datos = ProyectoDAO.obtener_inactivos(tabla)
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=500, detail=datos["error"])
    return {"tabla": tabla, "data": datos}

# ============================================
# ENDPOINTS GET (Reportes)
# ============================================

@app.get("/api/reporte-proyectos")
def obtener_reporte():
    """Reporte detallado usando la vista vw_reporte_proyectos."""
    reporte = ProyectoDAO.obtener_reporte_complejo()
    if isinstance(reporte, dict) and "error" in reporte:
        raise HTTPException(status_code=500, detail=reporte["error"])
    return {"data": reporte}

@app.get("/api/reporte-general")
def reporte_general():
    """Cuenta registros en todas las tablas."""
    datos = ProyectoDAO.obtener_reporte_general()
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=500, detail=datos["error"])
    return {"data": datos}

@app.get("/api/reporte-por-fechas")
def reporte_por_fechas(inicio: str, fin: str):
    """Proyectos en un rango de fechas."""
    datos = ProyectoDAO.obtener_reporte_por_fechas(inicio, fin)
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=500, detail=datos["error"])
    return {"data": datos}

@app.get("/api/reporte-agrupado")
def reporte_agrupado():
    """Proyectos agrupados por estado."""
    datos = ProyectoDAO.obtener_reporte_agrupado()
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=500, detail=datos["error"])
    return {"data": datos}

@app.get("/api/reporte-detallado/{id_proyecto}")
def reporte_detallado(id_proyecto: int):
    """Detalle completo de un proyecto."""
    datos = ProyectoDAO.obtener_reporte_detallado(id_proyecto)
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=404, detail=datos["error"])
    return {"data": datos}

@app.get("/api/historial")
def historial():
    """Historial de acciones del sistema."""
    datos = ProyectoDAO.obtener_historial()
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=500, detail=datos["error"])
    return {"data": datos}

@app.get("/api/top10")
def top10():
    """Top 10 docentes con más proyectos."""
    datos = ProyectoDAO.obtener_top10()
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=500, detail=datos["error"])
    return {"data": datos}

@app.get("/api/alertas")
def alertas():
    """Alertas del sistema."""
    datos = ProyectoDAO.obtener_alertas()
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=500, detail=datos["error"])
    return {"data": datos}

@app.get("/api/estadisticas")
def estadisticas():
    """5 queries para los gráficos del dashboard."""
    datos = ProyectoDAO.obtener_estadisticas()
    if isinstance(datos, dict) and "error" in datos:
        raise HTTPException(status_code=500, detail=datos["error"])
    return datos

@app.get("/api/consultas-sql")
def obtener_consultas_sql():
    """Retorna el contenido del archivo SQL de consultas."""
    ruta = os.path.join(os.path.dirname(__file__), "Procedimientos, vistas y datos de ejemplo.sql")
    if not os.path.exists(ruta):
        raise HTTPException(status_code=404, detail="Archivo SQL no encontrado")
    with open(ruta, "r", encoding="utf-8") as f:
        contenido = f.read()
    return {"sql": contenido}

# ============================================
# ENDPOINTS GET (Para dropdowns de registro)
# ============================================

@app.get("/api/listas/personas")
def listar_personas():
    """Lista de personas para selects de docente/estudiante."""
    return {"data": ProyectoDAO.obtener_personas()}

@app.get("/api/listas/docentes")
def listar_docentes():
    """Lista de docentes para select de tutor."""
    return {"data": ProyectoDAO.obtener_docentes()}

@app.get("/api/listas/carreras")
def listar_carreras():
    """Lista de carreras para selects."""
    return {"data": ProyectoDAO.obtener_carreras()}

@app.get("/api/listas/materias")
def listar_materias():
    """Lista de materias para selects."""
    return {"data": ProyectoDAO.obtener_materias()}

@app.get("/api/listas/gestiones")
def listar_gestiones():
    """Lista de gestiones para selects."""
    return {"data": ProyectoDAO.obtener_gestiones()}

@app.get("/api/listas/clasificaciones")
def listar_clasificaciones():
    """Lista de clasificaciones para selects."""
    return {"data": ProyectoDAO.obtener_clasificaciones()}

@app.get("/api/listas/facultades")
def listar_facultades():
    """Lista de facultades para selects."""
    return {"data": ProyectoDAO.obtener_facultades()}

@app.get("/api/listas/proyectos")
def listar_proyectos():
    """Lista de proyectos para selects."""
    return {"data": ProyectoDAO.obtener_proyectos()}

# ============================================
# ENDPOINTS POST (Registrar datos)
# ============================================

@app.post("/api/registrar/persona")
def registrar_persona(data: PersonaInput):
    """Registra una nueva persona en la base de datos."""
    exito, mensaje = ProyectoDAO.registrar_persona(data.nombre, data.apellido, data.email)
    if not exito:
        raise HTTPException(status_code=400, detail=mensaje)
    return {"status": "success", "mensaje": mensaje}

@app.post("/api/registrar/docente")
def registrar_docente(data: DocenteInput):
    """Registra un nuevo docente y crea su cuenta de usuario."""
    exito, mensaje = ProyectoDAO.registrar_docente(data.item, data.id_persona, data.especialidad, data.username, data.password)
    if not exito:
        raise HTTPException(status_code=400, detail=mensaje)
    return {"status": "success", "mensaje": mensaje}

@app.post("/api/registrar/estudiante")
def registrar_estudiante(data: EstudianteInput):
    """Registra un nuevo estudiante y opcionalmente crea su cuenta de usuario."""
    exito, mensaje = ProyectoDAO.registrar_estudiante(data.registro, data.id_persona, data.id_carrera, data.id_proyecto, data.username, data.password)
    if not exito:
        raise HTTPException(status_code=400, detail=mensaje)
    return {"status": "success", "mensaje": mensaje}

@app.post("/api/registrar/proyecto")
def registrar_proyecto(data: ProyectoInput):
    """Registra un nuevo proyecto."""
    exito, mensaje = ProyectoDAO.registrar_proyecto(
        data.titulo, data.descripcion, data.id_tutor, data.estado,
        data.id_materia, data.id_gestion, data.id_clasificacion
    )
    if not exito:
        raise HTTPException(status_code=400, detail=mensaje)
    return {"status": "success", "mensaje": mensaje}

@app.post("/api/registrar/materia")
def registrar_materia(data: MateriaInput):
    """Registra una nueva materia."""
    exito, mensaje = ProyectoDAO.registrar_materia(data.nombre, data.sigla, data.id_carrera)
    if not exito:
        raise HTTPException(status_code=400, detail=mensaje)
    return {"status": "success", "mensaje": mensaje}

@app.post("/api/registrar/carrera")
def registrar_carrera(data: CarreraInput):
    """Registra una nueva carrera."""
    exito, mensaje = ProyectoDAO.registrar_carrera(data.nombre, data.sigla, data.id_facultad)
    if not exito:
        raise HTTPException(status_code=400, detail=mensaje)
    return {"status": "success", "mensaje": mensaje}

# ============================================
# ENDPOINTS POST (Operaciones especiales)
# ============================================

@app.post("/api/registrar-evaluacion")
def registrar_evaluacion(eval_data: EvaluacionInput):
    """Registra evaluación usando stored procedure."""
    exito, mensaje = ProyectoDAO.registrar_evaluacion(
        eval_data.id_proyecto, eval_data.tipo_evaluacion,
        eval_data.nota, eval_data.observaciones
    )
    if not exito:
        raise HTTPException(status_code=400, detail=mensaje)
    return {"status": "success", "mensaje": mensaje}

@app.post("/api/asignar-jurado")
def asignar_jurado(data: JuradoInput):
    """Asigna un docente como jurado a un proyecto."""
    exito, mensaje = ProyectoDAO.asignar_jurado(data.id_proyecto, data.id_docente)
    if not exito:
        raise HTTPException(status_code=400, detail=mensaje)
    return {"status": "success", "mensaje": mensaje}
