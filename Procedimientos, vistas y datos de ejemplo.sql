USE control_proyectos_academicos_v2;


DROP PROCEDURE IF EXISTS sp_registrar_evaluacion;
DROP TRIGGER IF EXISTS trg_evitar_tutor_jurado;
DROP VIEW IF EXISTS vw_reporte_proyectos;


INSERT INTO tipo_usuario (nombre) VALUES
('Administrador'),
('Docente'),
('Estudiante');

INSERT INTO facultad (nombre, sigla) VALUES
('Facultad de Ingeniería', 'FI'),
('Facultad de Ciencias', 'FC');

INSERT INTO clasificacion (nombre, descripcion) VALUES
('Investigación', 'Proyecto con enfoque en investigación científica'),
('Aplicación', 'Proyecto con enfoque práctico y desarrollo de software'),
('Mixto', 'Combina investigación y aplicación práctica');

INSERT INTO gestion (anio, fecha_inicio, fecha_fin, activo) VALUES
(2024, '2024-02-01', '2024-12-31', FALSE),
(2025, '2025-02-01', '2025-12-31', FALSE),
(2026, '2026-02-01', '2026-12-31', TRUE);

INSERT INTO configuracion (clave, valor, descripcion) VALUES
('semestre_actual', '2026-1', 'Semestre en curso'),
('max_jurados_por_proyecto', '3', 'Número máximo de jurados por proyecto'),
('notificacion_email', 'TRUE', 'Enviar notificaciones por email');


INSERT INTO carrera (nombre, sigla, id_facultad) VALUES
('Ingeniería de Sistemas', 'IS', 1),
('Ingeniería Informática', 'II', 1),
('Matemática Aplicada', 'MA', 2);

INSERT INTO user_account (username, password_hash, email, id_tipo_usuario, activo) VALUES
('admin', 'hash_admin_123', 'admin@universidad.edu', 1, TRUE),
('docente1', 'hash_doc1_123', 'docente1@universidad.edu', 2, TRUE),
('docente2', 'hash_doc2_123', 'docente2@universidad.edu', 2, TRUE),
('docente3', 'hash_doc3_123', 'docente3@universidad.edu', 2, TRUE),
('docente4', 'hash_doc4_123', 'docente4@universidad.edu', 2, TRUE),
('estudiante1', 'hash_est1_123', 'estudiante1@universidad.edu', 3, TRUE);

-- =============================================
-- TABLAS NIVEL 3
-- =============================================

INSERT INTO materia (nombre, sigla, id_carrera) VALUES
('Inteligencia Artificial', 'IA-101', 1),
('Sistemas Operativos', 'SO-201', 1),
('Arquitectura de Software', 'AS-301', 2),
('Cálculo Avanzado', 'CA-101', 3),
('Base de Datos I', 'BD-101', 1);

INSERT INTO persona (nombre, apellido, email) VALUES
('Alan', 'Turing', 'alan.tu+ring@universidad.edu'),
('Ada', 'Lovelace', 'ada.lovelace@universidad.edu'),
('Linus', 'Torvalds', 'linus.torvalds@universidad.edu'),
('Margaret', 'Hamilton', 'margaret.hamilton@universidad.edu'),
('Juan', 'Pérez', 'juan@universidad.edu'),
('María', 'Gómez', 'maria@universidad.edu'),
('Carlos', 'López', 'carlos@universidad.edu'),
('Ana', 'Rojas', 'ana@universidad.edu'),
('Luis', 'Fernández', 'luis@universidad.edu');

INSERT INTO alerta (id_user_account, mensaje, leido, fecha) VALUES
(1, 'Nuevo proyecto registrado en el sistema', FALSE, '2026-03-10 08:00:00'),
(2, 'Evaluación pendiente: Proyecto "Sistema de Reconocimiento Facial"', FALSE, '2026-03-11 09:30:00'),
(3, 'Jurado asignado al proyecto "Migración de Kernel a Rust"', TRUE, '2026-03-12 10:00:00'),
(6, 'Su proyecto ha sido evaluado. Revise los resultados.', TRUE, '2026-03-13 14:00:00');

