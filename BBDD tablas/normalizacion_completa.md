# INFORME DE NORMALIZACIÓN DE BASE DE DATOS
## Sistema de Gestión de Proyectos Académicos

---

## 1. ANÁLISIS INICIAL

Se proporciona un script SQL que define **20 tablas** para un sistema de gestión de proyectos académicos. Las tablas son:

| # | Tabla | Descripción |
|---|-------|-------------|
| 1 | facultad | Facultades de la universidad |
| 2 | carrera | Carreras profesionales |
| 3 | materia | Asignaturas o materias |
| 4 | gestion | Periodos académicos por año |
| 5 | clasificacion | Tipo de proyecto |
| 6 | tipo_usuario | Roles del sistema |
| 7 | user_account | Cuentas de usuario |
| 8 | docente | Profesores/tutores/jurados |
| 9 | proyecto | Proyectos académicos |
| 10 | defensa | Sustentación de proyectos |
| 11 | equipo | Grupos de estudiantes |
| 12 | estudiante | Alumnos registrados |
| 13 | historial_evaluacion | Notas por etapa |
| 14 | proyecto_jurado | Asignación de jurados (N:M) |
| 15 | archivo | Documentos adjuntos |
| 16 | comentario | Retroalimentación |
| 17 | alerta | Notificaciones |
| 18 | configuracion | Parámetros del sistema |
| 19 | auditoria | Registro de actividades |
| 20 | historial_accion | Trazabilidad de acciones |

**Las tablas ya se encuentran en 3FN.** Para efectos de este informe, se parte de una tabla desnormalizada que representa el mismo sistema en un único conglomerado, y se aplica el proceso paso a paso hasta llegar al modelo final.

---

## 2. DESNORMALIZACIÓN (ESTADO ORIGINAL)

### Tabla Única: `proyecto_desnormalizado`

```sql
CREATE TABLE proyecto_desnormalizado (
    id_proyecto INT,
    titulo_proyecto VARCHAR(200),
    descripcion_proyecto TEXT,
    estado_proyecto VARCHAR(20),
    fecha_registro DATE,

    -- Datos del tutor
    tutor_item VARCHAR(10),
    tutor_nombre VARCHAR(50),
    tutor_apellido VARCHAR(50),
    tutor_especialidad VARCHAR(100),

    -- Facultad y Carrera
    facultad_nombre VARCHAR(100),
    facultad_sigla VARCHAR(10),
    carrera_nombre VARCHAR(100),
    carrera_sigla VARCHAR(10),

    -- Materia
    materia_nombre VARCHAR(100),
    materia_sigla VARCHAR(10),

    -- Gestión
    gestion_anio INT,
    gestion_fecha_inicio DATE,
    gestion_fecha_fin DATE,

    -- Clasificación
    clasificacion_nombre VARCHAR(100),
    clasificacion_descripcion TEXT,

    -- Equipos (repetitivo)
    equipo1_nombre VARCHAR(100),
    equipo2_nombre VARCHAR(100),

    -- Estudiantes (repetitivo: hasta 3)
    est1_registro VARCHAR(10),   est1_nombre VARCHAR(50),
    est1_apellido VARCHAR(50),  est1_email VARCHAR(100),
    est2_registro VARCHAR(10),   est2_nombre VARCHAR(50),
    est2_apellido VARCHAR(50),  est2_email VARCHAR(100),
    est3_registro VARCHAR(10),   est3_nombre VARCHAR(50),
    est3_apellido VARCHAR(50),  est3_email VARCHAR(100),

    -- Evaluaciones (repetitivo: hasta 3)
    eval1_tipo VARCHAR(20),   eval1_nota DECIMAL(5,2),
    eval1_fecha DATE,         eval1_obs TEXT,
    eval2_tipo VARCHAR(20),   eval2_nota DECIMAL(5,2),
    eval2_fecha DATE,         eval2_obs TEXT,
    eval3_tipo VARCHAR(20),   eval3_nota DECIMAL(5,2),
    eval3_fecha DATE,         eval3_obs TEXT,

    -- Jurados (repetitivo: hasta 2)
    jurado1_item VARCHAR(10),  jurado1_nombre VARCHAR(50),
    jurado1_apellido VARCHAR(50), jurado1_fecha_asignacion DATE,
    jurado2_item VARCHAR(10),  jurado2_nombre VARCHAR(50),
    jurado2_apellido VARCHAR(50), jurado2_fecha_asignacion DATE,

    -- Archivos (repetitivo: hasta 2)
    arch1_nombre VARCHAR(200), arch1_ruta VARCHAR(500),
    arch1_tipo VARCHAR(50),    arch1_fecha DATETIME,
    arch2_nombre VARCHAR(200), arch2_ruta VARCHAR(500),
    arch2_tipo VARCHAR(50),    arch2_fecha DATETIME,

    -- Defensa
    defensa_fecha DATE,
    defensa_hora TIME,
    defensa_aula VARCHAR(20),

    -- Comentarios (repetitivo: hasta 2)
    com1_docente VARCHAR(50), com1_contenido TEXT,
    com1_fecha DATETIME,
    com2_docente VARCHAR(50), com2_contenido TEXT,
    com2_fecha DATETIME,

    -- Cuenta de usuario
    user_username VARCHAR(50),
    user_password VARCHAR(255),
    user_tipo VARCHAR(50),

    -- Alertas (repetitivo)
    alerta1_mensaje VARCHAR(300), alerta1_leido BOOLEAN,
    alerta1_fecha DATETIME,

    -- Configuración (repetitivo)
    config1_clave VARCHAR(50), config1_valor VARCHAR(200),
    config2_clave VARCHAR(50), config2_valor VARCHAR(200),

    -- Auditoría (repetitivo)
    audit1_tabla VARCHAR(50), audit1_accion VARCHAR(20),
    audit1_fecha DATETIME,

    -- Historial de acciones (repetitivo)
    hist1_accion VARCHAR(100), hist1_fecha DATETIME,
    hist2_accion VARCHAR(100), hist2_fecha DATETIME
);
```

