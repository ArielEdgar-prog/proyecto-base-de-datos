=============================================================================
 NORMALIZACIÓN - GESTIÓN DE PROYECTOS ACADÉMICOS
=============================================================================
Objetivo: Partir de una tabla desnormalizada y aplicando 1FN, 2FN y 3FN
          llegar al modelo final.

=============================================================================
 ESTADO INICIAL - TABLA DESNORMALIZADA
=============================================================================
Una sola tabla que mezcla todo: docentes, proyectos, estudiantes,
evaluaciones y jurados. Tiene datos repetidos y grupos repetitivos.

CREATE TABLE proyecto_desnormalizado (
    id_proyecto INT,
    titulo_proyecto VARCHAR(200),
    descripcion_proyecto TEXT,
    estado_proyecto VARCHAR(20),
    fecha_registro DATE,

    -- Datos del tutor (se repite por cada fila del mismo proyecto)
    tutor_item VARCHAR(10),
    tutor_nombre VARCHAR(50),
    tutor_apellido VARCHAR(50),
    tutor_especialidad VARCHAR(100),

    -- Grupo repetitivo: estudiantes (varios por proyecto)
    estudiante1_registro VARCHAR(10),   estudiante1_nombre VARCHAR(50),
    estudiante1_apellido VARCHAR(50),   estudiante1_email VARCHAR(100),
    estudiante2_registro VARCHAR(10),   estudiante2_nombre VARCHAR(50),
    estudiante2_apellido VARCHAR(50),   estudiante2_email VARCHAR(100),

    -- Grupo repetitivo: evaluaciones (varias por proyecto)
    eval1_tipo VARCHAR(20),   eval1_nota DECIMAL(5,2),
    eval1_fecha DATE,         eval1_obs TEXT,
    eval2_tipo VARCHAR(20),   eval2_nota DECIMAL(5,2),
    eval2_fecha DATE,         eval2_obs TEXT,

    -- Grupo repetitivo: jurados (varios por proyecto)
    jurado1_item VARCHAR(10),  jurado1_nombre VARCHAR(50),
    jurado1_apellido VARCHAR(50),
    jurado2_item VARCHAR(10),  jurado2_nombre VARCHAR(50),
    jurado2_apellido VARCHAR(50)
);

PROBLEMAS de esta tabla:
1. No tiene PK clara (hay que crear una compuesta artificial)
2. Grupos repetitivos (estudiante1..N, eval1..N, jurado1..N)
   - Violación de 1FN: las columnas no son atómicas, hay grupos que se repiten
   - Si un proyecto tiene 3 estudiantes, los campos estudiante3..N están vacíos
3. Redundancia: tutor_nombre, tutor_apellido se repiten en cada fila del proyecto
   - Si el tutor cambia de especialidad, hay que actualizar N filas
4. Anomalías de inserción/actualización/borrado



=============================================================================
 1FN - PRIMERA FORMA NORMAL
=============================================================================
REQUISITOS:
  a) Todos los atributos deben ser atómicos (un valor por columna)
  b) No debe haber grupos repetitivos
  c) Debe tener una clave primaria

APLICACIÓN:
  1. Dividir los grupos repetitivos en tablas separadas
  2. Cada columna debe contener un solo valor
  3. Asignar PK a cada tabla

CÓMO LO LOGRAMOS:
  - Los grupos de estudiantes salen a su propia tabla (estudiante)
  - Los grupos de evaluaciones salen a historial_evaluacion
  - Los grupos de jurados salen a proyecto_jurado
  - El proyecto y el tutor se quedan pero con PKs separadas
  - Todas las columnas ahora son atómicas

TABLAS RESULTANTES (1FN):

CREATE TABLE proyecto_1fn (
    id_proyecto INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(200) NOT NULL,
    descripcion TEXT,
    estado VARCHAR(20) NOT NULL DEFAULT 'Propuesta',
    fecha_registro DATE NOT NULL,
    tutor_item VARCHAR(10) NOT NULL,
    tutor_nombre VARCHAR(50) NOT NULL,
    tutor_apellido VARCHAR(50) NOT NULL,
    tutor_especialidad VARCHAR(100) NOT NULL
);

CREATE TABLE estudiante_1fn (
    id_estudiante INT AUTO_INCREMENT PRIMARY KEY,
    registro VARCHAR(10) NOT NULL UNIQUE,
    nombre VARCHAR(50) NOT NULL,
    apellido VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    id_proyecto INT NOT NULL
);

CREATE TABLE historial_evaluacion_1fn (
    id_evaluacion INT AUTO_INCREMENT PRIMARY KEY,
    id_proyecto INT NOT NULL,
    tipo_evaluacion VARCHAR(20) NOT NULL,
    nota DECIMAL(5,2) NOT NULL,
    fecha_evaluacion DATE NOT NULL,
    observaciones TEXT
);

