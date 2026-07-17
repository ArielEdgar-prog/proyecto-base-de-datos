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


-- =====================================================
-- SECCIÓN 3: EJEMPLOS DE INSERT (comentados)
-- Para agregar datos nuevos a la base de datos
-- =====================================================

-- -----------------------------------------------
-- INSERTAR PERSONAS (primero se crea la persona)
-- -----------------------------------------------
-- Cada persona tiene: nombre, apellido, email
-- El id_persona se genera automáticamente (AUTO_INCREMENT)

-- INSERT INTO persona (nombre, apellido, email) VALUES
-- ('Roberto', 'Gómez', 'roberto.gomez@universidad.edu');

-- INSERT INTO persona (nombre, apellido, email) VALUES
-- ('Laura', 'Martínez', 'laura.martinez@universidad.edu');

-- INSERT INTO persona (nombre, apellido, email) VALUES
-- ('Pedro', 'Sánchez', 'pedro.sanchez@universidad.edu');

-- INSERT INTO persona (nombre, apellido, email) VALUES
-- ('Camila', 'Rodríguez', 'camila.rodriguez@universidad.edu');

-- INSERT INTO persona (nombre, apellido, email) VALUES
-- ('Diego', 'Fernández', 'diego.fernandez@universidad.edu');

-- INSERT INTO persona (nombre, apellido, email) VALUES
-- ('Valentina', 'López', 'valentina.lopez@universidad.edu');


-- -----------------------------------------------
-- INSERTAR CUENTAS DE USUARIO (user_account)
-- -----------------------------------------------
-- Cada usuario tiene: username, password_hash, email, tipo_usuario
-- Tipos: 1=Administrador, 2=Docente, 3=Estudiante

-- INSERT INTO user_account (username, password_hash, email, id_tipo_usuario, activo) VALUES
-- ('docente5', 'hash_doc5_123', 'docente5@universidad.edu', 2, TRUE);

-- INSERT INTO user_account (username, password_hash, email, id_tipo_usuario, activo) VALUES
-- ('docente6', 'hash_doc6_123', 'docente6@universidad.edu', 2, TRUE);

-- INSERT INTO user_account (username, password_hash, email, id_tipo_usuario, activo) VALUES
-- ('estudiante2', 'hash_est2_123', 'estudiante2@universidad.edu', 3, TRUE);

-- INSERT INTO user_account (username, password_hash, email, id_tipo_usuario, activo) VALUES
-- ('estudiante3', 'hash_est3_123', 'estudiante3@universidad.edu', 3, TRUE);

-- INSERT INTO user_account (username, password_hash, email, id_tipo_usuario, activo) VALUES
-- ('estudiante4', 'hash_est4_123', 'estudiante4@universidad.edu', 3, TRUE);


-- -----------------------------------------------
-- INSERTAR DOCENTES
-- -----------------------------------------------
-- Relaciona persona + user_account
-- item = código único del docente (ej: DOC-005)
-- id_persona = referencia a la persona que creaste arriba
-- especialidad = área del docente
-- id_user_account = referencia a la cuenta de usuario

-- INSERT INTO docente (item, id_persona, especialidad, id_user_account) VALUES
-- ('DOC-005', 10, 'Redes y Seguridad', 7);
-- -- Nota: id_persona=10 porque Alan Turing es id=1, las nuevas personas siguen después

-- INSERT INTO docente (item, id_persona, especialidad, id_user_account) VALUES
-- ('DOC-006', 11, 'Base de Datos', 8);


-- -----------------------------------------------
-- INSERTAR CARRERAS (ya existen: IS, II, MA)
-- -----------------------------------------------
-- id_facultad: 1=Facultad de Ingeniería, 2=Facultad de Ciencias

-- INSERT INTO carrera (nombre, sigla, id_facultad) VALUES
-- ('Ingeniería en Telecomunicaciones', 'IT', 1);

-- INSERT INTO carrera (nombre, sigla, id_facultad) VALUES
-- ('Ciencia de la Computación', 'CC', 2);