-- =============================================
-- TABLAS NIVEL 4
-- =============================================

INSERT INTO docente (item, id_persona, especialidad, id_user_account) VALUES
('DOC-001', 1, 'Inteligencia Artificial', 2),
('DOC-002', 2, 'Ingeniería de Software', 3),
('DOC-003', 3, 'Sistemas Operativos', 4),
('DOC-004', 4, 'Arquitectura de Sistemas', 5);

-- =============================================
-- TABLAS NIVEL 5
-- =============================================

INSERT INTO proyecto (titulo, descripcion, id_tutor, estado, fecha_registro, id_materia, id_gestion, id_clasificacion) VALUES
('Sistema de Reconocimiento Facial', 'Uso de redes neuronales para control de asistencia.', 1, 'En Desarrollo', '2026-02-15', 1, 3, 2),
('Migración de Kernel a Rust', 'Análisis de seguridad en memoria.', 3, 'Propuesta', '2026-03-01', 2, 3, 1),
('Control de Navegación Aeroespacial', 'Módulo de telemetría en tiempo real.', 4, 'Evaluado', '2023-05-10', 3, 1, 3),
('Plataforma E-Learning con IA', 'Tutor inteligente basado en LLMs.', 1, 'Aprobado', '2025-03-20', 1, 2, 2),
('Sistema de Gestión Hospitalaria', 'Control de pacientes y turnos médicos.', 2, 'En Desarrollo', '2026-01-10', 3, 3, 2),
('App de Monitoreo Ambiental', 'Sensores IoT para calidad del aire.', 3, 'Rechazado', '2025-08-15', 2, 2, 1),
('Blockchain para Diplomas', 'Emisión de títulos digitales verificables.', 4, 'Aprobado', '2025-04-01', 4, 2, 1),
('Juego Educativo de Programación', 'Gamificación para aprender algoritmos.', 1, 'Evaluado', '2024-09-10', 5, 1, 2),
('Redes Neuronales para Clima', 'Predicción meteorológica con deep learning.', 2, 'Propuesta', '2026-03-05', 1, 3, 1),
('Sistema de Seguridad Biométrica', 'Reconocimiento de voz y huella.', 3, 'En Desarrollo', '2026-02-20', 2, 3, 2);

INSERT INTO equipo (id_proyecto, nombre) VALUES
(1, 'Los Algoritmos'),
(2, 'Base Warriors'),
(4, 'Full Stack Team'),
(5, 'MedTech Solutions'),
(7, 'BlockDev');

-- =============================================
-- TABLAS NIVEL 6
-- =============================================

INSERT INTO estudiante (registro, id_persona, id_proyecto, id_carrera, id_equipo) VALUES
('REG-1001', 5, 1, 1, 1),
('REG-1002', 6, 1, 1, 1),
('REG-1003', 7, 2, 1, 2),
('REG-1004', 8, 4, 2, 3),
('REG-1005', 9, 5, 1, 4),
('REG-1006', 5, 7, 2, 5),
('REG-1007', 6, 8, 1, NULL),
('REG-1008', 7, 10, 1, NULL);

INSERT INTO defensa (id_proyecto, fecha, hora, aula) VALUES
(1, '2026-06-15', '09:00:00', 'Aula 301'),
(4, '2025-12-10', '14:00:00', 'Auditorio A'),
(7, '2025-11-20', '10:30:00', 'Lab 202');