### Problemas Identificados

| Tipo | Problema | Ejemplo |
|------|----------|---------|
| **Redundancia** | Datos del tutor se repiten por cada fila | `tutor_nombre` aparece en cada registro del mismo proyecto |
| **Grupos repetitivos** | Múltiples columnas para estudiantes, evaluaciones, etc. | `est1_nombre`, `est2_nombre`, `est3_nombre` |
| **Anomalía de inserción** | No se puede insertar un docente sin tener un proyecto | Todos los datos están en una sola tabla |
| **Anomalía de actualización** | Si un tutor cambia de especialidad, hay que actualizar N filas | `tutor_especialidad` repetido en cada proyecto del tutor |
| **Anomalía de eliminación** | Si se elimina un proyecto, se pierden los datos del docente | No hay separación de entidades |
| **Sin PK clara** | No hay una clave primaria definida | Habría que crear una compuesta artificial |
| **Columnas no atómicas** | Cada celda almacena un valor compuesto | El proyecto completo es una fila con todo mezclado |

---

## 3. PRIMERA FORMA NORMAL (1FN)

### Objetivos
1. **Columnas atómicas**: cada celda debe contener un solo valor.
2. **Sin grupos repetitivos**: separar `est1..N`, `eval1..N`, etc. en tablas independientes.
3. **Clave primaria**: cada tabla debe tener una PK definida.

### Cambios Realizados

| Grupo repetitivo en original | Tabla creada en 1FN |
|------------------------------|---------------------|
| `est1..3_registro, nombre, etc.` | `estudiante_1fn` |
| `eval1..3_tipo, nota, etc.` | `historial_evaluacion_1fn` |
| `jurado1..2_item, nombre, etc.` | `proyecto_jurado_1fn` |
| `equipo1..2_nombre` | `equipo_1fn` |
| `arch1..2_nombre, ruta, etc.` | `archivo_1fn` |
| `com1..2_docente, contenido, etc.` | `comentario_1fn` |
| `alerta1_mensaje, etc.` | `alerta_1fn` |
| `config1..2_clave, valor` | `configuracion_1fn` |
| `audit1_tabla, accion` | `auditoria_1fn` |
| `hist1..2_accion` | `historial_accion_1fn` |
| Datos del proyecto (lo que no era repetitivo) | `proyecto_1fn` |

