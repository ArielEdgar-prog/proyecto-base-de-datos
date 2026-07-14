from database import get_connection
from mysql.connector import Error

class ProyectoDAO:

    @staticmethod
    def obtener_reporte_complejo():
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
    def registrar_evaluacion(id_proyecto, tipo_evaluacion, nota, observaciones):
        conn = get_connection()
        if not conn:
            return False, "Sin conexion a la base de datos"
        try:
            cursor = conn.cursor()
            args = (id_proyecto, tipo_evaluacion, nota, observaciones)
            cursor.callproc('sp_registrar_evaluacion', args)
            conn.commit()
            return True, "Evaluacion registrada e integridad validada."
        except Error as e:
            return False, f"Error de BD interceptado: {e.msg}"
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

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
    }

    @staticmethod
    def obtener_datos(tabla_alias):
        if tabla_alias not in ProyectoDAO.TABLAS_PERMITIDAS:
            return {"error": f"Tabla '{tabla_alias}' no permitida"}
        nombre_real = ProyectoDAO.TABLAS_PERMITIDAS[tabla_alias]
        conn = get_connection()
        if not conn:
            return {"error": "Sin conexion a la base de datos"}
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute(f"SELECT * FROM {nombre_real}")
            return cursor.fetchall()
        except Error as e:
            return {"error": str(e)}
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def asignar_jurado(id_proyecto, id_docente):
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

    # ===================================================
    # CONSULTAS OPERATIVAS
    # ===================================================

    @staticmethod
    def obtener_por_id(tabla_alias, id_valor):
        if tabla_alias not in ProyectoDAO.TABLAS_PERMITIDAS:
            return {"error": f"Tabla '{tabla_alias}' no permitida"}
        nombre_real = ProyectoDAO.TABLAS_PERMITIDAS[tabla_alias]
        conn = get_connection()
        if not conn:
            return {"error": "Sin conexion a la base de datos"}
        try:
            cursor = conn.cursor(dictionary=True)
            cursor.execute(f"SELECT * FROM {nombre_real} WHERE id_{nombre_real} = %s", (id_valor,))
            resultado = cursor.fetchone()
            return resultado if resultado else {"error": "Registro no encontrado"}
        except Error as e:
            return {"error": str(e)}
        finally:
            if conn and conn.is_connected():
                cursor.close()
                conn.close()

    @staticmethod
    def buscar_con_filtros(tabla_alias, filtros):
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

    # ===================================================
    # REPORTES
    # ===================================================

    @staticmethod
    def obtener_reporte_general():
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

    @staticmethod
    def obtener_historial():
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

    # ===================================================
    # ESTADISTICAS PARA DASHBOARD
    # ===================================================

    @staticmethod
    def obtener_estadisticas():
        conn = get_connection()
        if not conn:
            return {"error": "Sin conexion a la base de datos"}
        try:
            cursor = conn.cursor(dictionary=True)
            stats = {}

            cursor.execute("""
                SELECT estado, COUNT(*) AS cantidad,
                       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM proyecto), 2) AS porcentaje
                FROM proyecto GROUP BY estado ORDER BY cantidad DESC
            """)
            stats["estado_proyectos"] = cursor.fetchall()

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