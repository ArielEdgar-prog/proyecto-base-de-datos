# dao.py - Data Access Object (Objeto de Acceso a Datos)
# Aquí viven TODAS las consultas SQL del proyecto.
# Si cambiás de MySQL a PostgreSQL, solo tocás este archivo.

from database import get_connection  # Función que conecta a MySQL
from mysql.connector import Error    # Manejo de errores de MySQL


class ProyectoDAO:
    """Clase estática que ejecuta todas las operaciones contra la base de datos."""

    # ============================================
    # MAPA DE TABLAS: Frontend → MySQL
    # El frontend usa nombres en plural, MySQL en singular
    # ============================================
    TABLAS_PERMITIDAS = {
        "personas": "persona",
        "facultades": "facultad",
        "carreras": "carrera",
        "materias": "materia",
        "gestiones": "gestion",
        "clasificaciones": "clasificacion",
        "docentes": "docente",
        "proyectos": "proyecto",
        "estudiantes": "estudiante",
        "evaluaciones": "historial_evaluacion",
        "jurados": "proyecto_jurado",
        "defensas": "defensa",
        "equipos": "equipo",
        "archivos": "archivo",
        "comentarios": "comentario",
        "user_accounts": "user_account",
    }

    # ============================================
    # MÉTODOS DE LECTURA (SELECT)
    # ============================================

    @staticmethod
    def obtener_datos(tabla_alias):
        """Trae todos los registros de una tabla."""
        if tabla_alias not in ProyectoDAO.TABLAS_PERMITIDAS:
            return {"error": f"Tabla '{tabla_alias}' no permitida"}
        nombre_real = ProyectoDAO.TABLAS_PERMITIDAS[tabla_alias]
        conn = get_connection()  # Abre conexión a MySQL
        if not conn:
            return {"error": "Sin conexion a la base de datos"}
        try:
            cursor = conn.cursor(dictionary=True)  # Resultado como diccionario
            cursor.execute(f"SELECT * FROM {nombre_real}")  # Consulta SQL
            return cursor.fetchall()  # Retorna todos los registros
        except Error as e:
            return {"error": str(e)}
        finally:
            if conn and conn.is_connected():
                cursor.close()  # Cierra cursor
                conn.close()    # Cierra conexión

    @staticmethod
    def obtener_por_id(tabla_alias, id_valor):
        """Busca un registro por su ID."""
        if tabla_alias not in ProyectoDAO.TABLAS_PERMITIDAS:
            return {"error": f"Tabla '{tabla_alias}' no permitida"}
        nombre_real = ProyectoDAO.TABLAS_PERMITIDAS[tabla_alias]
        conn = get_connection()
        if not conn:
            return {"error": "Sin conexion a la base de datos"}
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute(f"SELECT * FROM {nombre_real} WHERE id_{nombre_real} = %s", (id_valor,))
            resultado = cursor.fetchone()  # Un solo registro
            return resultado if resultado else {"error": "Registro no encontrado"}
        except Error as e:
            return {"error": str(e)}
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def buscar_con_filtros(tabla_alias, filtros):
        """Busca registros con filtros dinámicos."""
        if tabla_alias not in ProyectoDAO.TABLAS_PERMITIDAS:
            return {"error": f"Tabla '{tabla_alias}' no permitida"}
        nombre_real = ProyectoDAO.TABLAS_PERMITIDAS[tabla_alias]
        conn = get_connection()
        if not conn:
            return {"error": "Sin conexion a la base de datos"}
        try:
            cursor = conn.cursor(dictionary=True)
            if not filtros:
                cursor.execute(f"SELECT * FROM {nombre_real}")
            else:
                # Construye WHERE dinámico: "columna = %s AND columna2 = %s"
                condiciones = []
                valores = []
                for columna, valor in filtros.items():
                    condiciones.append(f"{columna} = %s")
                    valores.append(valor)
                where_clause = " AND ".join(condiciones)
                cursor.execute(f"SELECT * FROM {nombre_real} WHERE {where_clause}", tuple(valores))
            return cursor.fetchall()
        except Error as e:
            return {"error": str(e)}
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def obtener_activos(tabla_alias):
        """Trae solo registros con activo = TRUE."""
        if tabla_alias not in ProyectoDAO.TABLAS_PERMITIDAS:
            return {"error": f"Tabla '{tabla_alias}' no permitida"}
        nombre_real = ProyectoDAO.TABLAS_PERMITIDAS[tabla_alias]
        conn = get_connection()
        if not conn:
            return {"error": "Sin conexion a la base de datos"}
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute(f"SELECT * FROM {nombre_real} WHERE activo = TRUE")
            return cursor.fetchall()
        except Error as e:
            return {"error": str(e)}
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def obtener_inactivos(tabla_alias):
        """Trae solo registros con activo = FALSE."""
        if tabla_alias not in ProyectoDAO.TABLAS_PERMITIDAS:
            return {"error": f"Tabla '{tabla_alias}' no permitida"}
        nombre_real = ProyectoDAO.TABLAS_PERMITIDAS[tabla_alias]
        conn = get_connection()
        if not conn:
            return {"error": "Sin conexion a la base de datos"}
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute(f"SELECT * FROM {nombre_real} WHERE activo = FALSE")
            return cursor.fetchall()
        except Error as e:
            return {"error": str(e)}
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    # ============================================
    # MÉTODOS DE REGISTRO (INSERT)
    # ============================================

    @staticmethod
    def registrar_persona(nombre, apellido, email):
        """Inserta una nueva persona en la tabla persona."""
        conn = get_connection()
        if not conn:
            return False, "Sin conexion a la base de datos"
        try:
            cursor = conn.cursor()
            cursor.execute(
                "INSERT INTO persona (nombre, apellido, email) VALUES (%s, %s, %s)",
                (nombre, apellido, email)
            )
            conn.commit()  # Guarda los cambios
            return True, "Persona registrada correctamente"
        except Error as e:
            return False, f"Error: {e.msg}"
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def registrar_docente(item, id_persona, especialidad, username, password):
        """Inserta un nuevo docente y crea su user_account. Relaciona con persona existente."""
        conn = get_connection()
        if not conn:
            return False, "Sin conexion a la base de datos"
        try:
            cursor = conn.cursor()
            # Obtener email de la persona para el user_account
            cursor.execute("SELECT email FROM persona WHERE id_persona = %s", (id_persona,))
            fila = cursor.fetchone()
            if not fila:
                return False, "Persona no encontrada"
            email = fila[0]
            # Crear user_account con tipo docente (id_tipo_usuario=2)
            cursor.execute(
                "INSERT INTO user_account (username, password_hash, email, id_tipo_usuario, activo) VALUES (%s, %s, %s, 2, 1)",
                (username, password, email)
            )
            id_user = cursor.lastrowid
            # Insertar docente vinculado al user_account
            cursor.execute(
                "INSERT INTO docente (item, id_persona, especialidad, id_user_account) VALUES (%s, %s, %s, %s)",
                (item, id_persona, especialidad, id_user)
            )
            conn.commit()
            return True, "Docente registrado correctamente"
        except Error as e:
            conn.rollback()
            return False, f"Error: {e.msg}"
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def registrar_estudiante(registro, id_persona, id_carrera, id_proyecto=None, username=None, password=None):
        """Inserta un nuevo estudiante y crea su user_account. Relaciona con persona, carrera y proyecto."""
        conn = get_connection()
        if not conn:
            return False, "Sin conexion a la base de datos"
        try:
            cursor = conn.cursor()
            id_user = None
            # Si se proporcionan username y password, crear user_account
            if username and password:
                cursor.execute("SELECT email FROM persona WHERE id_persona = %s", (id_persona,))
                fila = cursor.fetchone()
                if not fila:
                    return False, "Persona no encontrada"
                email = fila[0]
                # Crear user_account con tipo estudiante (id_tipo_usuario=3)
                cursor.execute(
                    "INSERT INTO user_account (username, password_hash, email, id_tipo_usuario, activo) VALUES (%s, %s, %s, 3, 1)",
                    (username, password, email)
                )
                id_user = cursor.lastrowid
            # Insertar estudiante vinculado al user_account (puede ser NULL si no se creó cuenta)
            cursor.execute(
                "INSERT INTO estudiante (registro, id_persona, id_carrera, id_proyecto, id_user_account) VALUES (%s, %s, %s, %s, %s)",
                (registro, id_persona, id_carrera, id_proyecto, id_user)
            )
            conn.commit()
            return True, "Estudiante registrado correctamente"
        except Error as e:
            conn.rollback()
            return False, f"Error: {e.msg}"
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def registrar_proyecto(titulo, descripcion, id_tutor, estado, id_materia, id_gestion, id_clasificacion):
        """Inserta un nuevo proyecto. Relaciona con tutor, materia, gestión y clasificación."""
        conn = get_connection()
        if not conn:
            return False, "Sin conexion a la base de datos"
        try:
            cursor = conn.cursor()
            cursor.execute(
                """INSERT INTO proyecto (titulo, descripcion, id_tutor, estado, fecha_registro, id_materia, id_gestion, id_clasificacion)
                   VALUES (%s, %s, %s, %s, CURDATE(), %s, %s, %s)""",
                (titulo, descripcion, id_tutor, estado, id_materia, id_gestion, id_clasificacion)
            )
            conn.commit()
            return True, "Proyecto registrado correctamente"
        except Error as e:
            return False, f"Error: {e.msg}"
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def registrar_materia(nombre, sigla, id_carrera):
        """Inserta una nueva materia. Relaciona con carrera existente."""
        conn = get_connection()
        if not conn:
            return False, "Sin conexion a la base de datos"
        try:
            cursor = conn.cursor()
            cursor.execute(
                "INSERT INTO materia (nombre, sigla, id_carrera) VALUES (%s, %s, %s)",
                (nombre, sigla, id_carrera)
            )
            conn.commit()
            return True, "Materia registrada correctamente"
        except Error as e:
            return False, f"Error: {e.msg}"
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def registrar_carrera(nombre, sigla, id_facultad):
        """Inserta una nueva carrera. Relaciona con facultad existente."""
        conn = get_connection()
        if not conn:
            return False, "Sin conexion a la base de datos"
        try:
            cursor = conn.cursor()
            cursor.execute(
                "INSERT INTO carrera (nombre, sigla, id_facultad) VALUES (%s, %s, %s)",
                (nombre, sigla, id_facultad)
            )
            conn.commit()
            return True, "Carrera registrada correctamente"
        except Error as e:
            return False, f"Error: {e.msg}"
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    # ============================================
    # MÉTODOS DE ASIGNACIÓN
    # ============================================

    @staticmethod
    def asignar_jurado(id_proyecto, id_docente):
        """Asigna un docente como jurado a un proyecto."""
        conn = get_connection()
        if not conn:
            return False, "Sin conexion a la base de datos"
        try:
            cursor = conn.cursor()
            cursor.execute(
                "INSERT INTO proyecto_jurado (id_proyecto, id_docente, fecha_asignacion) VALUES (%s, %s, CURDATE())",
                (id_proyecto, id_docente)
            )
            conn.commit()
            return True, "Jurado asignado correctamente."
        except Error as e:
            return False, f"Error: {e.msg}"
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def registrar_evaluacion(id_proyecto, tipo_evaluacion, nota, observaciones):
        """Registra una evaluación usando el stored procedure."""
        conn = get_connection()
        if not conn:
            return False, "Sin conexion a la base de datos"
        try:
            cursor = conn.cursor()
            args = (id_proyecto, tipo_evaluacion, nota, observaciones)
            cursor.callproc('sp_registrar_evaluacion', args)  # Llama al procedimiento
            conn.commit()
            return True, "Evaluacion registrada e integridad validada."
        except Error as e:
            return False, f"Error de BD interceptado: {e.msg}"
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    # ============================================
    # MÉTODOS PARA OBTENER LISTAS (para dropdowns)
    # ============================================

    @staticmethod
    def obtener_personas():
        """Trae todas las personas (para selects de docente/estudiante)."""
        conn = get_connection()
        if not conn:
            return []
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("SELECT id_persona, nombre, apellido FROM persona ORDER BY apellido")
            return cursor.fetchall()
        except Error as e:
            return []
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def obtener_docentes():
        """Trae todos los docentes (para select de tutor)."""
        conn = get_connection()
        if not conn:
            return []
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("""
                SELECT d.id_docente, CONCAT(p.nombre, ' ', p.apellido) AS nombre_completo
                FROM docente d INNER JOIN persona p ON d.id_persona = p.id_persona
                ORDER BY p.apellido
            """)
            return cursor.fetchall()
        except Error as e:
            return []
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def obtener_carreras():
        """Trae todas las carreras (para selects)."""
        conn = get_connection()
        if not conn:
            return []
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("SELECT id_carrera, nombre, sigla FROM carrera ORDER BY nombre")
            return cursor.fetchall()
        except Error as e:
            return []
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def obtener_materias():
        """Trae todas las materias (para selects)."""
        conn = get_connection()
        if not conn:
            return []
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("SELECT id_materia, nombre, sigla FROM materia ORDER BY nombre")
            return cursor.fetchall()
        except Error as e:
            return []
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def obtener_gestiones():
        """Trae todas las gestiones (para selects)."""
        conn = get_connection()
        if not conn:
            return []
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("SELECT id_gestion, anio FROM gestion ORDER BY anio DESC")
            return cursor.fetchall()
        except Error as e:
            return []
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def obtener_clasificaciones():
        """Trae todas las clasificaciones (para selects)."""
        conn = get_connection()
        if not conn:
            return []
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("SELECT id_clasificacion, nombre FROM clasificacion ORDER BY nombre")
            return cursor.fetchall()
        except Error as e:
            return []
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def obtener_facultades():
        """Trae todas las facultades (para selects)."""
        conn = get_connection()
        if not conn:
            return []
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("SELECT id_facultad, nombre, sigla FROM facultad ORDER BY nombre")
            return cursor.fetchall()
        except Error as e:
            return []
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def obtener_proyectos():
        """Trae todos los proyectos (para selects)."""
        conn = get_connection()
        if not conn:
            return []
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("SELECT id_proyecto, titulo FROM proyecto ORDER BY titulo")
            return cursor.fetchall()
        except Error as e:
            return []
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    # ============================================
    # REPORTES
    # ============================================

    @staticmethod
    def obtener_reporte_complejo():
        """Usa la vista vw_reporte_proyectos para reporte detallado."""
        conn = get_connection()
        if not conn:
            return {"error": "Sin conexion a la base de datos"}
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("SELECT * FROM vw_reporte_proyectos")
            return cursor.fetchall()
        except Error as e:
            return {"error": str(e)}
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def obtener_reporte_general():
        """Cuenta registros en todas las tablas principales."""
        conn = get_connection()
        if not conn:
            return {"error": "Sin conexion a la base de datos"}
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("""
                SELECT 'Proyectos' AS tabla, COUNT(*) AS total_registros FROM proyecto
                UNION ALL SELECT 'Estudiantes', COUNT(*) FROM estudiante
                UNION ALL SELECT 'Docentes', COUNT(*) FROM docente
                UNION ALL SELECT 'Materias', COUNT(*) FROM materia
                UNION ALL SELECT 'Carreras', COUNT(*) FROM carrera
                UNION ALL SELECT 'Facultades', COUNT(*) FROM facultad
                UNION ALL SELECT 'Evaluaciones', COUNT(*) FROM historial_evaluacion
                UNION ALL SELECT 'Jurados', COUNT(*) FROM proyecto_jurado
                UNION ALL SELECT 'Archivos', COUNT(*) FROM archivo
                UNION ALL SELECT 'Comentarios', COUNT(*) FROM comentario
                UNION ALL SELECT 'Alertas', COUNT(*) FROM alerta
                UNION ALL SELECT 'Historial', COUNT(*) FROM historial_accion
            """)
            return cursor.fetchall()
        except Error as e:
            return {"error": str(e)}
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def obtener_reporte_por_fechas(fecha_inicio, fecha_fin):
        """Proyectos en un rango de fechas específico."""
        conn = get_connection()
        if not conn:
            return {"error": "Sin conexion a la base de datos"}
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("""
                SELECT p.id_proyecto, p.titulo, p.fecha_registro, p.estado,
                       CONCAT(pers.nombre, ' ', pers.apellido) AS tutor
                FROM proyecto p
                INNER JOIN docente d ON p.id_tutor = d.id_docente
                INNER JOIN persona pers ON d.id_persona = pers.id_persona
                WHERE p.fecha_registro BETWEEN %s AND %s
                ORDER BY p.fecha_registro
            """, (fecha_inicio, fecha_fin))
            return cursor.fetchall()
        except Error as e:
            return {"error": str(e)}
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def obtener_reporte_agrupado():
        """Proyectos agrupados por estado con porcentaje."""
        conn = get_connection()
        if not conn:
            return {"error": "Sin conexion a la base de datos"}
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("""
                SELECT estado, COUNT(*) AS cantidad,
                       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM proyecto), 2) AS porcentaje
                FROM proyecto GROUP BY estado ORDER BY cantidad DESC
            """)
            return cursor.fetchall()
        except Error as e:
            return {"error": str(e)}
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def obtener_reporte_detallado(id_proyecto):
        """Detalle completo de un proyecto con todos sus datos."""
        conn = get_connection()
        if not conn:
            return {"error": "Sin conexion a la base de datos"}
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("""
                SELECT p.id_proyecto, p.titulo, p.descripcion, p.estado, p.fecha_registro,
                       CONCAT(pers_t.nombre, ' ', pers_t.apellido) AS tutor,
                       d.especialidad AS tutor_especialidad,
                       m.nombre AS materia, c.nombre AS clasificacion, g.anio AS gestion,
                       (SELECT COUNT(*) FROM estudiante e WHERE e.id_proyecto = p.id_proyecto) AS num_estudiantes,
                       (SELECT COUNT(*) FROM historial_evaluacion he WHERE he.id_proyecto = p.id_proyecto) AS num_evaluaciones,
                       (SELECT COALESCE(AVG(he2.nota), 0) FROM historial_evaluacion he2 WHERE he2.id_proyecto = p.id_proyecto) AS promedio_nota
                FROM proyecto p
                INNER JOIN docente d ON p.id_tutor = d.id_docente
                INNER JOIN persona pers_t ON d.id_persona = pers_t.id_persona
                LEFT JOIN materia m ON p.id_materia = m.id_materia
                LEFT JOIN clasificacion c ON p.id_clasificacion = c.id_clasificacion
                INNER JOIN gestion g ON p.id_gestion = g.id_gestion
                WHERE p.id_proyecto = %s
            """, (id_proyecto,))
            return cursor.fetchone() or {"error": "Proyecto no encontrado"}
        except Error as e:
            return {"error": str(e)}
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    # ============================================
    # HISTORIAL Y ALERTAS
    # ============================================

    @staticmethod
    def obtener_historial():
        """Historial de acciones con datos de usuario y proyecto."""
        conn = get_connection()
        if not conn:
            return {"error": "Sin conexion a la base de datos"}
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("""
                SELECT ha.id_historial, ha.accion, ha.fecha, ha.ip_address,
                       CONCAT(pers.nombre, ' ', pers.apellido) AS usuario,
                       p.titulo AS proyecto
                FROM historial_accion ha
                LEFT JOIN user_account ua ON ha.id_user_account = ua.id_user_account
                LEFT JOIN docente doc ON ua.id_user_account = doc.id_user_account
                LEFT JOIN persona pers ON doc.id_persona = pers.id_persona
                LEFT JOIN proyecto p ON ha.id_proyecto = p.id_proyecto
                ORDER BY ha.fecha DESC
            """)
            return cursor.fetchall()
        except Error as e:
            return {"error": str(e)}
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def obtener_top10():
        """Top 10 docentes con más proyectos como tutor."""
        conn = get_connection()
        if not conn:
            return {"error": "Sin conexion a la base de datos"}
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("""
                SELECT CONCAT(pers.nombre, ' ', pers.apellido) AS docente,
                       d.especialidad, COUNT(p.id_proyecto) AS total_proyectos
                FROM docente d
                INNER JOIN persona pers ON d.id_persona = pers.id_persona
                LEFT JOIN proyecto p ON d.id_docente = p.id_tutor
                GROUP BY d.id_docente, pers.nombre, pers.apellido, d.especialidad
                ORDER BY total_proyectos DESC LIMIT 10
            """)
            return cursor.fetchall()
        except Error as e:
            return {"error": str(e)}
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def obtener_alertas():
        """Alertas del sistema con info del usuario."""
        conn = get_connection()
        if not conn:
            return {"error": "Sin conexion a la base de datos"}
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("""
                SELECT a.id_alerta, a.mensaje, a.leido, a.fecha,
                       ua.username, tu.nombre AS tipo_usuario
                FROM alerta a
                INNER JOIN user_account ua ON a.id_user_account = ua.id_user_account
                INNER JOIN tipo_usuario tu ON ua.id_tipo_usuario = tu.id_tipo_usuario
                ORDER BY a.fecha DESC
            """)
            return cursor.fetchall()
        except Error as e:
            return {"error": str(e)}
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    # ============================================
    # ESTADISTICAS PARA DASHBOARD
    # ============================================

    @staticmethod
    def obtener_estadisticas():
        """5 queries para los 5 gráficos del dashboard."""
        conn = get_connection()
        if not conn:
            return {"error": "Sin conexion a la base de datos"}
        try:
            cursor = conn.cursor(dictionary=True)
            stats = {}

            # Gráfico 1: Estados de proyectos (Pie chart)
            cursor.execute("""
                SELECT estado, COUNT(*) AS cantidad,
                       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM proyecto), 2) AS porcentaje
                FROM proyecto GROUP BY estado ORDER BY cantidad DESC
            """)
            stats["estado_proyectos"] = cursor.fetchall()

            # Gráfico 2: Estudiantes por carrera (Pie chart)
            cursor.execute("""
                SELECT c.nombre AS carrera, c.sigla,
                       COUNT(e.id_estudiante) AS total_estudiantes,
                       ROUND(COUNT(e.id_estudiante) * 100.0 / (SELECT COUNT(*) FROM estudiante), 2) AS porcentaje
                FROM estudiante e
                INNER JOIN carrera c ON e.id_carrera = c.id_carrera
                GROUP BY c.id_carrera, c.nombre, c.sigla
                ORDER BY total_estudiantes DESC
            """)
            stats["carrera_estudiantes"] = cursor.fetchall()

            # Gráfico 3: Rangos de notas (Bar chart / Histograma)
            cursor.execute("""
                SELECT
                    CASE
                        WHEN he.nota BETWEEN 0 AND 20 THEN '0-20 Malo'
                        WHEN he.nota BETWEEN 21 AND 40 THEN '21-40 Deficiente'
                        WHEN he.nota BETWEEN 41 AND 60 THEN '41-60 Aceptable'
                        WHEN he.nota BETWEEN 61 AND 80 THEN '61-80 Bueno'
                        WHEN he.nota BETWEEN 81 AND 100 THEN '81-100 Excelente'
                    END AS rango_nota,
                    COUNT(*) AS cantidad,
                    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM historial_evaluacion), 2) AS porcentaje
                FROM historial_evaluacion he
                GROUP BY rango_nota
                ORDER BY
                    CASE rango_nota
                        WHEN '0-20 Malo' THEN 1
                        WHEN '21-40 Deficiente' THEN 2
                        WHEN '41-60 Aceptable' THEN 3
                        WHEN '61-80 Bueno' THEN 4
                        WHEN '81-100 Excelente' THEN 5
                    END
            """)
            stats["rangos_notas"] = cursor.fetchall()

            # Gráfico 4: Top docentes (Bar horizontal)
            cursor.execute("""
                SELECT CONCAT(pers.nombre, ' ', pers.apellido) AS docente,
                       d.especialidad, COUNT(p.id_proyecto) AS total_proyectos
                FROM docente d
                INNER JOIN persona pers ON d.id_persona = pers.id_persona
                LEFT JOIN proyecto p ON d.id_docente = p.id_tutor
                GROUP BY d.id_docente, pers.nombre, pers.apellido, d.especialidad
                ORDER BY total_proyectos DESC LIMIT 10
            """)
            stats["docentes_top"] = cursor.fetchall()

            # Gráfico 5: Proyectos por gestión (Stacked bar)
            cursor.execute("""
                SELECT g.anio AS gestion,
                       COUNT(p.id_proyecto) AS total_proyectos,
                       SUM(CASE WHEN p.estado = 'Aprobado' THEN 1 ELSE 0 END) AS aprobados,
                       SUM(CASE WHEN p.estado = 'En Desarrollo' THEN 1 ELSE 0 END) AS en_desarrollo,
                       SUM(CASE WHEN p.estado = 'Propuesta' THEN 1 ELSE 0 END) AS propuestas,
                       SUM(CASE WHEN p.estado = 'Rechazado' THEN 1 ELSE 0 END) AS rechazados
                FROM proyecto p
                INNER JOIN gestion g ON p.id_gestion = g.id_gestion
                GROUP BY g.anio ORDER BY g.anio
            """)
            stats["proyectos_gestion"] = cursor.fetchall()

            return stats
        except Error as e:
            return {"error": str(e)}
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()
