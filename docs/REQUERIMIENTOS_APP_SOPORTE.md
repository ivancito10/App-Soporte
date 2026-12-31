# Requerimientos Funcionales del Sistema SIGHO V2

## Módulo de Soporte Técnico (APK / Web Soporte Institucional)

**Versión No:** 1\
**Fecha:** Diciembre 2026\
**Unidad:** Unidad de Tecnologías de Información y Comunicación\
**Institución:** Seguro Social Universitario La Paz (SSU La Paz)

---

## Índice

* [1. Introducción](#1-introducci%C3%B3n)
  * [1.1. Propósito](#11-prop%C3%B3sito)
  * [1.2. Alcance](#12-alcance)
  * [1.3. Definiciones y Acrónimos](#13-definiciones-y-acr%C3%B3nimos)
* [2. Descripción General del Sistema](#2-descripci%C3%B3n-general-del-sistema)
* [3. Requerimientos Funcionales](#3-requerimientos-funcionales)
* [4. Requerimientos No Funcionales](#4-requerimientos-no-funcionales)
  * [4.1. Seguridad](#41-seguridad)
  * [4.2. Rendimiento y Escalabilidad](#42-rendimiento-y-escalabilidad)
  * [4.3. Usabilidad](#43-usabilidad)
* [5. Restricciones](#5-restricciones)
* [6. Prioridad de Requerimientos](#6-prioridad-de-requerimientos)

---

# 1. Introducción

## 1.1. Propósito

El presente documento tiene como propósito definir de manera formal los requerimientos funcionales y no funcionales de la **Aplicación de Soporte Técnico Institucional (APK Móvil y Versión Web PWA)** del **Sistema Integral de Gestión Hospitalaria (SIGHO V2)** del Seguro Social Universitario La Paz (**SSU La Paz**).

Este documento servirá como referencia oficial para el equipo de desarrollo, control de calidad, mantenimiento, auditoría de servicios de TIC y futuros procesos de mejora del sistema. Asimismo, permitirá establecer una base clara para la validación y verificación del cumplimiento de los requerimientos definidos.

## 1.2. Alcance

El Módulo de Soporte Técnico permite gestionar el ciclo de vida completo de las solicitudes de asistencia informática y mantenimiento técnico dentro de las distintas sedes, pisos, oficinas y consultorios del SSU La Paz, a través de una aplicación móvil Android (APK) y su versión Web (PWA) conectadas a un servicio centralizado en NestJS y PostgreSQL.

El sistema contempla:

* Autenticación institucional mediante credenciales de SIGHO V2, acceso biométrico en dispositivos móviles y cierre automático por inactividad.
* Gestión de acceso multi-rol para los perfiles de **Usuario**, **Operador**, **Técnico** y **Administrador**.
* Registro de solicitudes de soporte técnico con selección asistida de sedes/pisos, tipo de ambiente (oficina o consultorio), categorías/subopciones dinámicas, adjunto de fotografías y ubicaciones recientes.
* Registro de soportes presenciales o verbales (soporte manual) directamente por el personal técnico.
* Bandeja operativa en tiempo real con indicadores KPI, cronómetros en vivo por etapa y alertas de insistencia.
* Asignación, reasignación y derivación de tickets con control transaccional anti-duplicados, niveles de prioridad e indicaciones internas al técnico.
* Seguimiento de trayecto georreferenciado del técnico (en camino y llegada), diagnóstico técnico, carga de actas de conformidad y calificación del servicio por el usuario.
* Historial organizado por fecha con filtros rápidos, selector de calendario específico y exportación de reportes a Excel (`.xlsx`).
* Sistema de notificaciones push (FCM) y bandeja interna (campanita) con navegación directa al ticket.
* Administración de roles de funcionarios y mantenimiento del catálogo de opciones de soporte.

Este documento no contempla funcionalidades correspondientes a otros módulos de SIGHO V2 como Afiliación, Farmacia, Fisioterapia o Contabilidad, salvo en los casos de integración en lectura de usuarios, personas, sedes y consultorios.

## 1.3. Definiciones y Acrónimos

| Término / Acrónimo | Definición |
| :--- | :--- |
| **SIGHO V2** | Sistema Integral de Gestión Hospitalaria versión 2 del Seguro Social Universitario La Paz. |
| **App de Soporte** | Aplicación institucional multiplataforma (APK Android y Web PWA) para la gestión de tickets de soporte técnico de la Unidad de TIC. |
| **Ticket / Solicitud** | Registro formal de un incidente o requerimiento técnico identificado con un código correlativo diario (`SOP-YYYYMMDD-NNN`). |
| **Usuario (Solicitante)** | Funcionario institucional que reporta un problema técnico, realiza seguimiento, envía insistencias y califica la atención recibida. |
| **Operador** | Personal de mesa de ayuda encargado de monitorear las solicitudes entrantes, asignar prioridades, designar o reasignar técnicos y exportar reportes. |
| **Técnico** | Especialista de soporte encargado de atender tickets asignados, registrar soportes manuales, marcar su trayecto, derivar casos y cargar actas de conformidad. |
| **Administrador** | Responsable de asignar o revocar roles de acceso al módulo de soporte y configurar las opciones de categorías de problemas. |
| **Insistencia (Re-solicitud)** | Recordatorio formal enviado por el usuario ante demora en la atención de un ticket abierto, con comentario opcional y alerta inmediata. |
| **Acta de Soporte** | Respaldo documental (fotografía o PDF firmado) que certifica la atención y cierre del soporte técnico. |
| **JWT** | *JSON Web Token*. Estándar de autenticación utilizado para validar sesiones y generar enlaces temporales seguros de descarga. |
| **FCM** | *Firebase Cloud Messaging*. Servicio de notificaciones push en tiempo real para dispositivos móviles. |
| **PWA** | *Progressive Web App*. Capacidad de la versión web para instalarse como acceso directo en navegadores móviles y de escritorio. |
| **CI** | Cédula de Identidad. |
| **RF** | Requerimiento Funcional. |
| **RNF** | Requerimiento No Funcional. |

---

# 2. Descripción General del Sistema

La **App de Soporte Institucional** forma parte del ecosistema **SIGHO V2**. Su función principal es centralizar, agilizar y auditar la atención de incidentes de hardware, sistemas institucionales, programas de ofimática y redes/internet reportados por los funcionarios del SSU La Paz.

El sistema opera bajo una arquitectura cliente-servidor compuesta por un backend REST en **NestJS** conectado a **PostgreSQL** (`sighov2`, esquema `soporte`, integrado con los esquemas `administracion` y `plataforma`) y una aplicación cliente desarrollada en **React Native / Expo** que se despliega tanto en formato **APK Android** (con soporte de actualizaciones OTA) como en **versión Web**.

La plataforma soporta la operación simultánea de múltiples operadores y técnicos, garantiza la trazabilidad completa de tiempos (espera sin asignar, tiempo asignado, tiempo efectivo en proceso y cierre), registra el historial de técnicos involucrados ante derivaciones/reasignaciones y permite generar reportes institucionales en formato Excel (`.xlsx`).

---

# 3. Requerimientos Funcionales

Los requerimientos funcionales describen las capacidades y comportamientos que el sistema debe cumplir.

| Código | Requerimiento | Prioridad |
| :---: | :--- | :---: |
| **RF-01** | El sistema debe permitir el inicio de sesión utilizando las credenciales institucionales de SIGHO V2 (`administracion.users`) mediante autenticación JWT. | Alta |
| **RF-02** | El sistema debe permitir en dispositivos móviles el acceso rápido mediante autenticación biométrica (huella/biometría del dispositivo) con respaldo a usuario y contraseña. | Media |
| **RF-03** | El sistema debe gestionar el acceso multi-rol (`USUARIO`, `OPERADOR`, `TECNICO`, `ADMINISTRADOR`), permitiendo cambiar de modo activo desde el menú lateral cuando un funcionario posee más de un rol. | Alta |
| **RF-04** | El sistema debe bloquear el acceso operativo mostrando una pantalla informativa cuando un usuario autenticado no tenga ningún rol asignado en el módulo de soporte. | Alta |
| **RF-05** | El sistema debe permitir al Usuario registrar nuevas solicitudes de soporte seleccionando Piso/Sede (texto libre o selector desde `plataforma.sedes`), Tipo de ambiente (`Oficina` o `Consultorio` con chips sugeridos desde `plataforma.consultorio`), categoría/subopción del problema y descripción detallada. | Alta |
| **RF-06** | El sistema debe generar automáticamente un código correlativo diario único por cada solicitud registrada (formato `SOP-YYYYMMDD-NNN`). | Alta |
| **RF-07** | El sistema debe permitir adjuntar una fotografía de evidencia (desde galería o cámara) al registrar una solicitud de soporte y visualizarla en el detalle del ticket. | Media |
| **RF-08** | El sistema debe guardar y mostrar un historial local de ubicaciones recientes del usuario para rellenar rápidamente futuras solicitudes. | Baja |
| **RF-09** | El sistema debe permitir al Usuario añadir problemas adicionales (ítems) a una solicitud abierta que aún no haya sido finalizada. | Media |
| **RF-10** | El sistema debe permitir al Usuario enviar insistencias (re-solicitudes) con un comentario opcional cuando su ticket no esté finalizado, notificando de inmediato a los Operadores y al Técnico asignado. | Alta |
| **RF-11** | El sistema debe mostrar en las tarjetas de la bandeja y en el detalle del ticket el historial completo de todas las insistencias registradas con su comentario y fecha/hora. | Media |
| **RF-12** | El sistema debe mostrar en la bandeja del Operador, Técnico y Usuario tarjetas con KPIs de resumen filtrables (`Pendientes`, `Asignadas`, `En proceso`, `Derivadas`, `Finalizadas`, `Total`) y datos del usuario solicitante (nombre completo y CI). | Alta |
| **RF-13** | El sistema debe mostrar en la bandeja del Operador y en el detalle del ticket cronómetros en vivo sincronizados con el reloj del servidor para el tiempo sin asignar, tiempo asignado y tiempo en proceso, así como el resumen de tiempos en tickets finalizados. | Alta |
| **RF-14** | El sistema debe permitir al Operador asignar un ticket pendiente a un técnico disponible definiendo la prioridad (`BAJA`, `MEDIA`, `ALTA`) e indicaciones internas opcionales visibles solo para el técnico. | Alta |
| **RF-15** | El sistema debe impedir asignaciones duplicadas cuando dos operadores intentan asignar el mismo ticket de forma simultánea, aceptando únicamente al primero mediante bloqueo transaccional y notificando el conflicto al segundo. | Alta |
| **RF-16** | El sistema debe permitir al Operador reasignar un ticket ya asignado a otro técnico registrando una justificación obligatoria, nueva prioridad e indicaciones. | Alta |
| **RF-17** | El sistema debe permitir al Técnico registrar soportes manuales (solicitudes presenciales o verbales) indicando solicitante, Piso/Sede, Tipo de ambiente (`Oficina` o `Consultorio`), problema y prioridad, quedando asignado automáticamente en estado `EN_PROCESO`. | Alta |
| **RF-18** | El sistema debe permitir al Técnico marcar el inicio de trayecto (`En camino`) y la `Llegada` al lugar de atención capturando fecha, hora y coordenadas GPS (latitud y longitud). | Media |
| **RF-19** | El sistema debe permitir al Técnico iniciar formalmente la atención (`Poner en proceso`) y derivar el soporte a otro técnico registrando un motivo obligatorio. | Alta |
| **RF-20** | El sistema debe mostrar al Operador y al Técnico un modal de línea de tiempo con el historial completo de técnicos involucrados, actores, tiempos por etapa y motivos de derivación/reasignación. | Media |
| **RF-21** | El sistema debe permitir al Técnico finalizar el soporte registrando el diagnóstico/observación final y adjuntando el acta de conformidad (imagen o PDF), permitiendo su visualización y descarga posterior. | Alta |
| **RF-22** | El sistema debe permitir al Usuario calificar la atención recibida (`Muy bien`, `Bien`, `Mal`) una sola vez por ticket finalizado, mostrando la calificación al Operador. | Media |
| **RF-23** | El sistema debe organizar el historial de soportes concluidos agrupado por fecha para Operador, Técnico y Usuario, con filtros rápidos (`Todas las fechas`, `Hoy`, `Ayer`, `Últimos 7 días`, `Este mes`) y un selector de calendario para fecha específica. | Media |
| **RF-24** | El sistema debe permitir al Operador y al Técnico exportar a Excel (`.xlsx`) el historial de soportes concluidos respetando los filtros de fecha y rol (todos los registros para Operador; únicamente propios para Técnico), mediante enlace temporal firmado. | Media |
| **RF-25** | El sistema debe enviar notificaciones push (FCM) a dispositivos móviles y registrar notificaciones persistentes en la campanita interna (Web y Móvil) ante nuevas solicitudes, asignaciones, derivaciones e insistencias. | Alta |
| **RF-26** | El sistema debe permitir abrir directamente el detalle del ticket al tocar una notificación push en el celular o un aviso dentro de la campanita, así como descartar notificaciones deslizándolas a la derecha, pulsando `✕` o marcando todas como leídas. | Media |
| **RF-27** | El sistema debe permitir al Administrador buscar funcionarios por nombre, usuario, correo electrónico (`email`), CI o rol, y asignar o revocar roles de soporte (impidiendo que el administrador se quite su propio rol). | Alta |
| **RF-28** | El sistema debe permitir al Administrador crear y habilitar/deshabilitar subopciones dinámicas dentro de cada categoría de soporte. | Media |

---

# 4. Requerimientos No Funcionales

Los requerimientos no funcionales definen las características de calidad, seguridad, rendimiento y usabilidad del sistema.

## 4.1. Seguridad

| Código | Requerimiento |
| :---: | :--- |
| **RNF-01** | Todas las rutas protegidas de la API deben validar un token JWT válido firmado por el servidor, y la aplicación debe cerrar sesión automáticamente cuando el servidor responda `401 Unauthorized` o el token haya expirado. |
| **RNF-02** | La aplicación debe cerrar la sesión automáticamente tras 15 minutos de inactividad real del usuario (sin que el refresco automático de bandejas reinicie el temporizador), tanto en Web como al regresar desde segundo plano en móvil. |
| **RNF-03** | El acceso a acciones críticas (asignación, reasignación, soporte manual, gestión de roles, exportación de reportes Excel) debe validarse estrictamente en el servidor según los roles activos en `soporte.soportes_usuarios_roles`. |
| **RNF-04** | La descarga de reportes Excel desde navegadores móviles o web debe realizarse mediante tokens JWT temporales de corta duración (2 minutos) con validación de tipo (`excel_download`) y restricción de visibilidad por rol. |
| **RNF-05** | Las contraseñas deben mantenerse cifradas en la base de datos institucional y las credenciales sensibles del servidor (`.env`, `firebase-adminsdk.json`) deben permanecer excluidas del repositorio de código. |

## 4.2. Rendimiento y Escalabilidad

| Código | Requerimiento |
| :---: | :--- |
| **RNF-06** | Las operaciones estándar de consulta de bandejas, detalle de ticket y registro de solicitudes deben responder en tiempos razonables ($\le 3$ segundos en red institucional). |
| **RNF-07** | La bandeja operativa debe actualizarse automáticamente en segundo plano sin recargar la página completa ni interrumpir la interacción del usuario. |
| **RNF-08** | El cálculo de cronómetros en vivo debe anclarse a los segundos calculados por PostgreSQL (`CURRENT_TIMESTAMP`) para evitar desfasajes por relojes locales o zonas horarias distintas entre clientes. |
| **RNF-09** | Las asignaciones concurrentes deben resolverse mediante bloqueo pesimista a nivel de fila (`SELECT ... FOR UPDATE`) en transacciones PostgreSQL para garantizar integridad bajo carga simultánea. |
| **RNF-10** | La generación y descarga de reportes `.xlsx` debe ejecutarse en memoria del servidor (`exceljs`) sin dejar archivos temporales huérfanos en disco. |

## 4.3. Usabilidad

| Código | Requerimiento |
| :---: | :--- |
| **RNF-11** | La interfaz debe mantener una línea gráfica institucional consistente del SSU La Paz (azul `#164a96` / `#173D70`, tarjetas limpias e iconografía vectorial) adaptable a teléfonos Android, tablets y navegadores de escritorio. |
| **RNF-12** | Los formularios deben mostrar validaciones claras en pantalla (bordes resaltados y mensajes descriptivos) tanto en Android como en Web, con manejo adecuado del teclado táctil (`KeyboardAvoidingView`). |
| **RNF-13** | La selección de ubicación debe ser híbrida (permitir escribir libremente o elegir desde el catálogo institucional de sedes y consultorios) para minimizar errores de escritura y agilizar el registro. |
| **RNF-14** | La versión web debe estar configurada como PWA (`manifest.json`, íconos y Service Worker) permitiendo su instalación o creación de acceso directo en dispositivos móviles y PCs. |
| **RNF-15** | La autenticación biométrica en Android debe operar de forma segura en versiones desde Android 9 en adelante sin provocar cierres inesperados de la aplicación. |

---

# 5. Restricciones

* El sistema debe integrarse con la infraestructura y base de datos PostgreSQL existente de **SIGHO V2**, consumiendo en modo lectura las tablas transversales de `administracion` (`users`, `persona`) y `plataforma` (`sedes`, `consultorio`) sin alterar sus esquemas ni sus módulos propietarios.
* El backend debe desarrollarse en **NestJS (TypeScript)** y el frontend multiplataforma en **React Native / Expo (TypeScript)**, manteniendo compatibilidad con **Android (APK)** y **Web**.
* Las actualizaciones de interfaz y lógica de la app móvil deben ser compatibles con despliegues OTA mediante **EAS Update**, evitando agregar dependencias nativas innecesarias cuando la funcionalidad pueda resolverse del lado del servidor o con APIs estándar de React Native.
* El acceso al sistema está restringido a la red institucional o mediante autenticación JWT segura, cumpliendo las normativas internas de protección de datos del SSU La Paz.
* La instalación completa de la versión Web como PWA nativa (`beforeinstallprompt`) en navegadores móviles requiere despliegue sobre **HTTPS** en producción.

---

# 6. Prioridad de Requerimientos

La priorización de los requerimientos funcionales se define de la siguiente manera:

* **Alta:** Requerimientos críticos para el funcionamiento esencial del módulo de soporte técnico. Sin estos, el sistema no puede operar ni garantizar la trazabilidad básica de los tickets.
* **Media:** Requerimientos importantes que fortalecen la gestión, el control operativo, la experiencia de usuario y la reportería, pero no impiden la operación básica del flujo principal.
* **Baja:** Requerimientos complementarios de conveniencia que agilizan tareas repetitivas del usuario final.