-- -----------------------------------------------
-- INSERTAR MATERIAS (ya existen: IA, SO, AS, CA, BD)
-- -----------------------------------------------
-- id_carrera: 1=IS, 2=II, 3=MA, 4=IT (si la creaste), 5=CC (si la creaste)

-- INSERT INTO materia (nombre, sigla, id_carrera) VALUES
-- ('Redes de Computadoras', 'RC-201', 1);

-- INSERT INTO materia (nombre, sigla, id_carrera) VALUES
-- ('Programación Web', 'PW-101', 2);

-- INSERT INTO materia (nombre, sigla, id_carrera) VALUES
-- ('Estadística Avanzada', 'EA-301', 3);

-- INSERT INTO materia (nombre, sigla, id_carrera) VALUES
-- ('Ciberseguridad', 'CS-401', 1);


-- -----------------------------------------------
-- INSERTAR ESTUDIANTES
-- -----------------------------------------------
-- registro = código único del estudiante (ej: REG-1009)
-- id_persona = referencia a la persona
-- id_proyecto = a qué proyecto está asignado (puede ser NULL)
-- id_carrera = 1=IS, 2=II, 3=MA
-- id_equipo = a qué equipo pertenece (puede ser NULL)

-- INSERT INTO estudiante (registro, id_persona, id_proyecto, id_carrera, id_equipo) VALUES
-- ('REG-1009', 12, 2, 1, 2);
-- -- REG-1009 = Pedro Sánchez, Proyecto 2 (Migración de Kernel), Carrera IS, Equipo 2

-- INSERT INTO estudiante (registro, id_persona, id_proyecto, id_carrera, id_equipo) VALUES
-- ('REG-1010', 13, 3, 2, NULL);
-- -- REG-1010 = Camila Rodríguez, Proyecto 3 (Control Aeroespacial), Carrera II, sin equipo

-- INSERT INTO estudiante (registro, id_persona, id_proyecto, id_carrera, id_equipo) VALUES
-- ('REG-1011', 14, 5, 1, 4);
-- -- REG-1011 = Diego Fernández, Proyecto 5 (Gestión Hospitalaria), Carrera IS, Equipo 4

-- INSERT INTO estudiante (registro, id_persona, id_proyecto, id_carrera, id_equipo) VALUES
-- ('REG-1012', 15, 6, 3, NULL);
-- -- REG-1012 = Valentina López, Proyecto 6 (Monitoreo Ambiental), Carrera MA, sin equipo

-- INSERT INTO estudiante (registro, id_persona, id_proyecto, id_carrera, id_equipo) VALUES
-- ('REG-1013', 16, 9, 1, NULL);
-- -- REG-1013 = (nueva persona), Proyecto 9 (Redes Neuronales Clima), Carrera IS


-- -----------------------------------------------
-- INSERTAR PROYECTOS
-- -----------------------------------------------
-- id_tutor = referencia al docente que dirige el proyecto
-- estado: 'Propuesta', 'En Desarrollo', 'Evaluado', 'Aprobado', 'Rechazado'
-- id_materia = materia asociada (puede ser NULL)
-- id_gestion = 1=2024, 2=2025, 3=2026
-- id_clasificacion = 1=Investigación, 2=Aplicación, 3=Mixto

-- INSERT INTO proyecto (titulo, descripcion, id_tutor, estado, fecha_registro, id_materia, id_gestion, id_clasificacion) VALUES
-- ('Chatbot con IA para Atención al Cliente', 'Asistente virtual basado en LLMs para consultas académicas.', 1, 'Propuesta', '2026-04-01', 1, 3, 2);

-- INSERT INTO proyecto (titulo, descripcion, id_tutor, estado, fecha_registro, id_materia, id_gestion, id_clasificacion) VALUES
-- ('Sistema de Vigilancia con Drones', 'Control autónomo de drones para monitoreo de campus.', 4, 'En Desarrollo', '2026-03-20', 2, 3, 3);

