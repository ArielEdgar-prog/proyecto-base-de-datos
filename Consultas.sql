USE control_proyectos_academicos_v2;

-- =====================================================
-- SECCIÓN 1: CONSULTAS OPERATIVAS OBLIGATORIAS (10)
-- =====================================================

-- CONSULTA 1: Consulta general de registros (SELECT *)
-- Muestra todos los proyectos del sistema
SELECT * FROM proyecto;

-- CONSULTA 2: Consulta individual por clave primaria
-- Busca un proyecto específico por su ID
SELECT * FROM proyecto WHERE id_proyecto = 1;

-- CONSULTA 3: Consulta por múltiples criterios de búsqueda
-- Filtra por estado, gestión y clasificación al mismo tiempo
SELECT * FROM proyecto
WHERE estado = 'En Desarrollo'
  AND id_gestion = 3
  AND id_clasificacion = 2;

-- CONSULTA 4: Consulta de registros activos
-- Muestra las gestiones activas
SELECT * FROM gestion WHERE activo = TRUE;

-- CONSULTA 5: Consulta de registros inactivos
-- Muestra las gestiones inactivas
SELECT * FROM gestion WHERE activo = FALSE;

-- CONSULTA 6: Consulta con al menos 3 tablas relacionadas (JOIN)
-- Proyecto + Docente + Persona: muestra el tutor de cada proyecto
SELECT
    p.id_proyecto,
    p.titulo,
    CONCAT(pers.nombre, ' ', pers.apellido) AS tutor,
    d.especialidad,
    p.estado
FROM proyecto p
INNER JOIN docente d ON p.id_tutor = d.id_docente
INNER JOIN persona pers ON d.id_persona = pers.id_persona
ORDER BY p.estado;

-- CONSULTA 7: Consulta con funciones agregadas (COUNT, AVG, MAX, MIN)
-- Estadísticas generales de evaluaciones por proyecto
SELECT
    id_proyecto,
    COUNT(*) AS total_evaluaciones,
    AVG(nota) AS promedio_nota,
    MAX(nota) AS nota_maxima,
    MIN(nota) AS nota_minima
FROM historial_evaluacion
GROUP BY id_proyecto;

-- CONSULTA 8: Consulta con funciones de fecha
-- Proyectos registrados en el año actual
SELECT
    id_proyecto,
    titulo,
    fecha_registro,
    YEAR(fecha_registro) AS anio,
    MONTH(fecha_registro) AS mes,
    DAY(fecha_registro) AS dia
FROM proyecto
WHERE YEAR(fecha_registro) = YEAR(CURDATE())
ORDER BY fecha_registro;

-- CONSULTA 9: Consulta con subconsulta
-- Proyectos que tienen al menos un estudiante asignado
SELECT
    id_proyecto,
    titulo,
    estado
FROM proyecto
WHERE id_proyecto IN (
    SELECT DISTINCT id_proyecto
    FROM estudiante
    WHERE id_proyecto IS NOT NULL
);

-- CONSULTA 10: Consulta con ordenamientos y filtros avanzados
-- Proyectos ordenados por estado y fecha, con paginación
SELECT
    p.id_proyecto,
    p.titulo,
    p.estado,
    p.fecha_registro,
    CONCAT(pers.nombre, ' ', pers.apellido) AS tutor
FROM proyecto p
INNER JOIN docente d ON p.id_tutor = d.id_docente
INNER JOIN persona pers ON d.id_persona = pers.id_persona
ORDER BY
    CASE p.estado
        WHEN 'En Desarrollo' THEN 1
        WHEN 'Propuesta' THEN 2
        WHEN 'Evaluado' THEN 3
        WHEN 'Aprobado' THEN 4
        WHEN 'Rechazado' THEN 5
    END ASC,
    p.fecha_registro DESC
LIMIT 5 OFFSET 0;


-- =====================================================
-- SECCIÓN 2: REPORTES OBLIGATORIOS (7)
-- =====================================================

-- REPORTE 1: Reporte general del sistema
-- Resumen de registros en todas las tablas principales
SELECT 'Proyectos' AS tabla, COUNT(*) AS total_registros FROM proyecto
UNION ALL
SELECT 'Estudiantes', COUNT(*) FROM estudiante
UNION ALL
SELECT 'Docentes', COUNT(*) FROM docente
UNION ALL
SELECT 'Materias', COUNT(*) FROM materia
UNION ALL
SELECT 'Carreras', COUNT(*) FROM carrera
UNION ALL
SELECT 'Facultades', COUNT(*) FROM facultad
UNION ALL
SELECT 'Evaluaciones', COUNT(*) FROM historial_evaluacion
UNION ALL
SELECT 'Jurados', COUNT(*) FROM proyecto_jurado
UNION ALL
SELECT 'Archivos', COUNT(*) FROM archivo
UNION ALL
SELECT 'Comentarios', COUNT(*) FROM comentario
UNION ALL
SELECT 'Alertas', COUNT(*) FROM alerta
UNION ALL
SELECT 'Historial', COUNT(*) FROM historial_accion;