CREATE TABLE proyecto_jurado_1fn (
    id_proyecto INT NOT NULL,
    id_docente INT NOT NULL,
    tutor_item VARCHAR(10) NOT NULL,
    tutor_nombre VARCHAR(50) NOT NULL,
    tutor_apellido VARCHAR(50) NOT NULL,
    tutor_especialidad VARCHAR(100) NOT NULL,
    fecha_asignacion DATE NOT NULL,
    PRIMARY KEY (id_proyecto, id_docente)
);

PROBLEMAS RESTANTES (violan 2FN):
  - En proyecto_1fn: los atributos del tutor (tutor_nombre, etc.) dependen
    SOLO de tutor_item, NO de id_proyecto. Es una DEPENDENCIA PARCIAL.
  - En proyecto_jurado_1fn: tutor_item, tutor_nombre, etc. dependen solo
    del docente, no de (id_proyecto, id_docente). Otra dependencia parcial.



=============================================================================
 2FN - SEGUNDA FORMA NORMAL
=============================================================================
REQUISITOS:
  a) Estar en 1FN
  b) No debe haber dependencias parciales (atributos que dependen solo de
     una parte de la PK compuesta)

APLICACIÓN:
  1. Identificar dependencias parciales
  2. Crear tablas separadas para cada conjunto de atributos que dependen
     de la misma clave

CÓMO LO LOGRAMOS:
  - Sacamos los datos del tutor (dependen de tutor_item) a su propia tabla
  - proyecto_1fn pierde los campos de tutor y gana id_tutor como FK
  - proyecto_jurado_1fn pierde los campos de tutor (ya no pegan ahí)
  - docente pasa a ser su propia entidad

TABLAS RESULTANTES (2FN):

CREATE TABLE docente_2fn (
    id_docente INT AUTO_INCREMENT PRIMARY KEY,
    item VARCHAR(10) NOT NULL UNIQUE,
    nombre VARCHAR(50) NOT NULL,
    apellido VARCHAR(50) NOT NULL,
    especialidad VARCHAR(100) NOT NULL
);

CREATE TABLE proyecto_2fn (
    id_proyecto INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(200) NOT NULL,
    descripcion TEXT,
    id_tutor INT NOT NULL,
    estado VARCHAR(20) NOT NULL DEFAULT 'Propuesta',
    fecha_registro DATE NOT NULL,
    CONSTRAINT fk_proyecto_tutor FOREIGN KEY (id_tutor)
        REFERENCES docente_2fn(id_docente)
);

CREATE TABLE estudiante_2fn (
    id_estudiante INT AUTO_INCREMENT PRIMARY KEY,
    registro VARCHAR(10) NOT NULL UNIQUE,
    nombre VARCHAR(50) NOT NULL,
    apellido VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    id_proyecto INT NOT NULL
);

CREATE TABLE historial_evaluacion_2fn (
    id_evaluacion INT AUTO_INCREMENT PRIMARY KEY,
    id_proyecto INT NOT NULL,
    tipo_evaluacion VARCHAR(20) NOT NULL,
    nota DECIMAL(5,2) NOT NULL,
    fecha_evaluacion DATE NOT NULL,
    observaciones TEXT
);

CREATE TABLE proyecto_jurado_2fn (
    id_proyecto INT NOT NULL,
    id_docente INT NOT NULL,
    fecha_asignacion DATE NOT NULL,
    PRIMARY KEY (id_proyecto, id_docente)
);

PROBLEMAS RESTANTES (violan 3FN):
  - ¿Hay dependencias transitivas? Sí:
    En estudiante_2fn: id_proyecto → estado, fecha_registro...
    espera, esos ya están en proyecto. Revisemos bien.

  EN REALIDAD, tras 2FN las tablas YA cumplen 3FN porque:
  - docente: todo depende de id_docente (PK). No hay transitivas.
  - proyecto: titulo, descripcion, estado, fecha → id_proyecto (PK).
    id_tutor es FK, pero no hay atributo que dependa de id_tutor
    indirectamente (ej: nombre del tutor NO está aquí).
  - estudiante: todo depende de id_estudiante (PK) directamente.
  - historial_evaluacion: todo depende de id_evaluacion (PK).
    La FK id_proyecto es para la relación, no hay dependencia transitiva.
  - proyecto_jurado: todo depende de la PK compuesta.

  PERO: si en estudiante_2fn hubiera agregado el email del tutor
  (ej: tutor_email VARCHAR), eso dependería de id_tutor, no de
  id_estudiante → sería transitiva. No lo hicimos, así que 3FN se cumple.