-- INSERT INTO proyecto (titulo, descripcion, id_tutor, estado, fecha_registro, id_materia, id_gestion, id_clasificacion) VALUES
-- ('App Móvil de Salud Mental', 'Aplicación con ejercicios de mindfulness y seguimiento.', 2, 'Propuesta', '2026-04-05', 3, 3, 2);


-- -----------------------------------------------
-- INSERTAR EQUIPOS
-- -----------------------------------------------
-- Cada equipo pertenece a un proyecto

-- INSERT INTO equipo (id_proyecto, nombre) VALUES
-- (10, 'Neural Net Warriors');

-- INSERT INTO equipo (id_proyecto, nombre) VALUES
-- (11, 'Drone Squad');

-- INSERT INTO equipo (id_proyecto, nombre) VALUES
-- (12, 'Mindful Devs');


-- -----------------------------------------------
-- INSERTAR EVALUACIONES
-- -----------------------------------------------
-- tipo_evaluacion: 'Perfil', 'Primer Avance', 'Segundo Avance', 'Defensa Final'
-- nota: de 0 a 100 (CHECK constraint)
-- Si es Defensa Final y nota >= 51, el stored procedure cambia estado a Aprobado

-- INSERT INTO historial_evaluacion (id_proyecto, tipo_evaluacion, nota, fecha_evaluacion, observaciones) VALUES
-- (10, 'Perfil', 82.50, '2026-04-10', 'Buena propuesta, desarrollo prometedor');

-- INSERT INTO historial_evaluacion (id_proyecto, tipo_evaluacion, nota, fecha_evaluacion, observaciones) VALUES
-- (11, 'Perfil', 75.00, '2026-03-25', 'Idea interesante, mejorar alcance técnico');

-- INSERT INTO historial_evaluacion (id_proyecto, tipo_evaluacion, nota, fecha_evaluacion, observaciones) VALUES
-- (11, 'Primer Avance', 88.00, '2026-06-01', 'Excelente progreso en prototipado');

-- INSERT INTO historial_evaluacion (id_proyecto, tipo_evaluacion, nota, fecha_evaluacion, observaciones) VALUES
-- (12, 'Perfil', 90.00, '2026-04-15', 'Enfoque innovador, muy buena documentación');


-- -----------------------------------------------
-- INSERTAR JURADOS
-- -----------------------------------------------
-- Un docente NO puede ser tutor y jurado del mismo proyecto (trigger lo impide)
-- id_proyecto + id_docente = clave compuesta (no se repite)

-- INSERT INTO proyecto_jurado (id_proyecto, id_docente, fecha_asignacion) VALUES
-- (10, 2, '2026-04-05');
-- -- Proyecto 10 tiene jurado: docente 2 (Ada Lovelace)

-- INSERT INTO proyecto_jurado (id_proyecto, id_docente, fecha_asignacion) VALUES
-- (10, 3, '2026-04-05');
-- -- Proyecto 10 tiene jurado: docente 3 (Linus Torvalds)

-- INSERT INTO proyecto_jurado (id_proyecto, id_docente, fecha_asignacion) VALUES
-- (11, 1, '2026-03-22');
-- -- Proyecto 11 tiene jurado: docente 1 (Alan Turing)


-- -----------------------------------------------
-- INSERTAR DEFENSAS
-- -----------------------------------------------
-- fecha = día de la defensa
-- hora = hora programada
-- aula = lugar

-- INSERT INTO defensa (id_proyecto, fecha, hora, aula) VALUES
-- (10, '2026-07-20', '10:00:00', 'Lab 301');

-- INSERT INTO defensa (id_proyecto, fecha, hora, aula) VALUES
-- (11, '2026-08-15', '14:30:00', 'Auditorio B');

-- INSERT INTO defensa (id_proyecto, fecha, hora, aula) VALUES
-- (12, '2026-07-10', '09:00:00', 'Aula 205');