### Tablas Resultantes (1FN)

```sql
-- Central del proyecto con datos incrustados
CREATE TABLE proyecto_1fn (
    id_proyecto INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(200) NOT NULL,
    descripcion TEXT,
    estado VARCHAR(20) NOT NULL DEFAULT 'Propuesta',
    fecha_registro DATE NOT NULL,
    tutor_item VARCHAR(10) NOT NULL,
    tutor_nombre VARCHAR(50) NOT NULL,
    tutor_apellido VARCHAR(50) NOT NULL,
    tutor_especialidad VARCHAR(100) NOT NULL,
    facultad_nombre VARCHAR(100) NOT NULL,
    facultad_sigla VARCHAR(10) NOT NULL,
    carrera_nombre VARCHAR(100) NOT NULL,
    carrera_sigla VARCHAR(10) NOT NULL,
    materia_nombre VARCHAR(100) NOT NULL,
    materia_sigla VARCHAR(10) NOT NULL,
    gestion_anio INT NOT NULL,
    gestion_fecha_inicio DATE NOT NULL,
    gestion_fecha_fin DATE NOT NULL,
    clasificacion_nombre VARCHAR(100),
    clasificacion_descripcion TEXT,
    defensa_fecha DATE,
    defensa_hora TIME,
    defensa_aula VARCHAR(20),
    user_username VARCHAR(50),
    user_password VARCHAR(255),
    user_tipo VARCHAR(50)
);

CREATE TABLE equipo_1fn (
    id_equipo INT AUTO_INCREMENT PRIMARY KEY,
    id_proyecto INT NOT NULL,
    nombre VARCHAR(100) NOT NULL
);

CREATE TABLE estudiante_1fn (
    id_estudiante INT AUTO_INCREMENT PRIMARY KEY,
    registro VARCHAR(10) NOT NULL UNIQUE,
    nombre VARCHAR(50) NOT NULL,
    apellido VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    id_proyecto INT NOT NULL,
    id_equipo INT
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

CREATE TABLE archivo_1fn (
    id_archivo INT AUTO_INCREMENT PRIMARY KEY,
    id_proyecto INT NOT NULL,
    nombre_archivo VARCHAR(200) NOT NULL,
    ruta VARCHAR(500) NOT NULL,
    tipo VARCHAR(50) NOT NULL,
    fecha_subida DATETIME NOT NULL
);

CREATE TABLE comentario_1fn (
    id_comentario INT AUTO_INCREMENT PRIMARY KEY,
    id_proyecto INT NOT NULL,
    docente_nombre VARCHAR(50) NOT NULL,
    contenido TEXT NOT NULL,
    fecha DATETIME NOT NULL
);

CREATE TABLE alerta_1fn (
    id_alerta INT AUTO_INCREMENT PRIMARY KEY,
    user_username VARCHAR(50) NOT NULL,
    mensaje VARCHAR(300) NOT NULL,
    leido BOOLEAN NOT NULL DEFAULT FALSE,
    fecha DATETIME NOT NULL
);

CREATE TABLE configuracion_1fn (
    id_configuracion INT AUTO_INCREMENT PRIMARY KEY,
    clave VARCHAR(50) NOT NULL UNIQUE,
    valor VARCHAR(200) NOT NULL,
    descripcion TEXT
);

CREATE TABLE auditoria_1fn (
    id_auditoria INT AUTO_INCREMENT PRIMARY KEY,
    user_username VARCHAR(50),
    tabla_afectada VARCHAR(50) NOT NULL,
    id_registro INT,
    accion VARCHAR(20) NOT NULL,
    fecha DATETIME NOT NULL,
    detalle TEXT
);

CREATE TABLE historial_accion_1fn (
    id_historial INT AUTO_INCREMENT PRIMARY KEY,
    id_proyecto INT,
    user_username VARCHAR(50),
    accion VARCHAR(100) NOT NULL,
    fecha DATETIME NOT NULL,
    ip_address VARCHAR(45)
);
```

