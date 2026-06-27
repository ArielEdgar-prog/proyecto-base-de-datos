USE control_proyectos_academicos;

-- Parte 1, vista para los reportes de los proyectos
CREATE OR REPLACE VIEW vw_reporte_proyectos AS
SELECT 
    p.id_proyecto,
    p.titulo,
    CASE 
        WHEN YEAR(p.fecha_registro) = YEAR(CURDATE()) THEN 'Gestión Actual'
        ELSE 'Gestión Pasada'
    END AS periodo,
    CONCAT(t.nombre, ' ', t.apellido) AS tutor_principal,
    (SELECT COUNT(*) FROM estudiante e WHERE e.id_proyecto = p.id_proyecto) AS num_estudiantes,
    COALESCE(AVG(he.nota), 0.00) AS promedio_notas,
    p.estado
FROM proyecto p
INNER JOIN docente t ON p.id_tutor = t.id_docente
LEFT JOIN historial_evaluacion he ON p.id_proyecto = he.id_proyecto
GROUP BY p.id_proyecto, p.titulo, p.fecha_registro, t.nombre, t.apellido, p.estado;


-- 2.- trigger para los jurados
CREATE TRIGGER trg_evitar_tutor_jurado
BEFORE INSERT ON proyecto_jurado
FOR EACH ROW
BEGIN
    DECLARE v_id_tutor INT;
    
    SELECT id_tutor INTO v_id_tutor 
    FROM proyecto 
    WHERE id_proyecto = NEW.id_proyecto;
    
    IF v_id_tutor = NEW.id_docente THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Error de Auditoría: Un docente no puede ser tutor y jurado del mismo proyecto.';
    END IF;
END;

-- 3.- Procedimiento para registrar evaluacion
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
END;




-- 1. Inserción de Docentes
INSERT INTO docente (item, nombre, apellido, especialidad) VALUES
('DOC-001', 'Alan', 'Turing', 'Inteligencia Artificial'),
('DOC-002', 'Ada', 'Lovelace', 'Ingeniería de Software'),
('DOC-003', 'Linus', 'Torvalds', 'Sistemas Operativos'),
('DOC-004', 'Margaret', 'Hamilton', 'Arquitectura de Sistemas');

-- 2. Inserción de Proyectos
INSERT INTO proyecto (titulo, descripcion, id_tutor, estado, fecha_registro) VALUES
('Sistema de Reconocimiento Facial', 'Uso de redes neuronales para control de asistencia.', 1, 'En Desarrollo', CURDATE()),
('Migración de Kernel a Rust', 'Análisis de seguridad en memoria.', 3, 'Propuesta', CURDATE()),
('Control de Navegación Aeroespacial', 'Módulo de telemetría en tiempo real.', 4, 'Evaluado', '2023-05-10');

-- 3. Inserción de Estudiantes (Asignados a proyectos)
INSERT INTO estudiante (registro, nombre, apellido, email, id_proyecto) VALUES
('REG-1001', 'Juan', 'Pérez', 'juan@universidad.edu', 1),
('REG-1002', 'María', 'Gómez', 'maria@universidad.edu', 1),
('REG-1003', 'Carlos', 'López', 'carlos@universidad.edu', 2),
('REG-1004', 'Ana', 'Rojas', 'ana@universidad.edu', 3),
('REG-1005', 'Luis', 'Fernández', 'luis@universidad.edu', 3);

-- 4. Asignación de Jurados (Relación N:M)
INSERT INTO proyecto_jurado (id_proyecto, id_docente, fecha_asignacion) VALUES
(1, 2, CURDATE()), 
(1, 3, CURDATE()), 
(2, 1, CURDATE()), 
(2, 4, CURDATE());


SELECT * FROM vw_reporte_proyectos;