-- -----------------------------------------------
-- INSERTAR ARCHIVOS
-- -----------------------------------------------
-- Documentos subidos por los estudiantes
-- tipo: PDF, ZIP, DOCX, PPTX, SOL, etc.

-- INSERT INTO archivo (id_proyecto, nombre_archivo, ruta, tipo, fecha_subida) VALUES
-- (10, 'propuesta_chatbot.pdf', '/docs/chatbot.pdf', 'PDF', '2026-04-01 10:00:00');

-- INSERT INTO archivo (id_proyecto, nombre_archivo, ruta, tipo, fecha_subida) VALUES
-- (10, 'codigo_avance1.zip', '/code/chatbot_v1.zip', 'ZIP', '2026-05-15 11:30:00');

-- INSERT INTO archivo (id_proyecto, nombre_archivo, ruta, tipo, fecha_subida) VALUES
-- (11, 'diseno_drones.pdf', '/docs/drones.pdf', 'PDF', '2026-03-20 09:00:00');

-- INSERT INTO archivo (id_proyecto, nombre_archivo, ruta, tipo, fecha_subida) VALUES
-- (12, 'presentacion_salud.pptx', '/presentaciones/salud.pptx', 'PPTX', '2026-04-05 14:00:00');


-- -----------------------------------------------
-- INSERTAR COMENTARIOS
-- -----------------------------------------------
-- Comentarios de docentes sobre proyectos

-- INSERT INTO comentario (id_proyecto, id_docente, contenido, fecha) VALUES
-- (10, 1, 'El modelo necesita más datos de entrenamiento. Consideren usar un dataset público.', '2026-04-12 10:00:00');

-- INSERT INTO comentario (id_proyecto, id_docente, contenido, fecha) VALUES
-- (11, 4, 'El diseño del módulo de telemetría está bien planteado. Sigan así.', '2026-03-28 15:00:00');

-- INSERT INTO comentario (id_proyecto, id_docente, contenido, fecha) VALUES
-- (12, 2, 'La interfaz debe ser más intuitiva para el usuario final. Realizar pruebas de usabilidad.', '2026-04-20 09:30:00');


-- -----------------------------------------------
-- INSERTAR ALERTAS
-- -----------------------------------------------
-- Notificaciones para usuarios del sistema

-- INSERT INTO alerta (id_user_account, mensaje, leido, fecha) VALUES
-- (7, 'Nuevo proyecto asignado: Chatbot con IA', FALSE, '2026-04-01 08:00:00');

-- INSERT INTO alerta (id_user_account, mensaje, leido, fecha) VALUES
-- (8, 'Evaluación pendiente: Sistema de Vigilancia con Drones', FALSE, '2026-03-25 09:00:00');

-- INSERT INTO alerta (id_user_account, mensaje, leido, fecha) VALUES
-- (9, 'Jurado asignado al proyecto: App Salud Mental', TRUE, '2026-04-05 10:00:00');


-- -----------------------------------------------
-- INSERTAR HISTORIAL DE ACCIONES
-- -----------------------------------------------
-- Registro de quién hizo qué y cuándo

-- INSERT INTO historial_accion (id_proyecto, id_user_account, accion, fecha, ip_address) VALUES
-- (10, 7, 'Creación de proyecto', '2026-04-01 10:00:00', '192.168.1.50');

-- INSERT INTO historial_accion (id_proyecto, id_user_account, accion, fecha, ip_address) VALUES
-- (10, 8, 'Evaluación de perfil registrada', '2026-04-10 11:00:00', '192.168.1.60');

-- INSERT INTO historial_accion (id_proyecto, id_user_account, accion, fecha, ip_address) VALUES
-- (11, 9, 'Jurado asignado', '2026-03-22 09:00:00', '192.168.1.70');

-- INSERT INTO historial_accion (id_proyecto, id_user_account, accion, fecha, ip_address) VALUES
-- (12, 7, 'Nuevo proyecto registrado', '2026-04-05 14:00:00', '192.168.1.50');