### Lo que se logró con 1FN

| Problema original | Solución en 1FN |
|-------------------|-----------------|
| Grupos repetitivos | Cada grupo es ahora una tabla independiente |
| Columnas no atómicas | Cada columna almacena un solo valor |
| Sin PK | Cada tabla tiene su clave primaria |

---

## 4. SEGUNDA FORMA NORMAL (2FN)

### Objetivo
Eliminar **dependencias parciales**: atributos no clave que dependen solo de una **parte** de la clave primaria cuando esta es compuesta.

### Dependencias Parciales Identificadas

La única tabla con PK compuesta en 1FN es `proyecto_jurado_1fn`:
- PK = `(id_proyecto, id_docente)`
- `tutor_item`, `tutor_nombre`, `tutor_apellido`, `tutor_especialidad` dependen **solo de `id_docente`**, no del par completo.
- **Esto es una dependencia parcial** y viola 2FN.

Además, en `proyecto_1fn` hay redundancia de datos del tutor, facultad, carrera, materia, etc., aunque al tener PK simple (id_proyecto) no son dependencias parciales sino **transitivas** (se resuelven en 3FN).

### Cambios Realizados

1. Se crea la tabla `docente_2fn` con los datos del docente.
2. En `proyecto_2fn` se reemplazan `tutor_item`, `tutor_nombre`, `tutor_apellido`, `tutor_especialidad` por una FK a `docente_2fn`.
3. En `proyecto_jurado_2fn` se eliminan esos mismos campos y se agregan FK a `docente_2fn`.

### Tablas Resultantes (2FN)

```sql
-- NUEVA: datos del docente ahora son su propia entidad
CREATE TABLE docente_2fn (
    id_docente INT AUTO_INCREMENT PRIMARY KEY,
    item VARCHAR(10) NOT NULL UNIQUE,
    nombre VARCHAR(50) NOT NULL,
    apellido VARCHAR(50) NOT NULL,
    especialidad VARCHAR(100) NOT NULL
);

-- MODIFICADA: tutor_item, nombre, etc. reemplazados por id_tutor FK
CREATE TABLE proyecto_2fn (
    id_proyecto INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(200) NOT NULL,
    descripcion TEXT,
    id_tutor INT NOT NULL,
    estado VARCHAR(20) NOT NULL DEFAULT 'Propuesta',
    fecha_registro DATE NOT NULL,
    facultad_nombre VARCHAR(100) NOT NULL,
    facultad_sigla VARCHAR(10) NOT NULL,
    carrera_nombre VARCHAR(100) NOT NULL,
    carrera_sigla VARCHAR(10) NOT NULL,
    materia_nombre VARCHAR(100) NOT NULL,
    materia_sigla VARCHAR(10) NOT NULL,
    gestion_anio INT NOT NULL,
    gestion_fecha_inicio DATE NOT NULL,
    gestion_fecha_fin DATE NOT NULL,
    clasificacion_nombre VARCHAR(100),
    clasificacion_descripcion TEXT,
    defensa_fecha DATE,
    defensa_hora TIME,
    defensa_aula VARCHAR(20),
    user_username VARCHAR(50),
    user_password VARCHAR(255),
    user_tipo VARCHAR(50),
    CONSTRAINT fk_proyecto_tutor FOREIGN KEY (id_tutor)
        REFERENCES docente_2fn(id_docente)
);

-- SIN CAMBIOS (PK simple, no tiene parciales)
CREATE TABLE equipo_2fn (
    id_equipo INT AUTO_INCREMENT PRIMARY KEY,
    id_proyecto INT NOT NULL,
    nombre VARCHAR(100) NOT NULL
);

-- SIN CAMBIOS
CREATE TABLE estudiante_2fn (
    id_estudiante INT AUTO_INCREMENT PRIMARY KEY,
    registro VARCHAR(10) NOT NULL UNIQUE,
    nombre VARCHAR(50) NOT NULL,
    apellido VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    id_proyecto INT NOT NULL,
    id_equipo INT
);

-- SIN CAMBIOS
CREATE TABLE historial_evaluacion_2fn (
    id_evaluacion INT AUTO_INCREMENT PRIMARY KEY,
    id_proyecto INT NOT NULL,
    tipo_evaluacion VARCHAR(20) NOT NULL,
    nota DECIMAL(5,2) NOT NULL,
    fecha_evaluacion DATE NOT NULL,
    observaciones TEXT
);

-- MODIFICADA: se eliminaron los campos del tutor (dependencia parcial)
CREATE TABLE proyecto_jurado_2fn (
    id_proyecto INT NOT NULL,
    id_docente INT NOT NULL,
    fecha_asignacion DATE NOT NULL,
    PRIMARY KEY (id_proyecto, id_docente),
    CONSTRAINT fk_pj_proyecto FOREIGN KEY (id_proyecto)
        REFERENCES proyecto_2fn(id_proyecto),
    CONSTRAINT fk_pj_docente FOREIGN KEY (id_docente)
        REFERENCES docente_2fn(id_docente)
);

-- SIN CAMBIOS (el resto de tablas)
CREATE TABLE archivo_2fn (...) ;
CREATE TABLE comentario_2fn (...) ;
CREATE TABLE alerta_2fn (...) ;
CREATE TABLE configuracion_2fn (...) ;
CREATE TABLE auditoria_2fn (...) ;
CREATE TABLE historial_accion_2fn (...) ;
```