INSERT INTO historial_evaluacion (id_proyecto, tipo_evaluacion, nota, fecha_evaluacion, observaciones) VALUES
(1, 'Perfil', 85.00, '2026-02-20', 'Buen planteamiento del problema'),
(1, 'Primer Avance', 78.50, '2026-03-15', 'Avance aceptable en implementación'),
(4, 'Perfil', 92.00, '2025-04-01', 'Excelente documentación'),
(4, 'Primer Avance', 88.00, '2025-06-15', 'Buen progreso'),
(4, 'Defensa Final', 95.00, '2025-12-10', 'Proyecto aprobado con distinción'),
(5, 'Perfil', 70.00, '2026-01-20', 'Propuesta viable, mejorar alcance'),
(8, 'Defensa Final', 45.00, '2024-12-15', 'No alcanzó el mínimo requerido'),
(10, 'Perfil', 80.00, '2026-03-10', 'Interesante enfoque de seguridad');

INSERT INTO archivo (id_proyecto, nombre_archivo, ruta, tipo, fecha_subida) VALUES
(1, 'propuesta_reconocimiento.pdf', '/docs/propuesta1.pdf', 'PDF', '2026-02-15 10:00:00'),
(1, 'avance1_codigo.zip', '/code/avance1.zip', 'ZIP', '2026-03-15 11:30:00'),
(4, 'documentacion_elearning.pdf', '/docs/elearning.pdf', 'PDF', '2025-03-20 09:00:00'),
(4, 'presentacion_defensa.pptx', '/presentaciones/defensa.pptx', 'PPTX', '2025-12-10 08:00:00'),
(7, 'smart_contract.sol', '/code/diplomas.sol', 'SOL', '2025-04-01 14:00:00');

INSERT INTO comentario (id_proyecto, id_docente, contenido, fecha) VALUES
(1, 1, 'El modelo de redes neuronales necesita más datos de entrenamiento.', '2026-03-16 10:00:00'),
(1, 3, 'Consideren usar un dataset público para las pruebas.', '2026-03-17 11:00:00'),
(4, 2, 'Excelente integración del módulo de IA. Continúen así.', '2025-06-16 09:00:00'),
(5, 2, 'La interfaz de usuario debe ser más intuitiva para el personal médico.', '2026-01-25 14:00:00'),
(7, 4, 'El smart contract está bien diseñado pero falta testing de seguridad.', '2025-04-15 10:30:00'),
(10, 3, 'La autenticación biométrica requiere más pruebas con muestras variadas.', '2026-03-12 16:00:00');

-- =============================================
-- TABLAS NIVEL 7
-- =============================================

INSERT INTO proyecto_jurado (id_proyecto, id_docente, fecha_asignacion) VALUES
(1, 2, '2026-03-01'),
(1, 3, '2026-03-01'),
(4, 3, '2025-10-01'),
(4, 4, '2025-10-01'),
(5, 1, '2026-02-15'),
(8, 4, '2024-10-01');

INSERT INTO auditoria (id_user_account, tabla_afectada, id_registro, accion, fecha, detalle) VALUES
(1, 'proyecto', 1, 'INSERT', '2026-02-15 10:00:00', 'Creación del proyecto Reconocimiento Facial'),
(2, 'historial_evaluacion', 1, 'INSERT', '2026-02-20 11:00:00', 'Registro de evaluación de perfil'),
(1, 'proyecto', 4, 'UPDATE', '2025-12-10 15:00:00', 'Cambio de estado a Aprobado'),
(3, 'proyecto_jurado', 1, 'INSERT', '2026-03-01 09:00:00', 'Asignación de jurado al proyecto 1'),
(2, 'historial_evaluacion', 5, 'INSERT', '2025-12-10 16:00:00', 'Registro de defensa final aprobada');