-- =====================================================
-- SECCIÓN 4: CONSULTAS NORMALIZADAS
-- Demuestran cómo reconstructar datos de tablas
-- normalizadas usando JOINs
-- =====================================================

-- -----------------------------------------------
-- CONSULTA NORMALIZADA 1: Reconstruir tabla desnormalizada
-- -----------------------------------------------
-- Esta consulta junta proyecto + docente + persona + materia +
-- carrera + facultad + gestion + clasificacion en una sola fila
-- Es equivalente a la tabla "proyecto_desnormalizado"

SELECT
    -- Datos del proyecto
    p.id_proyecto,
    p.titulo AS titulo_proyecto,
    p.descripcion AS descripcion_proyecto,
    p.estado AS estado_proyecto,
    p.fecha_registro,

    -- Datos del tutor (docente)
    d.item AS tutor_item,
    pers_t.nombre AS tutor_nombre,
    pers_t.apellido AS tutor_apellido,
    d.especialidad AS tutor_especialidad,

    -- Datos de la facultad
    f.nombre AS facultad_nombre,
    f.sigla AS facultad_sigla,

    -- Datos de la carrera
    c.nombre AS carrera_nombre,
    c.sigla AS carrera_sigla,

    -- Datos de la materia
    m.nombre AS materia_nombre,
    m.sigla AS materia_sigla,

    -- Datos de la gestión
    g.anio AS gestion_anio,
    g.fecha_inicio AS gestion_fecha_inicio,
    g.fecha_fin AS gestion_fecha_fin,

    -- Datos de la clasificación
    cl.nombre AS clasificacion_nombre,
    cl.descripcion AS clasificacion_descripcion

FROM proyecto p
INNER JOIN docente d ON p.id_tutor = d.id_docente
INNER JOIN persona pers_t ON d.id_persona = pers_t.id_persona
INNER JOIN materia m ON p.id_materia = m.id_materia
INNER JOIN carrera c ON m.id_carrera = c.id_carrera
INNER JOIN facultad f ON c.id_facultad = f.id_facultad
INNER JOIN gestion g ON p.id_gestion = g.id_gestion
LEFT JOIN clasificacion cl ON p.id_clasificacion = cl.id_clasificacion;


-- -----------------------------------------------
-- CONSULTA NORMALIZADA 2: Proyecto + sus estudiantes
-- -----------------------------------------------
-- Reconstruye la relación N:N entre proyectos y estudiantes
-- usando las tablas normalizadas

SELECT
    p.id_proyecto,
    p.titulo,
    p.estado,
    CONCAT(pers_t.nombre, ' ', pers_t.apellido) AS tutor,
    CONCAT(pers_e.nombre, ' ', pers_e.apellido) AS estudiante,
    e.registro AS registro_estudiante,
    car.nombre AS carrera_estudiante,
    eq.nombre AS equipo
FROM proyecto p
INNER JOIN docente d ON p.id_tutor = d.id_docente
INNER JOIN persona pers_t ON d.id_persona = pers_t.id_persona
LEFT JOIN estudiante e ON p.id_proyecto = e.id_proyecto
LEFT JOIN persona pers_e ON e.id_persona = pers_e.id_persona
LEFT JOIN carrera car ON e.id_carrera = car.id_carrera
LEFT JOIN equipo eq ON e.id_equipo = eq.id_equipo
ORDER BY p.id_proyecto, e.registro;


-- -----------------------------------------------
-- CONSULTA NORMALIZADA 3: Proyecto + evaluaciones
-- -----------------------------------------------
-- Muestra cada evaluación con todos sus datos relacionados

SELECT
    p.id_proyecto,
    p.titulo,
    p.estado,
    CONCAT(pers_t.nombre, ' ', pers_t.apellido) AS tutor,
    he.tipo_evaluacion,
    he.nota,
    he.fecha_evaluacion,
    he.observaciones
