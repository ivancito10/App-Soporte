# Modelos de Base de Datos y Diccionario de Datos - Sistema SIGHO V2

## Módulo de Soporte Técnico (App de Soporte)

**Versión No:** 1\
**Fecha:** Diciembre 2026\
**Departamento:** Departamento de Tecnologías de Información y Comunicación\
**Institución:** Seguro Social Universitario La Paz (SSU La Paz)

---

## Índice

* [1. Introducción](#1-introducci%C3%B3n)
  * [1.1. Propósito](#11-prop%C3%B3sito)
  * [1.2. Alcance](#12-alcance)
  * [1.3. Definiciones y Acrónimos](#13-definiciones-y-acr%C3%B3nimos)
* [2. Modelo Entidad - Relación](#2-modelo-entidad---relaci%C3%B3n)
* [3. Modelo Relacional](#3-modelo-relacional)
* [4. Diccionario de Datos](#4-diccionario-de-datos)
  * [4.1. Esquema Soporte](#41-esquema-soporte)
    * [4.1.1. Tabla Solicitudes de Soporte (`soporte.soporte_solicitudes`)](#411-tabla-solicitudes-de-soporte-soportesoporte_solicitudes)
    * [4.1.2. Tabla Ítems de Solicitud (`soporte.soporte_solicitud_items`)](#412-tabla-%C3%ADtems-de-solicitud-soportesoporte_solicitud_items)
    * [4.1.3. Tabla Tipos de Soporte (`soporte.soporte_tipos`)](#413-tabla-tipos-de-soporte-soportesoporte_tipos)
    * [4.1.4. Tabla Opciones de Tipos de Soporte (`soporte.soporte_tipo_opciones`)](#414-tabla-opciones-de-tipos-de-soporte-soportesoporte_tipo_opciones)
    * [4.1.5. Tabla Adjuntos de Solicitud (`soporte.soporte_solicitud_adjuntos`)](#415-tabla-adjuntos-de-solicitud-soportesoporte_solicitud_adjuntos)
    * [4.1.6. Tabla Asignaciones de Soporte (`soporte.soporte_asignaciones`)](#416-tabla-asignaciones-de-soporte-soportesoporte_asignaciones)
    * [4.1.7. Tabla Reasignaciones y Derivaciones (`soporte.soporte_reasignaciones`)](#417-tabla-reasignaciones-y-derivaciones-soportesoporte_reasignaciones)
    * [4.1.8. Tabla Re-solicitudes / Insistencias (`soporte.soporte_re_solicitudes`)](#418-tabla-re-solicitudes--insistencias-soportesoporte_re_solicitudes)
    * [4.1.9. Tabla Archivos de Actas (`soporte.soporte_archivos_actas`)](#419-tabla-archivos-de-actas-soportesoporte_archivos_actas)
    * [4.1.10. Tabla Calificaciones de Atención (`soporte.soporte_calificaciones`)](#4110-tabla-calificaciones-de-atenci%C3%B3n-soportesoporte_calificaciones)
    * [4.1.11. Tabla Contadores Diarios de Tickets (`soporte.soporte_contadores_diarios`)](#4111-tabla-contadores-diarios-de-tickets-soportesoporte_contadores_diarios)
    * [4.1.12. Tabla Notificaciones (`soporte.soporte_notificaciones`)](#4112-tabla-notificaciones-soportesoporte_notificaciones)
    * [4.1.13. Tabla Tokens FCM (`soporte.soporte_fcm_tokens`)](#4113-tabla-tokens-fcm-soportesoporte_fcm_tokens)
    * [4.1.14. Tabla Roles de Usuarios de Soporte (`soporte.soportes_usuarios_roles`)](#4114-tabla-roles-de-usuarios-de-soporte-soportesoportes_usuarios_roles)
  * [4.2. Tablas Institucionales Referenciadas (Interacción Transversal)](#42-tablas-institucionales-referenciadas-interacci%C3%B3n-transversal)
    * [4.2.1. Tabla Usuarios (`administracion.users`)](#421-tabla-usuarios-administracionusers)
    * [4.2.2. Tabla Persona (`administracion.persona`)](#422-tabla-persona-administracionpersona)
    * [4.2.3. Tabla Sedes (`plataforma.sedes`)](#423-tabla-sedes-plataformasedes)
    * [4.2.4. Tabla Consultorio (`plataforma.consultorio`)](#424-tabla-consultorio-plataformaconsultorio)

---

# 1. Introducción

El presente documento constituye la especificación técnica y estructural de la base de datos correspondiente al **Módulo de Soporte Técnico (App de Soporte)** del sistema **SIGHO V2**. Su objetivo primordial es proveer una descripción detallada, formal y normalizada de la arquitectura de datos, entidades, atributos, dominios y restricciones implementadas sobre el motor de base de datos relacional **PostgreSQL**.

Esta documentación técnica está dirigida al equipo de desarrollo de software, administradores de bases de datos (DBAs) y personal técnico del Seguro Social Universitario (**SSU La Paz**), sirviendo como instrumento de referencia para el mantenimiento, auditoría, extensión y aseguramiento de la integridad de los procesos de recepción de solicitudes, asignación a técnicos, seguimiento de tiempos de atención, trazabilidad de derivaciones, actas de conformidad, calificaciones de servicio y notificaciones push/web.

## 1.1. Propósito

El propósito de este documento es definir formalmente la estructura lógica y técnica de la base de datos que sustenta los procesos de la **App de Soporte** (Backend NestJS y Frontend Móvil/Web React Native Expo) en el sistema SIGHO V2, detallando de forma exhaustiva el esquema `soporte` y su interoperabilidad con las tablas institucionales de los esquemas `administracion` y `plataforma`.

Los objetivos específicos son:

* **Documentar exhaustivamente la estructura relacional:** Catalogar de forma técnica todas las tablas, columnas, tipos de datos, longitudes, llaves primarias, llaves foráneas, valores por defecto y restricciones del módulo de soporte técnico.
* **Facilitar el soporte, mantenimiento y auditoría técnica:** Ofrecer a los desarrolladores y DBAs una guía confiable que agilice la resolución de incidencias, optimización de consultas SQL, generación de reportes en Excel y auditoría de tiempos de respuesta (SLA).
* **Garantizar la consistencia e integridad referencial:** Transparentar las reglas de integridad física (claves foráneas, bloqueo transaccional en asignaciones concurrentes, restricciones `NOT NULL` y `UNIQUE`) aplicadas para evitar asignaciones duplicadas, tickets huérfanos o estados inconsistentes.
* **Establecer una base de conocimiento para la interoperabilidad:** Describir con exactitud cómo el esquema `soporte` consume la identidad de funcionarios (`administracion.users`, `administracion.persona`) y la estructura física de edificios y consultorios (`plataforma.sedes`, `plataforma.consultorio`).

## 1.2. Alcance

El alcance de este documento abarca la especificación estructural de los datos implementados para los cuatro roles operativos de la App de Soporte:

* **Usuario Solicitante:** Registro de solicitudes de soporte técnico (con selección híbrida de sede/piso, oficina o consultorio, categoría/subopción del problema y fotografía adjunta), seguimiento en tiempo real, envío de insistencias (re-solicitudes) y calificación de la atención recibida.
* **Operador de Mesa de Ayuda:** Monitoreo en vivo de tiempos de espera, asignación y reasignación de tickets a técnicos con prioridad e indicaciones, recepción de alertas de insistencia, consulta de historial de técnicos involucrados y exportación de reportes a Excel (`.xlsx`).
* **Técnico de Soporte:** Recepción de asignaciones, registro de soportes presenciales/manuales, marcación de trayecto georreferenciado (en camino / llegada con latitud y longitud), puesta en proceso, derivación a otro técnico, carga de actas de conformidad y exportación de historial personal.
* **Administrador de Soporte:** Gestión multi-rol de funcionarios (`USUARIO`, `OPERADOR`, `TECNICO`, `ADMINISTRADOR`) y administración del catálogo dinámico de opciones por tipo de soporte.

El documento integra:

* **Modelo Entidad-Relación (MER):** Representación conceptual de los flujos de atención y trazabilidad de tickets.
* **Modelo Relacional:** Especificación de tablas, llaves primarias, llaves foráneas y cardinalidades en PostgreSQL.
* **Diccionario de Datos:** Fichas técnicas normalizadas de **18 tablas** (**14 tablas** propias del esquema `soporte` y **4 tablas** institucionales referenciadas).

## 1.3. Definiciones y Acrónimos

| Término / Acrónimo | Definición |
| :--- | :--- |
| **SIGHO V2** | Sistema de Gestión Hospitalaria, Versión 2. Plataforma informática integral del Seguro Social Universitario (SSU La Paz). |
| **PostgreSQL** | Motor de base de datos relacional y transaccional utilizado para el almacenamiento persistente de los datos institucionales. |
| **DBA** | *Database Administrator* (Administrador de Base de Datos). Profesional encargado de la administración, monitoreo, rendimiento e integridad de la base de datos. |
| **PK** | *Primary Key* (Clave Primaria). Atributo o conjunto de atributos que identifica de manera única e inequívoca un registro en una tabla. |
| **FK** | *Foreign Key* (Clave Foránea). Atributo que establece una relación de integridad referencial entre dos tablas mediante la referencia a una clave primaria. |
| **UK / UNIQUE** | Restricción de unicidad que impide valores duplicados en una columna o combinación de columnas. |
| **NULL / NOT NULL** | Restricciones de columna que indican si un atributo admite valores ausentes/indefinidos o si requiere un valor obligatorio. |
| **FCM** | *Firebase Cloud Messaging*. Servicio de mensajería push utilizado para notificar en tiempo real a los dispositivos móviles Android/iOS. |
| **SLA / Tiempos de Atención** | Indicadores de tiempo medidos desde la creación del ticket hasta la asignación, inicio de atención en proceso y finalización. |
| **ORM** | *Object-Relational Mapping*. Mecanismo de persistencia utilizado en el backend NestJS (TypeORM) junto con consultas SQL transaccionales parametrizadas. |

---

# 2. Modelo Entidad - Relación

Este apartado presenta la representación conceptual del **Módulo de Soporte Técnico (App de Soporte)**. A través del Diagrama Entidad-Relación, se modelan visualmente las entidades principales y sus relaciones funcionales antes de detallar su estructura física.

### Descripción Conceptual del Dominio

El modelo conceptual se articula en cuatro ejes operativos:

1. **Identidad, Seguridad y Ubicación Institucional:** Cada `PERSONA` se vincula con un `USUARIO` autenticado del sistema, el cual puede tener uno o más roles en `SOPORTE_ROL_USUARIO`, dispositivos vinculados en `SOPORTE_FCM_TOKEN` y avisos persistentes en `SOPORTE_NOTIFICACION`. Las ubicaciones físicas se asisten mediante el catálogo de `SEDE` y `CONSULTORIO`.
2. **Registro de Tickets y Evidencias:** Un `USUARIO` genera una `SOPORTE_SOLICITUD` (con código diario correlativo respaldado por `SOPORTE_CONTADOR_DIARIO`), compuesta por uno o más problemas en `SOPORTE_SOLICITUD_ITEM`, clasificados por `SOPORTE_TIPO` y `SOPORTE_TIPO_OPCION`. Opcionalmente adjunta imágenes en `SOPORTE_SOLICITUD_ADJUNTO` y puede registrar alertas de demora en `SOPORTE_RE_SOLICITUD`.
3. **Asignación, Seguimiento y Trazabilidad Técnica:** Cada ítem es asignado mediante `SOPORTE_ASIGNACION` por un operador a un técnico, registrando tiempos de espera, trayecto GPS (en camino / llegada), inicio y fin. Si el caso se transfiere, queda trazado en `SOPORTE_REASIGNACION`.
4. **Cierre, Conformidad y Evaluación:** Al concluir el soporte, el técnico adjunta el respaldo documental en `SOPORTE_ARCHIVO_ACTA` y el usuario solicitante evalúa la calidad del servicio en `SOPORTE_CALIFICACION`.

```mermaid
erDiagram
    USUARIO ||--o{ SOPORTE_SOLICITUD : "registra"
    USUARIO ||--o{ SOPORTE_ROL_USUARIO : "posee roles"
    USUARIO ||--o{ SOPORTE_FCM_TOKEN : "vincula dispositivos"
    USUARIO ||--o{ SOPORTE_NOTIFICACION : "recibe avisos"
    PERSONA ||--o| USUARIO : "identifica a"

    SEDE ||--o{ CONSULTORIO : "agrupa"

    SOPORTE_SOLICITUD ||--|{ SOPORTE_SOLICITUD_ITEM : "contiene problemas"
    SOPORTE_SOLICITUD ||--o{ SOPORTE_SOLICITUD_ADJUNTO : "adjunta evidencias"
    SOPORTE_SOLICITUD ||--o{ SOPORTE_RE_SOLICITUD : "recibe insistencias"
    SOPORTE_SOLICITUD ||--o| SOPORTE_CALIFICACION : "es evaluada en"
    SOPORTE_CONTADOR_DIARIO ||..o{ SOPORTE_SOLICITUD : "genera codigo correlativo"

    SOPORTE_TIPO ||--o{ SOPORTE_TIPO_OPCION : "clasifica subopciones"
    SOPORTE_TIPO ||--o{ SOPORTE_SOLICITUD_ITEM : "categoriza"

    SOPORTE_SOLICITUD_ITEM ||--o{ SOPORTE_ASIGNACION : "se asigna mediante"
    USUARIO ||--o{ SOPORTE_ASIGNACION : "atiende como tecnico"
    USUARIO ||--o{ SOPORTE_ASIGNACION : "asigna como operador"

    SOPORTE_ASIGNACION ||--o{ SOPORTE_REASIGNACION : "registra derivaciones"
    SOPORTE_ASIGNACION ||--o{ SOPORTE_ARCHIVO_ACTA : "respalda con actas"
    SOPORTE_ASIGNACION ||--o| SOPORTE_CALIFICACION : "recibe calificacion"
```
*Figura 2.1. Diagrama Entidad - Relación (MER) - App de Soporte Técnico*

---

# 3. Modelo Relacional

En esta sección se traduce el modelo conceptual a la estructura lógica física implementada en **PostgreSQL**, especificando tablas, tipos de datos, llaves primarias (*Primary Keys*), llaves foráneas (*Foreign Keys*) y cardinalidades entre los esquemas `soporte`, `administracion` y `plataforma`.

```mermaid
erDiagram
    ADMINISTRACION_PERSONA {
        integer id PK
        varchar ci
        varchar complemento
        varchar nombres
        varchar p_apellido
        varchar s_apellido
        varchar clave_unica UK
    }

    ADMINISTRACION_USERS {
        bigint id PK
        varchar name
        varchar email UK
        varchar password
        boolean estado
        integer id_persona FK
        timestamp last_login_at
    }

    PLATAFORMA_SEDES {
        integer id PK
        varchar ubicacion
        varchar piso
        integer id_residencia
    }

    PLATAFORMA_CONSULTORIO {
        integer id PK
        varchar numero_consultorio
        integer id_sedes FK
        boolean estado
    }

    SOPORTE_SOPORTES_USUARIOS_ROLES {
        bigint id_usuario FK
        varchar rol_soporte
        boolean estado
    }

    SOPORTE_SOPORTE_FCM_TOKENS {
        integer id PK
        bigint id_usuario FK
        varchar token_dispositivo
        varchar plataforma
        timestamp created_at
    }

    SOPORTE_SOPORTE_NOTIFICACIONES {
        bigint id PK
        bigint id_usuario FK
        varchar titulo
        text mensaje
        jsonb datos
        boolean leida
        timestamptz creado_en
        timestamptz leida_en
    }

    SOPORTE_SOPORTE_CONTADORES_DIARIOS {
        date fecha PK
        integer ultimo_numero
    }

    SOPORTE_SOPORTE_TIPOS {
        integer id PK
        varchar nombre
        boolean estado
        timestamp created_at
        timestamp updated_at
    }

    SOPORTE_SOPORTE_TIPO_OPCIONES {
        bigint id PK
        integer id_tipo_soporte FK
        varchar nombre
        boolean estado
        timestamp created_at
        timestamp updated_at
    }

    SOPORTE_SOPORTE_SOLICITUDES {
        integer id PK
        bigint id_usuario FK
        varchar codigo_ticket
        varchar piso
        varchar oficina
        varchar consultorio
        varchar estado
        varchar prioridad
        boolean es_manual
        varchar solicitante_manual
        timestamp created_at
        timestamp updated_at
    }

    SOPORTE_SOPORTE_SOLICITUD_ITEMS {
        integer id PK
        integer id_solicitud FK
        integer id_tipo_soporte FK
        text descripcion
        timestamp created_at
    }

    SOPORTE_SOPORTE_SOLICITUD_ADJUNTOS {
        bigint id PK
        integer id_solicitud FK
        varchar nombre_archivo
        text ruta_url
        varchar tipo_mime
        timestamp created_at
    }

    SOPORTE_SOPORTE_RE_SOLICITUDES {
        integer id PK
        integer id_solicitud FK
        text motivo
        timestamp fecha
    }

    SOPORTE_SOPORTE_ASIGNACIONES {
        integer id PK
        integer id_solicitud_item FK
        bigint id_soporte FK
        bigint id_asignado_por FK
        timestamp fecha_asignacion
        timestamp fecha_inicio
        timestamp fecha_fin
        varchar estado
        varchar prioridad
        text observacion
        text instrucciones_tecnico
        timestamp fecha_en_camino
        double latitud_en_camino
        double longitud_en_camino
        timestamp fecha_llegada
        double latitud_llegada
        double longitud_llegada
    }

    SOPORTE_SOPORTE_REASIGNACIONES {
        integer id PK
        integer id_asignacion FK
        bigint id_de_soporte FK
        bigint id_a_soporte FK
        text justificacion
        varchar rol_derivacion
        timestamp fecha
    }

    SOPORTE_SOPORTE_ARCHIVOS_ACTAS {
        integer id PK
        integer id_asignacion FK
        varchar nombre_archivo
        text ruta_url
        varchar tipo_mime
        timestamp created_at
    }

    SOPORTE_SOPORTE_CALIFICACIONES {
        bigint id PK
        integer id_solicitud FK
        integer id_asignacion FK
        bigint id_usuario FK
        bigint id_tecnico FK
        varchar calificacion
        text comentario
        timestamptz created_at
    }

    ADMINISTRACION_PERSONA ||--o| ADMINISTRACION_USERS : "id_persona"
    PLATAFORMA_SEDES ||--o{ PLATAFORMA_CONSULTORIO : "id_sedes"
    ADMINISTRACION_USERS ||--o{ SOPORTE_SOPORTES_USUARIOS_ROLES : "id_usuario"
    ADMINISTRACION_USERS ||--o{ SOPORTE_SOPORTE_FCM_TOKENS : "id_usuario"
    ADMINISTRACION_USERS ||--o{ SOPORTE_SOPORTE_NOTIFICACIONES : "id_usuario"
    ADMINISTRACION_USERS ||--o{ SOPORTE_SOPORTE_SOLICITUDES : "id_usuario"

    SOPORTE_SOPORTE_TIPOS ||--o{ SOPORTE_SOPORTE_TIPO_OPCIONES : "id_tipo_soporte"
    SOPORTE_SOPORTE_TIPOS ||--o{ SOPORTE_SOPORTE_SOLICITUD_ITEMS : "id_tipo_soporte"

    SOPORTE_SOPORTE_SOLICITUDES ||--|{ SOPORTE_SOPORTE_SOLICITUD_ITEMS : "id_solicitud"
    SOPORTE_SOPORTE_SOLICITUDES ||--o{ SOPORTE_SOPORTE_SOLICITUD_ADJUNTOS : "id_solicitud"
    SOPORTE_SOPORTE_SOLICITUDES ||--o{ SOPORTE_SOPORTE_RE_SOLICITUDES : "id_solicitud"
    SOPORTE_SOPORTE_SOLICITUDES ||--o| SOPORTE_SOPORTE_CALIFICACIONES : "id_solicitud"

    SOPORTE_SOPORTE_SOLICITUD_ITEMS ||--o{ SOPORTE_SOPORTE_ASIGNACIONES : "id_solicitud_item"
    ADMINISTRACION_USERS ||--o{ SOPORTE_SOPORTE_ASIGNACIONES : "id_soporte / id_asignado_por"
    SOPORTE_SOPORTE_ASIGNACIONES ||--o{ SOPORTE_SOPORTE_REASIGNACIONES : "id_asignacion"
    SOPORTE_SOPORTE_ASIGNACIONES ||--o{ SOPORTE_SOPORTE_ARCHIVOS_ACTAS : "id_asignacion"
    SOPORTE_SOPORTE_ASIGNACIONES ||--o| SOPORTE_SOPORTE_CALIFICACIONES : "id_asignacion"
```
*Figura 3.1. Modelo Relacional - Esquemas `soporte`, `administracion` y `plataforma`*

---

# 4. Diccionario de Datos

El Diccionario de Datos constituye el catálogo técnico y detallado de la base de datos para el **Módulo de Soporte Técnico (App de Soporte)** en SIGHO V2. Toda la información fue verificada directamente sobre las definiciones físicas del motor **PostgreSQL** (`sighov2`).

## 4.1. Esquema Soporte

### 4.1.1. Tabla Solicitudes de Soporte (`soporte.soporte_solicitudes`)

Cabecera principal de cada ticket de soporte técnico generado desde la aplicación (por un usuario) o registrado de forma presencial/manual por un técnico.

| Atributo / Columna | Tipo de Dato | Longitud | PK / FK | Restricciones / Constraints | Descripción Funcional |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id` | INTEGER | — | PK | NOT NULL, Autoincremental | Identificador numérico único de la solicitud de soporte. |
| `id_usuario` | BIGINT | — | FK | NOT NULL, Referencia a `administracion.users.id` | Identificador del funcionario que registra el ticket (o del técnico en soportes manuales). |
| `codigo_ticket` | VARCHAR | 24 | — | NOT NULL | Código correlativo diario institucional del ticket (ej. `SOP-20261230-001`). |
| `piso` | VARCHAR | 50 | — | — | Piso y/o sede donde se requiere la atención técnica (ej. `PISO 10 (AV. 6 DE AGOSTO)`). |
| `oficina` | VARCHAR | 100 | — | — | Oficina o área administrativa donde se presenta el incidente. |
| `consultorio` | VARCHAR | 100 | — | — | Consultorio médico o sala específica asociada al incidente (opcional). |
| `estado` | VARCHAR | 50 | — | Default: `'PENDIENTE'` | Estado del ciclo de vida del ticket: `'PENDIENTE'`, `'ASIGNADA'`, `'EN_PROCESO'`, `'FINALIZADA'`. |
| `prioridad` | VARCHAR | 20 | — | Default: `'NORMAL'` | Nivel de prioridad general de atención (`'BAJA'`, `'MEDIA'`, `'NORMAL'`, `'ALTA'`, `'URGENTE'`). |
| `es_manual` | BOOLEAN | — | — | NOT NULL, Default: `FALSE` | Indica si el ticket fue registrado manualmente por un técnico tras solicitud verbal (`TRUE`) o desde la app (`FALSE`). |
| `solicitante_manual` | VARCHAR | 180 | — | — | Nombre del funcionario que solicitó el soporte presencial cuando `es_manual = TRUE`. |
| `created_at` | TIMESTAMP | — | — | Default: `CURRENT_TIMESTAMP` | Fecha y hora exacta de creación de la solicitud (base para el tiempo sin asignar). |
| `updated_at` | TIMESTAMP | — | — | Default: `CURRENT_TIMESTAMP` | Fecha y hora de la última actualización del estado o datos del ticket. |

### 4.1.2. Tabla Ítems de Solicitud (`soporte.soporte_solicitud_items`)

Detalle de los problemas específicos reportados dentro de una solicitud de soporte (permite reportar uno o múltiples incidentes por ticket).

| Atributo / Columna | Tipo de Dato | Longitud | PK / FK | Restricciones / Constraints | Descripción Funcional |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id` | INTEGER | — | PK | NOT NULL, Autoincremental | Identificador único del ítem o problema reportado. |
| `id_solicitud` | INTEGER | — | FK | NOT NULL, Clave foránea (`soporte.soporte_solicitudes.id`) | Enlace a la solicitud cabecera a la que pertenece el problema. |
| `id_tipo_soporte` | INTEGER | — | FK | NOT NULL, Clave foránea (`soporte.soporte_tipos.id`) | Categoría técnica del problema (Hardware, Sistemas, Ofimática, Redes). |
| `descripcion` | TEXT | — | — | — | Descripción detallada del fallo o requerimiento ingresado por el usuario. |
| `created_at` | TIMESTAMP | — | — | Default: `CURRENT_TIMESTAMP` | Fecha y hora de registro del problema dentro del ticket. |

### 4.1.3. Tabla Tipos de Soporte (`soporte.soporte_tipos`)

Catálogo maestro de categorías principales de soporte técnico ofrecidas por el Departamento de TIC.

| Atributo / Columna | Tipo de Dato | Longitud | PK / FK | Restricciones / Constraints | Descripción Funcional |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id` | INTEGER | — | PK | NOT NULL, Autoincremental | Identificador único de la categoría de soporte. |
| `nombre` | VARCHAR | 255 | — | NOT NULL | Nombre oficial de la categoría (ej. `Problema de Hardware`, `Sistemas Institucionales`, `Programas y ofimáticas`, `Redes e Internet`). |
| `estado` | BOOLEAN | — | — | Default: `TRUE` | Estado operativo de la categoría (`TRUE`: Habilitada, `FALSE`: Inactiva). |
| `created_at` | TIMESTAMP | — | — | Default: `CURRENT_TIMESTAMP` | Fecha y hora de creación de la categoría. |
| `updated_at` | TIMESTAMP | — | — | Default: `CURRENT_TIMESTAMP` | Fecha y hora de la última modificación. |

### 4.1.4. Tabla Opciones de Tipos de Soporte (`soporte.soporte_tipo_opciones`)

Catálogo configurable de subopciones o equipos/servicios frecuentes asociados a cada categoría de soporte, administrable por el rol Administrador.

| Atributo / Columna | Tipo de Dato | Longitud | PK / FK | Restricciones / Constraints | Descripción Funcional |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id` | BIGINT | — | PK | NOT NULL | Identificador único de la subopción de soporte. |
| `id_tipo_soporte` | INTEGER | — | FK | NOT NULL, UNIQUE (compuesto con `nombre`), Clave foránea (`soporte.soporte_tipos.id`) | Categoría padre a la que pertenece la subopción. |
| `nombre` | VARCHAR | 120 | — | NOT NULL, UNIQUE (compuesto con `id_tipo_soporte`) | Etiqueta de la subopción seleccionable (ej. `Impresora`, `Monitor`, `Excel / Word`, `Wi-Fi`). |
| `estado` | BOOLEAN | — | — | NOT NULL, Default: `TRUE` | Indica si la subopción está visible y habilitada en el formulario de nueva solicitud. |
| `created_at` | TIMESTAMP | — | — | NOT NULL, Default: `CURRENT_TIMESTAMP` | Fecha y hora de creación de la subopción. |
| `updated_at` | TIMESTAMP | — | — | NOT NULL, Default: `CURRENT_TIMESTAMP` | Fecha y hora de última modificación o cambio de estado. |

### 4.1.5. Tabla Adjuntos de Solicitud (`soporte.soporte_solicitud_adjuntos`)

Almacena las imágenes o fotografías de evidencia que el usuario adjunta al momento de reportar un problema.

| Atributo / Columna | Tipo de Dato | Longitud | PK / FK | Restricciones / Constraints | Descripción Funcional |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id` | BIGINT | — | PK | NOT NULL | Identificador único del archivo adjunto. |
| `id_solicitud` | INTEGER | — | FK | NOT NULL, Clave foránea (`soporte.soporte_solicitudes.id`) | Solicitud de soporte a la que corresponde la imagen adjunta. |
| `nombre_archivo` | VARCHAR | 255 | — | NOT NULL | Nombre original o normalizado del archivo almacenado. |
| `ruta_url` | TEXT | — | — | NOT NULL | Ruta relativa o URL pública de acceso al archivo en el servidor. |
| `tipo_mime` | VARCHAR | 120 | — | NOT NULL | Tipo MIME del archivo adjunto (ej. `image/jpeg`, `image/png`). |
| `created_at` | TIMESTAMP | — | — | NOT NULL, Default: `CURRENT_TIMESTAMP` | Fecha y hora de carga de la evidencia. |

### 4.1.6. Tabla Asignaciones de Soporte (`soporte.soporte_asignaciones`)

Registra la asignación formal de un ticket/ítem a un técnico de soporte, controlando sus hitos de tiempo (asignación, trayecto GPS, inicio en proceso y finalización), prioridad, indicaciones y diagnóstico técnico.

| Atributo / Columna | Tipo de Dato | Longitud | PK / FK | Restricciones / Constraints | Descripción Funcional |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id` | INTEGER | — | PK | NOT NULL, Autoincremental | Identificador único de la asignación técnica. |
| `id_solicitud_item` | INTEGER | — | FK | NOT NULL, Clave foránea (`soporte.soporte_solicitud_items.id`) | Ítem principal del ticket que está siendo atendido. |
| `id_soporte` | BIGINT | — | FK | NOT NULL, Referencia a `administracion.users.id` | Identificador del usuario técnico asignado para resolver el caso. |
| `id_asignado_por` | BIGINT | — | FK | NOT NULL, Referencia a `administracion.users.id` | Identificador del operador (o técnico en soporte manual) que realizó la asignación. |
| `fecha_asignacion` | TIMESTAMP | — | — | Default: `CURRENT_TIMESTAMP` | Fecha y hora en que el ticket fue asignado al técnico. |
| `fecha_inicio` | TIMESTAMP | — | — | — | Fecha y hora en que el técnico marcó el soporte como `EN_PROCESO`. |
| `fecha_fin` | TIMESTAMP | — | — | — | Fecha y hora en que el técnico concluyó y finalizó la atención. |
| `estado` | VARCHAR | 50 | — | Default: `'ASIGNADA'` | Estado de la asignación: `'ASIGNADA'`, `'EN_PROCESO'`, `'DERIVADA'`, `'FINALIZADA'`. |
| `prioridad` | VARCHAR | 20 | — | Default: `'NORMAL'` | Prioridad definida por el operador (`'BAJA'`, `'MEDIA'`, `'ALTA'`). |
| `observacion` | TEXT | — | — | — | Diagnóstico técnico final o detalle del trabajo realizado al concluir el ticket. |
| `instrucciones_tecnico` | TEXT | — | — | — | Indicaciones o notas internas enviadas por el operador visibles únicamente para el técnico. |
| `fecha_en_camino` | TIMESTAMP | — | — | — | Marca de tiempo en que el técnico indicó que salió hacia el lugar de atención. |
| `latitud_en_camino` | DOUBLE PRECISION | — | — | — | Coordenada GPS de latitud capturada al marcar "En camino". |
| `longitud_en_camino` | DOUBLE PRECISION | — | — | — | Coordenada GPS de longitud capturada al marcar "En camino". |
| `fecha_llegada` | TIMESTAMP | — | — | — | Marca de tiempo en que el técnico registró su llegada al punto de soporte. |
| `latitud_llegada` | DOUBLE PRECISION | — | — | — | Coordenada GPS de latitud capturada al marcar "Llegada". |
| `longitud_llegada` | DOUBLE PRECISION | — | — | — | Coordenada GPS de longitud capturada al marcar "Llegada". |

### 4.1.7. Tabla Reasignaciones y Derivaciones (`soporte.soporte_reasignaciones`)

Bitácora histórica que audita cada transferencia de un ticket entre técnicos, ya sea por derivación directa de un técnico o por reasignación del operador.

| Atributo / Columna | Tipo de Dato | Longitud | PK / FK | Restricciones / Constraints | Descripción Funcional |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id` | INTEGER | — | PK | NOT NULL, Autoincremental | Identificador único del movimiento de derivación o reasignación. |
| `id_asignacion` | INTEGER | — | FK | NOT NULL, Clave foránea (`soporte.soporte_asignaciones.id`) | Asignación previa desde la cual se originó la transferencia. |
| `id_de_soporte` | BIGINT | — | FK | NOT NULL, Referencia a `administracion.users.id` | Identificador del técnico saliente que tenía el ticket. |
| `id_a_soporte` | BIGINT | — | FK | NOT NULL, Referencia a `administracion.users.id` | Identificador del técnico receptor al que se transfirió el ticket. |
| `justificacion` | TEXT | — | — | NOT NULL | Motivo o justificación obligatoria de la derivación o reasignación. |
| `rol_derivacion` | VARCHAR | 20 | — | — | Rol del actor que ejecutó el movimiento (`'TECNICO'` u `'OPERADOR'`). |
| `fecha` | TIMESTAMP | — | — | Default: `CURRENT_TIMESTAMP` | Fecha y hora exacta en que se efectuó la transferencia. |

### 4.1.8. Tabla Re-solicitudes / Insistencias (`soporte.soporte_re_solicitudes`)

Registra las insistencias enviadas por el usuario solicitante cuando considera que la atención de su ticket presenta demora.

| Atributo / Columna | Tipo de Dato | Longitud | PK / FK | Restricciones / Constraints | Descripción Funcional |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id` | INTEGER | — | PK | NOT NULL, Autoincremental | Identificador único del registro de insistencia. |
| `id_solicitud` | INTEGER | — | FK | NOT NULL, Clave foránea (`soporte.soporte_solicitudes.id`) | Solicitud de soporte sobre la cual el usuario realiza la insistencia. |
| `motivo` | TEXT | — | — | — | Comentario o motivo ingresado por el usuario en su recordatorio. |
| `fecha` | TIMESTAMP | — | — | Default: `CURRENT_TIMESTAMP` | Fecha y hora exacta en que se disparó la insistencia. |

### 4.1.9. Tabla Archivos de Actas (`soporte.soporte_archivos_actas`)

Respaldo documental (fotografía o PDF del acta de soporte firmada) subido por el técnico al finalizar una asignación.

| Atributo / Columna | Tipo de Dato | Longitud | PK / FK | Restricciones / Constraints | Descripción Funcional |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id` | INTEGER | — | PK | NOT NULL, Autoincremental | Identificador único del archivo de acta. |
| `id_asignacion` | INTEGER | — | FK | NOT NULL, Clave foránea (`soporte.soporte_asignaciones.id`) | Asignación técnica respaldada por el acta. |
| `nombre_archivo` | VARCHAR | 255 | — | NOT NULL | Nombre del archivo del acta almacenada. |
| `ruta_url` | TEXT | — | — | NOT NULL | Ruta relativa o URL para visualizar/descargar el acta. |
| `tipo_mime` | VARCHAR | 100 | — | — | Tipo MIME del documento (`image/jpeg`, `image/png`, `application/pdf`). |
| `created_at` | TIMESTAMP | — | — | Default: `CURRENT_TIMESTAMP` | Fecha y hora de subida del acta. |

### 4.1.10. Tabla Calificaciones de Atención (`soporte.soporte_calificaciones`)

Almacena la evaluación de satisfacción emitida por el usuario solicitante una vez que su ticket ha sido finalizado.

| Atributo / Columna | Tipo de Dato | Longitud | PK / FK | Restricciones / Constraints | Descripción Funcional |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id` | BIGINT | — | PK | NOT NULL, Autoincremental | Identificador único de la calificación. |
| `id_solicitud` | INTEGER | — | FK | NOT NULL, UNIQUE, Clave foránea (`soporte.soporte_solicitudes.id`) | Solicitud evaluada (restricción única: una sola calificación por ticket). |
| `id_asignacion` | INTEGER | — | FK | NOT NULL, Clave foránea (`soporte.soporte_asignaciones.id`) | Asignación final evaluada. |
| `id_usuario` | BIGINT | — | FK | NOT NULL, Referencia a `administracion.users.id` | Usuario solicitante que emite la calificación. |
| `id_tecnico` | BIGINT | — | FK | NOT NULL, Referencia a `administracion.users.id` | Técnico que finalizó el soporte y recibe la calificación. |
| `calificacion` | VARCHAR | 20 | — | NOT NULL | Nivel de satisfacción registrado (`'MUY_BIEN'`, `'BIEN'`, `'MAL'`). |
| `comentario` | TEXT | — | — | — | Observación adicional opcional del usuario sobre la atención. |
| `created_at` | TIMESTAMP WITH TIME ZONE | — | — | NOT NULL, Default: `CURRENT_TIMESTAMP` | Fecha y hora exacta del registro de la calificación. |

### 4.1.11. Tabla Contadores Diarios de Tickets (`soporte.soporte_contadores_diarios`)

Controla el secuenciador correlativo diario utilizado para generar de forma atómica el código visible de cada ticket (`SOP-YYYYMMDD-NNN`).

| Atributo / Columna | Tipo de Dato | Longitud | PK / FK | Restricciones / Constraints | Descripción Funcional |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `fecha` | DATE | — | PK | NOT NULL | Fecha calendario correspondiente al contador diario. |
| `ultimo_numero` | INTEGER | — | — | NOT NULL | Último número correlativo asignado en esa fecha. |

### 4.1.12. Tabla Notificaciones (`soporte.soporte_notificaciones`)

Persiste las notificaciones internas mostradas en la campanita de la aplicación (Web y Móvil) para operadores, técnicos y usuarios.

| Atributo / Columna | Tipo de Dato | Longitud | PK / FK | Restricciones / Constraints | Descripción Funcional |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id` | BIGINT | — | PK | NOT NULL, Autoincremental | Identificador único de la notificación. |
| `id_usuario` | BIGINT | — | FK | NOT NULL, Referencia a `administracion.users.id` | Usuario destinatario de la notificación. |
| `titulo` | VARCHAR | 180 | — | NOT NULL | Título breve del aviso (ej. `Nuevo Ticket Asignado`, `Nueva Solicitud de Soporte`). |
| `mensaje` | TEXT | — | — | NOT NULL | Cuerpo descriptivo de la notificación. |
| `datos` | JSONB | — | — | NOT NULL, Default: `'{}'::jsonb` | Metadatos JSON para navegación directa (`idSolicitud`, `codigoTicket`, `tipoNotificacion`). |
| `leida` | BOOLEAN | — | — | NOT NULL, Default: `FALSE` | Indica si el usuario ya leyó o descartó la notificación (`FALSE`: Pendiente, `TRUE`: Leída). |
| `creado_en` | TIMESTAMP WITH TIME ZONE | — | — | NOT NULL, Default: `now()` | Fecha y hora de emisión de la notificación. |
| `leida_en` | TIMESTAMP WITH TIME ZONE | — | — | — | Fecha y hora en que el usuario marcó la notificación como leída. |

### 4.1.13. Tabla Tokens FCM (`soporte.soporte_fcm_tokens`)

Almacena los tokens de dispositivos móviles registrados mediante Firebase Cloud Messaging para el envío de notificaciones push nativas.

| Atributo / Columna | Tipo de Dato | Longitud | PK / FK | Restricciones / Constraints | Descripción Funcional |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id` | INTEGER | — | PK | NOT NULL, Autoincremental | Identificador único del vínculo de dispositivo. |
| `id_usuario` | BIGINT | — | FK | NOT NULL, Referencia a `administracion.users.id` | Usuario autenticado dueño del dispositivo móvil. |
| `token_dispositivo` | VARCHAR | 255 | — | NOT NULL | Token único entregado por Firebase Cloud Messaging (FCM) al dispositivo. |
| `plataforma` | VARCHAR | 50 | — | — | Plataforma del dispositivo móvil (`'android'`, `'ios'`). |
| `created_at` | TIMESTAMP | — | — | Default: `CURRENT_TIMESTAMP` | Fecha y hora de registro o actualización del token. |

### 4.1.14. Tabla Roles de Usuarios de Soporte (`soporte.soportes_usuarios_roles`)

Tabla de control de acceso multi-rol que define qué perfiles operativos dentro de la App de Soporte tiene habilitados cada funcionario institucional.

| Atributo / Columna | Tipo de Dato | Longitud | PK / FK | Restricciones / Constraints | Descripción Funcional |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id_usuario` | BIGINT | — | FK | NOT NULL, Referencia a `administracion.users.id` | Identificador del funcionario en el sistema SIGHO V2. |
| `rol_soporte` | VARCHAR | 20 | — | NOT NULL | Rol asignado dentro de la App de Soporte: `'USUARIO'`, `'OPERADOR'`, `'TECNICO'`, `'ADMINISTRADOR'`. |
| `estado` | BOOLEAN | — | — | Default: `TRUE` | Indica si el rol se encuentra activo (`TRUE`) o revocado (`FALSE`). |

---

## 4.2. Tablas Institucionales Referenciadas (Interacción Transversal)

Las siguientes tablas pertenecen a los esquemas transversales `administracion` y `plataforma` de SIGHO V2 y son consultadas en modo lectura por la App de Soporte para autenticación, identificación de personal y selección asistida de ubicaciones.

### 4.2.1. Tabla Usuarios (`administracion.users`)

Repositorio central de cuentas de acceso y credenciales del personal institucional.

| Atributo / Columna | Tipo de Dato | Longitud | PK / FK | Restricciones / Constraints | Descripción Funcional |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id` | BIGINT | — | PK | NOT NULL, Autoincremental | Identificador único de la cuenta de usuario. |
| `name` | VARCHAR | 255 | — | NOT NULL | Nombre de usuario (username) utilizado para iniciar sesión. |
| `email` | VARCHAR | 255 | — | NOT NULL, UNIQUE | Correo electrónico institucional del usuario (usado en login y buscador de roles). |
| `email_verified_at` | TIMESTAMP | — | — | — | Fecha de verificación del correo electrónico. |
| `password` | VARCHAR | 255 | — | NOT NULL | Contraseña cifrada mediante hash seguro (bcrypt). |
| `remember_token` | VARCHAR | 100 | — | — | Token de sesión persistente de Laravel/SIGHO. |
| `session_token` | VARCHAR | 255 | — | — | Token de control de sesión activa. |
| `estado` | BOOLEAN | — | — | — | Estado de habilitación de la cuenta (`TRUE`: Activa, `FALSE`: Inactiva). |
| `imagen` | VARCHAR | — | — | — | Ruta de imagen o avatar del usuario. |
| `last_login_at` | TIMESTAMP | — | — | — | Fecha y hora del último inicio de sesión registrado. |
| `id_persona` | INTEGER | — | FK | UNIQUE, Clave foránea (`administracion.persona.id`) | Enlace a los datos personales del funcionario. |
| `socket_id` | VARCHAR | 255 | — | — | Identificador auxiliar de conexión en tiempo real. |
| `primer_inicio_sesion` | TIMESTAMP | — | — | — | Marca de tiempo del primer ingreso del funcionario al sistema. |
| `id_user_created` | BIGINT | — | — | — | Usuario administrador que creó la cuenta. |
| `id_user_updated` | BIGINT | — | — | — | Usuario que realizó la última actualización de la cuenta. |
| `created_at` | TIMESTAMP | — | — | — | Fecha y hora de creación de la cuenta. |
| `updated_at` | TIMESTAMP | — | — | — | Fecha y hora de última modificación. |

### 4.2.2. Tabla Persona (`administracion.persona`)

Registro maestro de datos nominales y cédula de identidad de los funcionarios y asegurados del SSU La Paz (se documentan los campos relevantes en la interacción con Soporte).

| Atributo / Columna | Tipo de Dato | Longitud | PK / FK | Restricciones / Constraints | Descripción Funcional |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id` | INTEGER | — | PK | NOT NULL, Autoincremental | Identificador único de la persona. |
| `ci` | VARCHAR | — | — | NOT NULL | Número de Cédula de Identidad utilizado en búsquedas y tarjetas de soporte. |
| `complemento` | VARCHAR | 4 | — | — | Complemento alfanumérico del CI (cuando corresponde). |
| `nombres` | VARCHAR | — | — | NOT NULL | Nombres de pila del funcionario. |
| `p_apellido` | VARCHAR | — | — | — | Primer apellido (apellido paterno). |
| `s_apellido` | VARCHAR | — | — | — | Segundo apellido (apellido materno). |
| `sexo` | CHAR | 1 | — | — | Sexo biológico (`'M'` / `'F'`). |
| `fecha_nacimiento` | DATE | — | — | — | Fecha de nacimiento de la persona. |
| `matricula_seguro` | VARCHAR | — | — | — | Matrícula institucional del seguro universitario. |
| `clave_unica` | VARCHAR | — | — | NOT NULL, UNIQUE | Clave única institucional de identificación personal. |
| `created_at` | TIMESTAMP | — | — | — | Fecha y hora de registro. |
| `updated_at` | TIMESTAMP | — | — | — | Fecha y hora de actualización. |

### 4.2.3. Tabla Sedes (`plataforma.sedes`)

Catálogo de ubicaciones físicas, edificios y pisos institucionales del SSU La Paz, consumido por el selector de sedes en Nueva Solicitud y Soporte Manual.

| Atributo / Columna | Tipo de Dato | Longitud | PK / FK | Restricciones / Constraints | Descripción Funcional |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id` | INTEGER | — | PK | NOT NULL, Autoincremental | Identificador único del registro de sede/piso. |
| `ubicacion` | VARCHAR | — | — | — | Nombre o dirección del edificio/sede (ej. `AV. 6 DE AGOSTO`, `OBRAJES`, `AV. BRASIL`). |
| `piso` | VARCHAR | — | — | — | Denominación del piso o nivel (ej. `PLANTA BAJA`, `PISO 1`, `SOTANO 1`). |
| `id_residencia` | INTEGER | — | — | — | Referencia a la residencia/ciudad institucional. |
| `id_user_created` | INTEGER | — | FK | — | Usuario que registró la sede. |
| `id_user_updated` | INTEGER | — | FK | — | Usuario que actualizó la sede. |
| `created_at` | TIMESTAMP | — | — | — | Fecha y hora de creación. |
| `updated_at` | TIMESTAMP | — | — | — | Fecha y hora de actualización. |

### 4.2.4. Tabla Consultorio (`plataforma.consultorio`)

Catálogo de consultorios médicos agrupados por sede/piso, consultado dinámicamente al seleccionar un piso en la App de Soporte.

| Atributo / Columna | Tipo de Dato | Longitud | PK / FK | Restricciones / Constraints | Descripción Funcional |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id` | INTEGER | — | PK | NOT NULL, Autoincremental | Identificador único del consultorio. |
| `numero_consultorio` | VARCHAR | 20 | — | NOT NULL | Número o código del consultorio (ej. `1`, `2-A`, `12`). |
| `id_sedes` | INTEGER | — | FK | Clave foránea (`plataforma.sedes.id`) | Sede y piso físico al que pertenece el consultorio. |
| `estado` | BOOLEAN | — | — | — | Estado de habilitación del consultorio (`TRUE`: Activo, `FALSE`: Inactivo). |
| `id_user_created` | INTEGER | — | FK | — | Usuario que registró el consultorio. |
| `id_user_updated` | INTEGER | — | FK | — | Usuario que actualizó el consultorio. |
| `created_at` | TIMESTAMP | — | — | — | Fecha y hora de creación. |
| `updated_at` | TIMESTAMP | — | — | — | Fecha y hora de actualización. |