INSERT INTO historial_accion (id_proyecto, id_user_account, accion, fecha, ip_address) VALUES
(1, 1, 'Creación de proyecto', '2026-02-15 10:00:00', '192.168.1.10'),
(1, 2, 'Evaluación de perfil registrada', '2026-02-20 11:00:00', '192.168.1.20'),
(4, 1, 'Proyecto marcado como Aprobado', '2025-12-10 15:00:00', '192.168.1.10'),
(5, 2, 'Comentario agregado al proyecto', '2026-01-25 14:00:00', '192.168.1.20'),
(7, 4, 'Jurado asignado', '2025-04-15 10:30:00', '192.168.1.40'),
(10, 3, 'Nuevo proyecto registrado', '2026-03-05 09:00:00', '192.168.1.30');

-- =============================================
-- VISTA
-- =============================================

CREATE OR REPLACE VIEW vw_reporte_proyectos AS
SELECT
    p.id_proyecto,
    p.titulo,
    g.anio AS gestion,
    CASE
        WHEN YEAR(p.fecha_registro) = YEAR(CURDATE()) THEN 'Gestión Actual'
        ELSE 'Gestión Pasada'
    END AS periodo,
    CONCAT(pers.nombre, ' ', pers.apellido) AS tutor_principal,
    t.especialidad AS tutor_especialidad,
    m.nombre AS materia,
    c.nombre AS clasificacion,
    cr.nombre AS carrera,
    (SELECT COUNT(*) FROM estudiante e WHERE e.id_proyecto = p.id_proyecto) AS num_estudiantes,
    COALESCE(AVG(he.nota), 0.00) AS promedio_notas,
    p.estado
FROM proyecto p
INNER JOIN docente t ON p.id_tutor = t.id_docente
INNER JOIN persona pers ON t.id_persona = pers.id_persona
INNER JOIN gestion g ON p.id_gestion = g.id_gestion
LEFT JOIN materia m ON p.id_materia = m.id_materia
LEFT JOIN clasificacion c ON p.id_clasificacion = c.id_clasificacion
LEFT JOIN carrera cr ON m.id_carrera = cr.id_carrera
LEFT JOIN historial_evaluacion he ON p.id_proyecto = he.id_proyecto
GROUP BY p.id_proyecto, p.titulo, g.anio, p.fecha_registro, pers.nombre, pers.apellido, t.especialidad, m.nombre, c.nombre, cr.nombre, p.estado;

-- =============================================
-- TRIGGER
-- =============================================

DELIMITER //

CREATE TRIGGER trg_evitar_tutor_jurado
BEFORE INSERT ON proyecto_jurado
FOR EACH ROW
BEGIN
    IF NEW.id_docente = (SELECT id_tutor FROM proyecto WHERE id_proyecto = NEW.id_proyecto) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error de Auditoría: Un docente no puede ser tutor y jurado del mismo proyecto.';
    END IF;
END //

-- =============================================
-- PROCEDIMIENTO
-- =============================================

CREATE PROCEDURE sp_registrar_evaluacion(
    IN p_id_proyecto INT,
    IN p_tipo_evaluacion VARCHAR(20),
    IN p_nota DECIMAL(5,2),
    IN p_observaciones TEXT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    INSERT INTO historial_evaluacion (id_proyecto, tipo_evaluacion, nota, fecha_evaluacion, observaciones)
    VALUES (p_id_proyecto, p_tipo_evaluacion, p_nota, CURDATE(), p_observaciones);

    IF p_tipo_evaluacion = 'Defensa Final' THEN
        IF p_nota >= 51.00 THEN
            UPDATE proyecto SET estado = 'Aprobado' WHERE id_proyecto = p_id_proyecto;
        ELSE
            UPDATE proyecto SET estado = 'Rechazado' WHERE id_proyecto = p_id_proyecto;
        END IF;
    END IF;

    COMMIT;
END //

DELIMITER ;

-- =============================================
-- CONSULTAS DE VERIFICACIÓN
-- =============================================
SELECT * FROM vw_reporte_proyectos;
SELECT * FROM estudiante;
SELECT * FROM docente;
SELECT * FROM proyecto;
SELECT * FROM historial_evaluacion;
SELECT * FROM historial_accion;