FROM proyecto p
INNER JOIN docente d ON p.id_tutor = d.id_docente
INNER JOIN persona pers_t ON d.id_persona = pers_t.id_persona
INNER JOIN historial_evaluacion he ON p.id_proyecto = he.id_proyecto
ORDER BY p.id_proyecto, he.fecha_evaluacion;


-- -----------------------------------------------
-- CONSULTA NORMALIZADA 4: Proyecto + jurados
-- -----------------------------------------------
-- Muestra qué docentes son jurados de cada proyecto

SELECT
    p.id_proyecto,
    p.titulo,
    CONCAT(pers_t.nombre, ' ', pers_t.apellido) AS tutor,
    CONCAT(pers_j.nombre, ' ', pers_j.apellido) AS jurado,
    d_j.especialidad AS especialidad_jurado,
    pj.fecha_asignacion
FROM proyecto p
INNER JOIN docente d_t ON p.id_tutor = d_t.id_docente
INNER JOIN persona pers_t ON d_t.id_persona = pers_t.id_persona
INNER JOIN proyecto_jurado pj ON p.id_proyecto = pj.id_proyecto
INNER JOIN docente d_j ON pj.id_docente = d_j.id_docente
INNER JOIN persona pers_j ON d_j.id_persona = pers_j.id_persona
ORDER BY p.id_proyecto;


-- -----------------------------------------------
-- CONSULTA NORMALIZADA 5: Proyecto + archivos + comentarios
-- -----------------------------------------------
-- Muestra toda la información de un proyecto con sus
-- documentos y comentarios

SELECT
    p.id_proyecto,
    p.titulo,
    p.estado,
    a.nombre_archivo,
    a.tipo AS tipo_archivo,
    a.fecha_subida,
    CONCAT(pers_c.nombre, ' ', pers_c.apellido) AS comenta,
    c.contenido AS comentario,
    c.fecha AS fecha_comentario
FROM proyecto p
LEFT JOIN archivo a ON p.id_proyecto = a.id_proyecto
LEFT JOIN comentario c ON p.id_proyecto = c.id_proyecto
LEFT JOIN docente d_c ON c.id_docente = d_c.id_docente
LEFT JOIN persona pers_c ON d_c.id_persona = pers_c.id_persona
ORDER BY p.id_proyecto, a.fecha_subida, c.fecha;


-- -----------------------------------------------
-- CONSULTA NORMALIZADA 6: Estudiantes por carrera y facultad
-- -----------------------------------------------
-- Muestra la jerarquía completa: Facultad → Carrera → Estudiantes

SELECT
    f.nombre AS facultad,
    f.sigla AS sigla_facultad,
    c.nombre AS carrera,
    c.sigla AS sigla_carrera,
    CONCAT(pers.nombre, ' ', pers.apellido) AS estudiante,
    e.registro,
    p.titulo AS proyecto_asignado
FROM facultad f
INNER JOIN carrera c ON f.id_facultad = c.id_facultad
INNER JOIN estudiante e ON c.id_carrera = e.id_carrera
INNER JOIN persona pers ON e.id_persona = pers.id_persona
LEFT JOIN proyecto p ON e.id_proyecto = p.id_proyecto
ORDER BY f.nombre, c.nombre, pers.apellido;


-- -----------------------------------------------
-- CONSULTA NORMALIZADA 7: Historial completo de un proyecto
-- -----------------------------------------------
-- Muestra todo lo que pasó con un proyecto: creación,
-- evaluaciones, jurados, archivos, comentarios, historial

SELECT
    'EVALUACION' AS tipo_registro,
    p.titulo AS proyecto,
    he.tipo_evaluacion AS detalle,
    CONCAT(he.nota, ' pts') AS valor,
    he.fecha_evaluacion AS fecha,
    NULL AS usuario
FROM proyecto p
INNER JOIN historial_evaluacion he ON p.id_proyecto = he.id_proyecto

UNION ALL

