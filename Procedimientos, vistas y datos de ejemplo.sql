USE control_proyecto_academicos_v2;

DROP PROCEDURE IF EXISTS sp_registrar_evaluacion;
DROP TRIGGER IF EXISTS trg_evitar_tutor_jurado;

-- Datos base: facultad, carrera, materia, gestion, clasificacion
INSERT INTO facultad (nombre, sigla) VALUES
('Facultad de Ingeniería', 'FI'),
('Facultad de Ciencias', 'FC');

INSERT INTO carrera (nombre, sigla, id_facultad) VALUES
('Ingeniería de Sistemas', 'IS', 1),
('Ingeniería Informática', 'II', 1),
('Matemática Aplicada', 'MA', 2);

INSERT INTO materia (nombre, sigla, id_carrera) VALUES
('Inteligencia Artificial', 'IA-101', 1),
('Sistemas Operativos', 'SO-201', 1),
('Arquitectura de Software', 'AS-301', 2),
('Cálculo Avanzado', 'CA-101', 3);

INSERT INTO gestion (anio, fecha_inicio, fecha_fin, activo) VALUES
(2025, '2025-02-01', '2025-12-31', FALSE),
(2026, '2026-02-01', '2026-12-31', TRUE);

INSERT INTO clasificacion (nombre, descripcion) VALUES
('Investigación', 'Proyecto con enfoque en investigación científica'),
('Aplicación', 'Proyecto con enfoque práctico y desarrollo de software'),
('Mixto', 'Combina investigación y aplicación práctica');

-- 0. Personas (nombre, apellido, email compartidos)

INSERT INTO persona (nombre, apellido, email) VALUES
('Alan', 'Turing', 'alan.turing@universidad.edu'),
('Ada', 'Lovelace', 'ada.lovelace@universidad.edu'),
('Linus', 'Torvalds', 'linus.torvalds@universidad.edu'),
('Margaret', 'Hamilton', 'margaret.hamilton@universidad.edu'),
('Juan', 'Pérez', 'juan@universidad.edu'),
('María', 'Gómez', 'maria@universidad.edu'),
('Carlos', 'López', 'carlos@universidad.edu'),
('Ana', 'Rojas', 'ana@universidad.edu'),
('Luis', 'Fernández', 'luis@universidad.edu');

-- 1. Inserción de Docentes

INSERT INTO docente (item, id_persona, especialidad) VALUES
('DOC-001', 1, 'Inteligencia Artificial'),
('DOC-002', 2, 'Ingeniería de Software'),
('DOC-003', 3, 'Sistemas Operativos'),
('DOC-004', 4, 'Arquitectura de Sistemas');

-- 2. Inserción de Proyectos

INSERT INTO proyecto (titulo, descripcion, id_tutor, estado, fecha_registro, id_materia, id_gestion, id_clasificacion) VALUES
('Sistema de Reconocimiento Facial', 'Uso de redes neuronales para control de asistencia.', 1, 'En Desarrollo', CURDATE(), 1, 2, 2),
('Migración de Kernel a Rust', 'Análisis de seguridad en memoria.', 3, 'Propuesta', CURDATE(), 2, 2, 1),
('Control de Navegación Aeroespacial', 'Módulo de telemetría en tiempo real.', 4, 'Evaluado', '2023-05-10', 3, 1, 3);

-- 3. Inserción de Estudiantes

INSERT INTO estudiante (registro, id_persona, id_proyecto, id_carrera) VALUES
('REG-1001', 5, 1, 1),
('REG-1002', 6, 1, 1),
('REG-1003', 7, 2, 2),
('REG-1004', 8, 3, 2),
('REG-1005', 9, 3, 3);

-- 4. Asignación de Jurados (Relación N:M)

INSERT INTO proyecto_jurado (id_proyecto, id_docente, fecha_asignacion) VALUES
(1, 2, CURDATE()),
(1, 3, CURDATE()),
(2, 1, CURDATE()),
(2, 4, CURDATE());

-- Vista actualizada con join a persona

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

DELIMITER //

-- Trigger para evitar que un docente sea tutor y jurado del mismo proyecto

CREATE TRIGGER trg_evitar_tutor_jurado
BEFORE INSERT ON proyecto_jurado
FOR EACH ROW
BEGIN
    IF NEW.id_docente = (SELECT id_tutor FROM proyecto WHERE id_proyecto = NEW.id_proyecto) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error de Auditoría: Un docente no puede ser tutor y jurado del mismo proyecto.';
    END IF;
END //

-- Procedimiento para registrar evaluacion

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

SELECT * FROM vw_reporte_proyectos;