=============================================================================
 3FN - TERCERA FORMA NORMAL
=============================================================================
REQUISITOS:
  a) Estar en 2FN
  b) No debe haber dependencias transitivas (atributos no clave que
     dependen de otros atributos no clave)

APLICACIÓN:
  1. Identificar si algún atributo no clave depende de otro atributo no clave
  2. Si existe, crear tabla separada

EJEMPLO DE VIOLACIÓN (si la hubiera):
  Si en proyecto_2fn tuviéramos: (id_proyecto, titulo, id_tutor, tutor_email)
  → tutor_email depende de id_tutor, no de id_proyecto. Habría que sacarlo
    a docente.

  En nuestro caso, después de 2FN NO hay dependencias transitivas, así que
  las tablas ya están en 3FN.

  Sin embargo, mejoramos el modelo añadiendo restricciones:
  - ENUM para estado (restringe valores válidos)
  - ENUM para tipo_evaluacion
  - CHECK para nota (0-100)
  - ON DELETE RESTRICT / CASCADE según la lógica de negocio
  - Nombres de FK explícitos



=============================================================================
 TABLAS FINALES NORMALIZADAS (3FN)
=============================================================================

USE control_proyectos_academicos;

-- Docente: información del profesor/tutor/jurado
CREATE TABLE docente (
    id_docente INT AUTO_INCREMENT PRIMARY KEY,
    item VARCHAR(10) NOT NULL UNIQUE,
    nombre VARCHAR(50) NOT NULL,
    apellido VARCHAR(50) NOT NULL,
    especialidad VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

-- Proyecto: información del proyecto académico
CREATE TABLE proyecto (
    id_proyecto INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(200) NOT NULL,
    descripcion TEXT,
    id_tutor INT NOT NULL,
    estado ENUM('Propuesta', 'En Desarrollo', 'Evaluado', 'Aprobado', 'Rechazado')
        NOT NULL DEFAULT 'Propuesta',
    fecha_registro DATE NOT NULL,
    CONSTRAINT fk_proyecto_tutor FOREIGN KEY (id_tutor)
        REFERENCES docente(id_docente) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Estudiante: datos del estudiante (pertenece a un proyecto)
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

-- Historial de evaluaciones: notas de cada etapa del proyecto
CREATE TABLE historial_evaluacion (
    id_evaluacion INT AUTO_INCREMENT PRIMARY KEY,
    id_proyecto INT NOT NULL,
    tipo_evaluacion ENUM('Perfil', 'Primer Avance', 'Segundo Avance', 'Defensa Final')
        NOT NULL,
    nota DECIMAL(5,2) NOT NULL,
    fecha_evaluacion DATE NOT NULL,
    observaciones TEXT,
    CONSTRAINT chk_nota CHECK (nota >= 0 AND nota <= 100),
    CONSTRAINT fk_evaluacion_proyecto FOREIGN KEY (id_proyecto)
        REFERENCES proyecto(id_proyecto) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Relación N:M entre proyecto y docente (jurados del proyecto)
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



=============================================================================
 4FN - CUARTA FORMA NORMAL (NO APLICA)
=============================================================================
REQUISITOS:
  a) Estar en 3FN
  b) No debe haber dependencias multivaluadas (cuando un atributo depende
     de la clave pero genera múltiples valores independientes entre sí)

¿POR QUÉ NO APLICA AQUÍ?
  Una dependencia multivaluada ocurre cuando hay dos o más atributos
  independientes que dependen de la misma clave y generan un producto
  cartesiano. Ejemplo clásico:

    PROYECTO(id_proyecto, idioma_documentacion, herramienta_usada)
    - Un proyecto puede tener varios idiomas y varias herramientas
    - Si no separamos, cada idioma se combina con cada herramienta
      (producto cartesiano) → datos inconsistentes y redundancia

  En nuestro modelo:
  - estudiante(id_estudiante, ..., id_proyecto): un estudiante pertenece
    a un solo proyecto. No hay dependencia multivaluada.
  - historial_evaluacion: una evaluación pertenece a un proyecto y a un
    tipo concreto. No hay combinación cartesiana.
  - proyecto_jurado: es la tabla intermedia que RESUELVE la relación N:M
    entre proyecto y docente. No genera combinaciones espurias.

  CONCLUSIÓN: No existen dependencias multivaluadas en este modelo.
  Las relaciones N:M se resuelven con tablas puente (proyecto_jurado),
  lo cual ya cumple con 4FN inherentemente. Solo habría que aplicar 4FN
  si hubiera dos atributos independientes con dependencia multivaluada
  dentro de una misma tabla, que no es el caso.

=============================================================================