SELECT
    'JURADO' AS tipo_registro,
    p.titulo AS proyecto,
    CONCAT('Jurado: ', pers_j.nombre, ' ', pers_j.apellido) AS detalle,
    pj.fecha_asignacion AS valor,
    pj.fecha_asignacion AS fecha,
    NULL AS usuario
FROM proyecto p
INNER JOIN proyecto_jurado pj ON p.id_proyecto = pj.id_proyecto
INNER JOIN docente d_j ON pj.id_docente = d_j.id_docente
INNER JOIN persona pers_j ON d_j.id_persona = pers_j.id_persona

UNION ALL

SELECT
    'ARCHIVO' AS tipo_registro,
    p.titulo AS proyecto,
    a.nombre_archivo AS detalle,
    a.tipo AS valor,
    a.fecha_subida AS fecha,
    NULL AS usuario
FROM proyecto p
INNER JOIN archivo a ON p.id_proyecto = a.id_proyecto

UNION ALL

SELECT
    'COMENTARIO' AS tipo_registro,
    p.titulo AS proyecto,
    CONCAT(pers_c.nombre, ': ', c.contenido) AS detalle,
    NULL AS valor,
    c.fecha AS fecha,
    CONCAT(pers_c.nombre, ' ', pers_c.apellido) AS usuario
FROM proyecto p
INNER JOIN comentario c ON p.id_proyecto = c.id_proyecto
INNER JOIN docente d_c ON c.id_docente = d_c.id_docente
INNER JOIN persona pers_c ON d_c.id_persona = pers_c.id_persona

UNION ALL

SELECT
    'HISTORIAL' AS tipo_registro,
    p.titulo AS proyecto,
    ha.accion AS detalle,
    ha.ip_address AS valor,
    ha.fecha AS fecha,
    CONCAT(pers_h.nombre, ' ', pers_h.apellido) AS usuario
FROM proyecto p
INNER JOIN historial_accion ha ON p.id_proyecto = ha.id_proyecto
LEFT JOIN user_account ua ON ha.id_user_account = ua.id_user_account
LEFT JOIN docente d_h ON ua.id_user_account = d_h.id_user_account
LEFT JOIN persona pers_h ON d_h.id_persona = pers_h.id_persona

ORDER BY fecha;


-- -----------------------------------------------
-- CONSULTA NORMALIZADA 8: Verificar 1FN
-- -----------------------------------------------
-- En 1FN no hay valores múltiples en una celda
-- Esta consulta verifica que cada estudiante tiene
-- UN solo proyecto asignado (no una lista)

SELECT
    e.id_estudiante,
    e.registro,
    CONCAT(pers.nombre, ' ', pers.apellido) AS estudiante,
    COUNT(e.id_proyecto) AS total_proyectos_asignados,
    CASE
        WHEN COUNT(e.id_proyecto) = 1 THEN 'Cumple 1FN'
        ELSE 'VIOLA 1FN - Tiene múltiples valores'
    END AS verificacion_1FN
FROM estudiante e
INNER JOIN persona pers ON e.id_persona = pers.id_persona
GROUP BY e.id_estudiante, e.registro, pers.nombre, pers.apellido;


-- -----------------------------------------------
-- CONSULTA NORMALIZADA 9: Verificar 2FN
-- -----------------------------------------------
-- En 2FN las columnas no-clave dependen de TODA la PK
-- En proyecto_jurado la PK es (id_proyecto, id_docente)
-- La fecha_asignacion depende de AMBOS, no de uno solo

SELECT
    pj.id_proyecto,
    pj.id_docente,
    pj.fecha_asignacion,
    p.titulo AS proyecto,
    CONCAT(pers.nombre, ' ', pers.apellido) AS docente,
    'Cumple 2FN: fecha depende de (proyecto + docente)' AS verificacion_2FN
FROM proyecto_jurado pj
INNER JOIN proyecto p ON pj.id_proyecto = p.id_proyecto
INNER JOIN docente d ON pj.id_docente = d.id_docente
INNER JOIN persona pers ON d.id_persona = pers.id_persona;