-- REPORTE 2: Reporte filtrado por fechas
-- Proyectos registrados en un rango de fechas específico
SELECT
    p.id_proyecto,
    p.titulo,
    p.fecha_registro,
    p.estado,
    CONCAT(pers.nombre, ' ', pers.apellido) AS tutor
FROM proyecto p
INNER JOIN docente d ON p.id_tutor = d.id_docente
INNER JOIN persona pers ON d.id_persona = pers.id_persona
WHERE p.fecha_registro BETWEEN '2024-01-01' AND '2026-12-31'
ORDER BY p.fecha_registro;

-- REPORTE 3: Reporte resumido por agrupaciones
-- Cantidad de proyectos por estado
SELECT
    estado,
    COUNT(*) AS cantidad,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM proyecto), 2) AS porcentaje
FROM proyecto
GROUP BY estado
ORDER BY cantidad DESC;

-- REPORTE 4: Reporte detallado por entidad principal
-- Información completa de un proyecto específico (con todos sus datos relacionados)
SELECT
    p.id_proyecto,
    p.titulo,
    p.descripcion,
    p.estado,
    p.fecha_registro,
    CONCAT(pers_t.nombre, ' ', pers_t.apellido) AS tutor,
    d.especialidad AS tutor_especialidad,
    m.nombre AS materia,
    c.nombre AS clasificacion,
    g.anio AS gestion,
    (SELECT COUNT(*) FROM estudiante e WHERE e.id_proyecto = p.id_proyecto) AS num_estudiantes,
    (SELECT COUNT(*) FROM historial_evaluacion he WHERE he.id_proyecto = p.id_proyecto) AS num_evaluaciones,
    (SELECT COALESCE(AVG(he2.nota), 0) FROM historial_evaluacion he2 WHERE he2.id_proyecto = p.id_proyecto) AS promedio_nota
FROM proyecto p
INNER JOIN docente d ON p.id_tutor = d.id_docente
INNER JOIN persona pers_t ON d.id_persona = pers_t.id_persona
LEFT JOIN materia m ON p.id_materia = m.id_materia
LEFT JOIN clasificacion c ON p.id_clasificacion = c.id_clasificacion
INNER JOIN gestion g ON p.id_gestion = g.id_gestion
WHERE p.id_proyecto = 1;

-- REPORTE 5: Reporte de registros históricos
-- Historial de acciones del sistema con datos de usuario y proyecto
SELECT
    ha.id_historial,
    ha.accion,
    ha.fecha,
    ha.ip_address,
    CONCAT(pers.nombre, ' ', pers.apellido) AS usuario,
    p.titulo AS proyecto
FROM historial_accion ha
LEFT JOIN user_account ua ON ha.id_user_account = ua.id_user_account
LEFT JOIN docente doc ON ua.id_user_account = doc.id_user_account
LEFT JOIN persona pers ON doc.id_persona = pers.id_persona
LEFT JOIN proyecto p ON ha.id_proyecto = p.id_proyecto
ORDER BY ha.fecha DESC;

-- REPORTE 6: Top 10 registros con mayor frecuencia
-- Los 10 docentes con más proyectos asignados como tutor
SELECT
    CONCAT(pers.nombre, ' ', pers.apellido) AS docente,
    d.especialidad,
    COUNT(p.id_proyecto) AS total_proyectos
FROM docente d
INNER JOIN persona pers ON d.id_persona = pers.id_persona
LEFT JOIN proyecto p ON d.id_docente = p.id_tutor
GROUP BY d.id_docente, pers.nombre, pers.apellido, d.especialidad
ORDER BY total_proyectos DESC
LIMIT 10;

-- REPORTE 7: Reporte de alertas
-- Todas las alertas del sistema con información del usuario
SELECT
    a.id_alerta,
    a.mensaje,
    a.leido,
    a.fecha,
    ua.username,
    tu.nombre AS tipo_usuario
FROM alerta a
INNER JOIN user_account ua ON a.id_user_account = ua.id_user_account
INNER JOIN tipo_usuario tu ON ua.id_tipo_usuario = tu.id_tipo_usuario
ORDER BY a.fecha DESC;