### Lo que se logró con 2FN

| Problema | Solución |
|----------|----------|
| Dependencia parcial en `proyecto_jurado` | Se creó `docente` como entidad independiente |
| Datos de tutor repetidos | Ahora se referencia por FK, se actualizan 1 sola vez |

---

## 5. TERCERA FORMA NORMAL (3FN)

### Objetivo
Eliminar **dependencias transitivas**: atributos no clave que dependen de **otros atributos no clave**, en lugar de depender directamente de la PK.

### Dependencias Transitivas Identificadas

En `proyecto_2fn` (PK = `id_proyecto`):

| Columna | Depende de | ¿Depende directamente de id_proyecto? |
|---------|-----------|--------------------------------------|
| `titulo` | el proyecto | ✅ Sí |
| `descripcion` | el proyecto | ✅ Sí |
| `id_tutor` | el proyecto | ✅ Sí (es FK, no hay datos del tutor aquí) |
| `estado` | el proyecto | ✅ Sí |
| `fecha_registro` | el proyecto | ✅ Sí |
| `facultad_nombre` | **la facultad** | ❌ No, depende de facultad |
| `facultad_sigla` | **la facultad** | ❌ No |
| `carrera_nombre` | **la carrera** | ❌ No |
| `carrera_sigla` | **la carrera** | ❌ No |
| `materia_nombre` | **la materia** | ❌ No |
| `materia_sigla` | **la materia** | ❌ No |
| `gestion_anio` | **la gestión** | ❌ No |
| `gestion_fecha_inicio` | **la gestión** | ❌ No |
| `gestion_fecha_fin` | **la gestión** | ❌ No |
| `clasificacion_nombre` | **la clasificación** | ❌ No |
| `clasificacion_descripcion` | **la clasificación** | ❌ No |
| `defensa_fecha` | **la defensa** | ❌ No |
| `defensa_hora` | **la defensa** | ❌ No |
| `defensa_aula` | **la defensa** | ❌ No |
| `user_username` | **la cuenta de usuario** | ❌ No |
| `user_password` | **la cuenta de usuario** | ❌ No |
| `user_tipo` | **el tipo de usuario** | ❌ No |

En otras tablas:

| Tabla | Atributo | Dependencia transitiva |
|-------|----------|----------------------|
| `comentario_2fn` | `docente_nombre` | Depende del docente, no del comentario |
| `alerta_2fn` | `user_username` | Depende del usuario, no de la alerta |
| `auditoria_2fn` | `user_username` | Depende del usuario |
| `historial_accion_2fn` | `user_username` | Depende del usuario |

### Cambios Realizados

