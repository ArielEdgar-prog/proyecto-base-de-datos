create database control_proyectos_academicos_v2;
DROP TABLE IF EXISTS 
historial_accion,
auditoria,
configuracion,
alerta,
comentario,
archivo,
proyecto_jurado,
historial_evaluacion,
estudiante,
equipo,
defensa,
proyecto,
docente,
user_account,
tipo_usuario,
clasificacion,
gestion, materia,
carrera, facultad,
persona;

CREATE TABLE persona (
    id_persona INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    apellido VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE facultad (
    id_facultad INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    sigla VARCHAR(10) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE carrera (
    id_carrera INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    sigla VARCHAR(10) NOT NULL,
    id_facultad INT NOT NULL,
    CONSTRAINT fk_carrera_facultad FOREIGN KEY (id_facultad)
        REFERENCES facultad(id_facultad) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE materia (
    id_materia INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    sigla VARCHAR(10) NOT NULL UNIQUE,
    id_carrera INT NOT NULL,
    CONSTRAINT fk_materia_carrera FOREIGN KEY (id_carrera)
        REFERENCES carrera(id_carrera) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE gestion (
    id_gestion INT AUTO_INCREMENT PRIMARY KEY,
    anio INT NOT NULL UNIQUE,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    activo BOOLEAN NOT NULL DEFAULT FALSE
) ENGINE=InnoDB;

CREATE TABLE clasificacion (
    id_clasificacion INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    descripcion TEXT
) ENGINE=InnoDB;

CREATE TABLE tipo_usuario (
    id_tipo_usuario INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE user_account (
    id_user_account INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    id_tipo_usuario INT NOT NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_user_tipo FOREIGN KEY (id_tipo_usuario)
        REFERENCES tipo_usuario(id_tipo_usuario) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE docente (
    id_docente INT AUTO_INCREMENT PRIMARY KEY,
    item VARCHAR(10) NOT NULL UNIQUE,
    id_persona INT NOT NULL UNIQUE,
    especialidad VARCHAR(100) NOT NULL,
    id_user_account INT UNIQUE,
    CONSTRAINT fk_docente_persona FOREIGN KEY (id_persona)
        REFERENCES persona(id_persona) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_docente_user FOREIGN KEY (id_user_account)
        REFERENCES user_account(id_user_account) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE proyecto (
    id_proyecto INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(200) NOT NULL,
    descripcion TEXT,
    id_tutor INT NOT NULL,
    estado ENUM('Propuesta', 'En Desarrollo', 'Evaluado', 'Aprobado', 'Rechazado') NOT NULL DEFAULT 'Propuesta',
    fecha_registro DATE NOT NULL,
    id_materia INT,
    id_gestion INT NOT NULL,
    id_clasificacion INT,
    CONSTRAINT fk_proyecto_tutor FOREIGN KEY (id_tutor)
        REFERENCES docente(id_docente) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_proyecto_materia FOREIGN KEY (id_materia)
        REFERENCES materia(id_materia) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_proyecto_gestion FOREIGN KEY (id_gestion)
        REFERENCES gestion(id_gestion) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_proyecto_clasificacion FOREIGN KEY (id_clasificacion)
        REFERENCES clasificacion(id_clasificacion) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE defensa (
    id_defensa INT AUTO_INCREMENT PRIMARY KEY,
    id_proyecto INT NOT NULL,
    fecha DATE NOT NULL,
    hora TIME NOT NULL,
    aula VARCHAR(20) NOT NULL,
    CONSTRAINT fk_defensa_proyecto FOREIGN KEY (id_proyecto)
        REFERENCES proyecto(id_proyecto) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE equipo (
    id_equipo INT AUTO_INCREMENT PRIMARY KEY,
    id_proyecto INT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    CONSTRAINT fk_equipo_proyecto FOREIGN KEY (id_proyecto)
        REFERENCES proyecto(id_proyecto) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE estudiante (
    id_estudiante INT AUTO_INCREMENT PRIMARY KEY,
    registro VARCHAR(10) NOT NULL UNIQUE,
    id_persona INT NOT NULL UNIQUE,
    id_proyecto INT,
    id_carrera INT NOT NULL,
    id_equipo INT,
    id_user_account INT UNIQUE,
    CONSTRAINT fk_estudiante_persona FOREIGN KEY (id_persona)
        REFERENCES persona(id_persona) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_estudiante_proyecto FOREIGN KEY (id_proyecto)
        REFERENCES proyecto(id_proyecto) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_estudiante_carrera FOREIGN KEY (id_carrera)
        REFERENCES carrera(id_carrera) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_estudiante_equipo FOREIGN KEY (id_equipo)
        REFERENCES equipo(id_equipo) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_estudiante_user FOREIGN KEY (id_user_account)
        REFERENCES user_account(id_user_account) ON DELETE SET NULL ON UPDATE CASCADE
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

CREATE TABLE archivo (
    id_archivo INT AUTO_INCREMENT PRIMARY KEY,
    id_proyecto INT NOT NULL,
    nombre_archivo VARCHAR(200) NOT NULL,
    ruta VARCHAR(500) NOT NULL,
    tipo VARCHAR(50) NOT NULL,
    fecha_subida DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_archivo_proyecto FOREIGN KEY (id_proyecto)
        REFERENCES proyecto(id_proyecto) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE comentario (
    id_comentario INT AUTO_INCREMENT PRIMARY KEY,
    id_proyecto INT NOT NULL,
    id_docente INT NOT NULL,
    contenido TEXT NOT NULL,
    fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_comentario_proyecto FOREIGN KEY (id_proyecto)
        REFERENCES proyecto(id_proyecto) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_comentario_docente FOREIGN KEY (id_docente)
        REFERENCES docente(id_docente) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE alerta (
    id_alerta INT AUTO_INCREMENT PRIMARY KEY,
    id_user_account INT NOT NULL,
    mensaje VARCHAR(300) NOT NULL,
    leido BOOLEAN NOT NULL DEFAULT FALSE,
    fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_alerta_user FOREIGN KEY (id_user_account)
        REFERENCES user_account(id_user_account) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE configuracion (
    id_configuracion INT AUTO_INCREMENT PRIMARY KEY,
    clave VARCHAR(50) NOT NULL UNIQUE,
    valor VARCHAR(200) NOT NULL,
    descripcion TEXT
) ENGINE=InnoDB;

CREATE TABLE auditoria (
    id_auditoria INT AUTO_INCREMENT PRIMARY KEY,
    id_user_account INT,
    tabla_afectada VARCHAR(50) NOT NULL,
    id_registro INT,
    accion VARCHAR(20) NOT NULL,
    fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    detalle TEXT,
    CONSTRAINT fk_auditoria_user FOREIGN KEY (id_user_account)
        REFERENCES user_account(id_user_account) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE historial_accion (
    id_historial INT AUTO_INCREMENT PRIMARY KEY,
    id_proyecto INT,
    id_user_account INT,
    accion VARCHAR(100) NOT NULL,
    fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ip_address VARCHAR(45),
    CONSTRAINT fk_historial_proyecto FOREIGN KEY (id_proyecto)
        REFERENCES proyecto(id_proyecto) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_historial_user FOREIGN KEY (id_user_account)
        REFERENCES user_account(id_user_account) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;
SELECT * FROM user_account