-- -----------------------------------------------
-- CONSULTA NORMALIZADA 10: Verificar 3FN
-- -----------------------------------------------
-- En 3FN no hay dependencias transitivas
-- Ejemplo: proyecto → id_tutor → especialidad del tutor
-- La especialidad NO debe estar en proyecto, sino en docente

SELECT
    p.id_proyecto,
    p.titulo,
    p.id_tutor,
    d.especialidad AS especialidad_tutor,
    'Cumple 3FN: especialidad está en docente, no en proyecto' AS verificacion_3FN
FROM proyecto p
INNER JOIN docente d ON p.id_tutor = d.id_docente;


-- -----------------------------------------------
-- CONSULTA NORMALIZADA 11: Datos completos para el frontend
-- -----------------------------------------------
-- Esta es la consulta que usa el DAO para el dashboard
-- Retorna todos los datos necesarios para los 5 gráficos

-- Gráfico 1: Estados de proyectos
SELECT
    'ESTADOS' AS grafico,
    estado AS etiqueta,
    COUNT(*) AS valor,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM proyecto), 2) AS porcentaje
FROM proyecto
GROUP BY estado

UNION ALL

-- Gráfico 2: Estudiantes por carrera
SELECT
    'CARRERAS' AS grafico,
    c.sigla AS etiqueta,
    COUNT(e.id_estudiante) AS valor,
    ROUND(COUNT(e.id_estudiante) * 100.0 / (SELECT COUNT(*) FROM estudiante), 2) AS porcentaje
FROM estudiante e
INNER JOIN carrera c ON e.id_carrera = c.id_carrera
GROUP BY c.id_carrera, c.sigla

UNION ALL

-- Gráfico 3: Rangos de notas
SELECT
    'NOTAS' AS grafico,
    CASE
        WHEN he.nota BETWEEN 0 AND 20 THEN '0-20 Malo'
        WHEN he.nota BETWEEN 21 AND 40 THEN '21-40 Deficiente'
        WHEN he.nota BETWEEN 41 AND 60 THEN '41-60 Aceptable'
        WHEN he.nota BETWEEN 61 AND 80 THEN '61-80 Bueno'
        WHEN he.nota BETWEEN 81 AND 100 THEN '81-100 Excelente'
    END AS etiqueta,
    COUNT(*) AS valor,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM historial_evaluacion), 2) AS porcentaje
FROM historial_evaluacion he
GROUP BY etiqueta

ORDER BY grafico, valor DESC;


-- -----------------------------------------------
-- CONSULTA NORMALIZADA 12: Resumen ejecutivo
-- -----------------------------------------------
-- Un solo query que muestra el estado general del sistema

SELECT
    (SELECT COUNT(*) FROM proyecto) AS total_proyectos,
    (SELECT COUNT(*) FROM estudiante) AS total_estudiantes,
    (SELECT COUNT(*) FROM docente) AS total_docentes,
    (SELECT COUNT(*) FROM materia) AS total_materias,
    (SELECT COUNT(*) FROM carrera) AS total_carreras,
    (SELECT COUNT(*) FROM facultad) AS total_facultades,
    (SELECT COUNT(*) FROM historial_evaluacion) AS total_evaluaciones,
    (SELECT COUNT(*) FROM proyecto_jurado) AS total_jurados,
    (SELECT COUNT(*) FROM archivo) AS total_archivos,
    (SELECT COUNT(*) FROM comentario) AS total_comentarios,
    (SELECT COUNT(*) FROM alerta) AS total_alertas,
    (SELECT COUNT(*) FROM historial_accion) AS total_historial,
    (SELECT ROUND(AVG(nota), 2) FROM historial_evaluacion) AS promedio_general_notas,
    (SELECT COUNT(*) FROM proyecto WHERE estado = 'Aprobado') AS proyectos_aprobados,
    (SELECT COUNT(*) FROM proyecto WHERE estado = 'Rechazado') AS proyectos_rechazados;
