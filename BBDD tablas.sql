USE control_proyectos_academicos;

CREATE TABLE docente (
    id_docente INT AUTO_INCREMENT PRIMARY KEY,
    item VARCHAR(10) NOT NULL UNIQUE,
    nombre VARCHAR(50) NOT NULL,
    apellido VARCHAR(50) NOT NULL,
    especialidad VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE proyecto (
    id_proyecto INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(200) NOT NULL,
    descripcion TEXT,
    id_tutor INT NOT NULL,
    estado ENUM('Propuesta', 'En Desarrollo', 'Evaluado', 'Aprobado', 'Rechazado') NOT NULL DEFAULT 'Propuesta',
    fecha_registro DATE NOT NULL,
    CONSTRAINT fk_proyecto_tutor FOREIGN KEY (id_tutor) 
        REFERENCES docente(id_docente) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE estudiante (
    id_estudiante INT AUTO_INCREMENT PRIMARY KEY,
    registro VARCHAR(10) NOT NULL UNIQUE,
    nombre VARCHAR(50) NOT NULL,
    apellido VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    id_proyecto INT,
    CONSTRAINT fk_estudiante_proyecto FOREIGN KEY (id_proyecto) 
        REFERENCES proyecto(id_proyecto) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE historial_evaluacion (
    id_evaluacion INT AUTO_INCREMENT PRIMARY KEY,
    id_proyecto INT NOT NULL,
    tipo_evaluacion ENUM('Perfil', 'Primer Avance', 'Segundo Avance', 'Defensa Final') NOT NULL,
    nota DECIMAL(5,2) NOT NULL,
    fecha_evaluacion DATE NOT NULL,
    observaciones TEXT,
    CONSTRAINT chk_nota CHECK (nota >= 0 AND nota <= 100),
    CONSTRAINT fk_evaluacion_proyecto FOREIGN KEY (id_proyecto) 
        REFERENCES proyecto(id_proyecto) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE proyecto_jurado (
    id_proyecto INT NOT NULL,
    id_docente INT NOT NULL,
    fecha_asignacion DATE NOT NULL,
    PRIMARY KEY (id_proyecto, id_docente),
    CONSTRAINT fk_jurado_proyecto FOREIGN KEY (id_proyecto) 
        REFERENCES proyecto(id_proyecto) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_jurado_docente FOREIGN KEY (id_docente) 
        REFERENCES docente(id_docente) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;