1. Se crean las tablas: `facultad`, `carrera`, `materia`, `gestion`, `clasificacion`, `defensa`, `tipo_usuario`, `user_account`.
2. En `proyecto_3fn` se reemplazan los textos por FK a estas nuevas tablas.
3. En `comentario_3fn` se cambia `docente_nombre` por `id_docente` FK.
4. En `alerta_3fn`, `auditoria_3fn`, `historial_accion_3fn` se cambia `user_username` por `id_user_account` FK.
5. En `estudiante_3fn` se agrega FK a `carrera`, `user_account`.
6. En `docente_3fn` se agrega FK opcional a `user_account`.

### Tablas Resultantes (3FN) - MODELO FINAL

```sql
-- ============================================
-- TABLAS INDEPENDIENTES (sin FK)
-- ============================================

CREATE TABLE facultad (
    id_facultad INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    sigla VARCHAR(10) NOT NULL UNIQUE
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

CREATE TABLE configuracion (
    id_configuracion INT AUTO_INCREMENT PRIMARY KEY,
    clave VARCHAR(50) NOT NULL UNIQUE,
    valor VARCHAR(200) NOT NULL,
    descripcion TEXT
) ENGINE=InnoDB;

-- ============================================
-- TABLAS CON FK A TABLAS INDEPENDIENTES
-- ============================================

CREATE TABLE carrera (
    id_carrera INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    sigla VARCHAR(10) NOT NULL,
    id_facultad INT NOT NULL,
    CONSTRAINT fk_carrera_facultad FOREIGN KEY (id_facultad)
        REFERENCES facultad(id_facultad)
) ENGINE=InnoDB;

CREATE TABLE materia (
    id_materia INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    sigla VARCHAR(10) NOT NULL UNIQUE,
    id_carrera INT NOT NULL,
    CONSTRAINT fk_materia_carrera FOREIGN KEY (id_carrera)
        REFERENCES carrera(id_carrera)
) ENGINE=InnoDB;

CREATE TABLE user_account (
    id_user_account INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    id_tipo_usuario INT NOT NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_user_tipo FOREIGN KEY (id_tipo_usuario)
        REFERENCES tipo_usuario(id_tipo_usuario)
) ENGINE=InnoDB;

CREATE TABLE docente (
    id_docente INT AUTO_INCREMENT PRIMARY KEY,
    item VARCHAR(10) NOT NULL UNIQUE,
    nombre VARCHAR(50) NOT NULL,
    apellido VARCHAR(50) NOT NULL,
    especialidad VARCHAR(100) NOT NULL,
    id_user_account INT UNIQUE,
    CONSTRAINT fk_docente_user FOREIGN KEY (id_user_account)
        REFERENCES user_account(id_user_account)
) ENGINE=InnoDB;

CREATE TABLE proyecto (
    id_proyecto INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(200) NOT NULL,
    descripcion TEXT,
    id_tutor INT NOT NULL,
    estado ENUM('Propuesta','En Desarrollo','Evaluado','Aprobado','Rechazado')
        NOT NULL DEFAULT 'Propuesta',
    fecha_registro DATE NOT NULL,
    id_materia INT,
    id_gestion INT NOT NULL,
    id_clasificacion INT,
    CONSTRAINT fk_proyecto_tutor FOREIGN KEY (id_tutor)
        REFERENCES docente(id_docente),
    CONSTRAINT fk_proyecto_materia FOREIGN KEY (id_materia)
        REFERENCES materia(id_materia),
    CONSTRAINT fk_proyecto_gestion FOREIGN KEY (id_gestion)
        REFERENCES gestion(id_gestion),
    CONSTRAINT fk_proyecto_clasificacion FOREIGN KEY (id_clasificacion)
        REFERENCES clasificacion(id_clasificacion)
) ENGINE=InnoDB;

CREATE TABLE defensa (
    id_defensa INT AUTO_INCREMENT PRIMARY KEY,
    id_proyecto INT NOT NULL,
    fecha DATE NOT NULL,
    hora TIME NOT NULL,
    aula VARCHAR(20) NOT NULL,
    CONSTRAINT fk_defensa_proyecto FOREIGN KEY (id_proyecto)
        REFERENCES proyecto(id_proyecto)
) ENGINE=InnoDB;

CREATE TABLE equipo (
    id_equipo INT AUTO_INCREMENT PRIMARY KEY,
    id_proyecto INT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    CONSTRAINT fk_equipo_proyecto FOREIGN KEY (id_proyecto)
        REFERENCES proyecto(id_proyecto)
) ENGINE=InnoDB;

CREATE TABLE estudiante (
    id_estudiante INT AUTO_INCREMENT PRIMARY KEY,
    registro VARCHAR(10) NOT NULL UNIQUE,
    nombre VARCHAR(50) NOT NULL,
    apellido VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    id_proyecto INT,
    id_carrera INT NOT NULL,
    id_equipo INT,
    id_user_account INT UNIQUE,
    CONSTRAINT fk_estudiante_proyecto FOREIGN KEY (id_proyecto)
        REFERENCES proyecto(id_proyecto),
    CONSTRAINT fk_estudiante_carrera FOREIGN KEY (id_carrera)
        REFERENCES carrera(id_carrera),
    CONSTRAINT fk_estudiante_equipo FOREIGN KEY (id_equipo)
        REFERENCES equipo(id_equipo),
    CONSTRAINT fk_estudiante_user FOREIGN KEY (id_user_account)
        REFERENCES user_account(id_user_account)
) ENGINE=InnoDB;

CREATE TABLE historial_evaluacion (
    id_evaluacion INT AUTO_INCREMENT PRIMARY KEY,
    id_proyecto INT NOT NULL,
    tipo_evaluacion ENUM('Perfil','Primer Avance','Segundo Avance','Defensa Final')
        NOT NULL,
    nota DECIMAL(5,2) NOT NULL,
    fecha_evaluacion DATE NOT NULL,
    observaciones TEXT,
    CONSTRAINT chk_nota CHECK (nota >= 0 AND nota <= 100),
    CONSTRAINT fk_evaluacion_proyecto FOREIGN KEY (id_proyecto)
        REFERENCES proyecto(id_proyecto)
) ENGINE=InnoDB;

CREATE TABLE proyecto_jurado (
    id_proyecto INT NOT NULL,
    id_docente INT NOT NULL,
    fecha_asignacion DATE NOT NULL,
    PRIMARY KEY (id_proyecto, id_docente),
    CONSTRAINT fk_jurado_proyecto FOREIGN KEY (id_proyecto)
        REFERENCES proyecto(id_proyecto),
    CONSTRAINT fk_jurado_docente FOREIGN KEY (id_docente)
        REFERENCES docente(id_docente)
) ENGINE=InnoDB;

CREATE TABLE archivo (
    id_archivo INT AUTO_INCREMENT PRIMARY KEY,
    id_proyecto INT NOT NULL,
    nombre_archivo VARCHAR(200) NOT NULL,
    ruta VARCHAR(500) NOT NULL,
    tipo VARCHAR(50) NOT NULL,
    fecha_subida DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_archivo_proyecto FOREIGN KEY (id_proyecto)
        REFERENCES proyecto(id_proyecto)
) ENGINE=InnoDB;

CREATE TABLE comentario (
    id_comentario INT AUTO_INCREMENT PRIMARY KEY,
    id_proyecto INT NOT NULL,
    id_docente INT NOT NULL,
    contenido TEXT NOT NULL,
    fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_comentario_proyecto FOREIGN KEY (id_proyecto)
        REFERENCES proyecto(id_proyecto),
    CONSTRAINT fk_comentario_docente FOREIGN KEY (id_docente)
        REFERENCES docente(id_docente)
) ENGINE=InnoDB;

CREATE TABLE alerta (
    id_alerta INT AUTO_INCREMENT PRIMARY KEY,
    id_user_account INT NOT NULL,
    mensaje VARCHAR(300) NOT NULL,
    leido BOOLEAN NOT NULL DEFAULT FALSE,
    fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_alerta_user FOREIGN KEY (id_user_account)
        REFERENCES user_account(id_user_account)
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
        REFERENCES user_account(id_user_account)
) ENGINE=InnoDB;

CREATE TABLE historial_accion (
    id_historial INT AUTO_INCREMENT PRIMARY KEY,
    id_proyecto INT,
    id_user_account INT,
    accion VARCHAR(100) NOT NULL,
    fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ip_address VARCHAR(45),
    CONSTRAINT fk_historial_proyecto FOREIGN KEY (id_proyecto)
        REFERENCES proyecto(id_proyecto),
    CONSTRAINT fk_historial_user FOREIGN KEY (id_user_account)
        REFERENCES user_account(id_user_account)
) ENGINE=InnoDB;
```

---

## 7. RESUMEN FINAL

### Tabla Comparativa

| Etapa | Cantidad de Tablas | Cambios Realizados |
|-------|-------------------|-------------------|
| **Original** | 1 | Tabla única desnormalizada con grupos repetitivos y redundancia |
| **1FN** | 11 | Grupos repetitivos separados en tablas; columnas atómicas; PKs definidas |
| **2FN** | 12 | Se creó `docente` para eliminar dependencia parcial en `proyecto_jurado` |
| **3FN** | 20 | Se crearon `facultad`,`carrera`,`materia`,`gestion`,`clasificacion`,`defensa`,`tipo_usuario`,`user_account` para eliminar dependencias transitivas |

### Redundancias Eliminadas

- **Datos del tutor**: Ya no se repiten en cada proyecto ni en `proyecto_jurado`. Se almacenan una sola vez en `docente` y se referencian por FK.
- **Datos de facultad/carrera/materia**: Ya no se copian en cada proyecto. Cada entidad tiene su propia tabla.
- **Datos de gestión y clasificación**: Igual que arriba, ahora son tablas independientes.
- **Nombre de docente en comentarios**: Se reemplazó por FK a `docente`.
- **Username en alertas/auditoría**: Se reemplazó por FK a `user_account`.
- **Datos de defensa**: Ya no están incrustados en proyecto, tienen su propia tabla `defensa`.

### Ventajas del Nuevo Diseño

1. **Integridad de datos**
   - Las FK evitan datos huérfanos (no se puede asignar un proyecto a un tutor que no existe).
   - Las restricciones `UNIQUE` evitan duplicados (item de docente, registro de estudiante, etc.).
   - Los `CHECK` y `ENUM` restringen valores válidos (nota entre 0 y 100, estados predefinidos).

2. **Mantenimiento**
   - Si un docente cambia de especialidad, se actualiza **1 fila** en `docente`, no N filas en `proyecto`.
   - Si una facultad cambia de nombre, se actualiza **1 fila** en `facultad`.
   - Agregar un nuevo tipo de evaluación o estado de proyecto es trivial.

3. **Flexibilidad**
   - Un proyecto puede tener **muchos** estudiantes, evaluaciones, archivos, comentarios (no limitado a 2 o 3 como en la tabla original).
   - Se pueden agregar nuevos atributos a cualquier entidad sin afectar a las demás.

4. **Rendimiento**
   - Consultas más específicas: si solo se necesitan los nombres de los docentes, se consulta solo `docente`, no toda la tabla gigante.
   - Índices en PKs y FKs optimizan los JOINs.
   - Menor uso de memoria al no repetir datos.

5. **Eliminación de anomalías**
   - **Inserción**: se puede insertar un docente sin tener que crear un proyecto.
   - **Actualización**: un cambio en datos del docente no requiere actualizar múltiples proyectos.
   - **Eliminación**: se puede eliminar un proyecto sin perder los datos del tutor o estudiantes.

### Nota sobre 4FN y 5FN

**Cuarta Forma Normal (4FN)**: No aplica porque no existen dependencias multivaluadas en el modelo. Las relaciones N:M (como proyecto ↔ jurado) se resuelven con tablas puente (`proyecto_jurado`), lo cual es la forma correcta de evitar dependencias multivaluadas.

**Quinta Forma Normal (5FN)**: No aplica porque no hay dependencias de join que requieran descomposición adicional. Todas las relaciones son binarias y están correctamente modeladas.
