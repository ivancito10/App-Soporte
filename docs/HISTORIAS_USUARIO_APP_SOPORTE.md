# Historias de Usuario para el Sistema SIGHO V2

## Módulo de Soporte Técnico (APK / Web Soporte Institucional)

**Versión No:** 1\
**Fecha:** Diciembre 2026\
**Unidad:** Unidad de Tecnologías de Información y Comunicación\
**Institución:** Seguro Social Universitario La Paz (SSU La Paz)

---

## Índice

* [1. Introducción](#1-introducci%C3%B3n)
* [2. Descripción del Sistema](#2-descripci%C3%B3n-del-sistema)
* [3. Actores](#3-actores)
* [4. Historias de Usuario](#4-historias-de-usuario)
  * [HISTORIA DE USUARIO # 1 — Inicio de Sesión, Biometría y Control de Inactividad](#historia-de-usuario--1)
  * [HISTORIA DE USUARIO # 2 — Registro de Nueva Solicitud de Soporte](#historia-de-usuario--2)
  * [HISTORIA DE USUARIO # 3 — Seguimiento de Solicitudes y Adición de Problemas](#historia-de-usuario--3)
  * [HISTORIA DE USUARIO # 4 — Envío de Insistencias por Atención Demorada](#historia-de-usuario--4)
  * [HISTORIA DE USUARIO # 5 — Calificación de la Atención Técnica](#historia-de-usuario--5)
  * [HISTORIA DE USUARIO # 6 — Monitoreo en Vivo de la Bandeja y Tiempos de Atención](#historia-de-usuario--6)
  * [HISTORIA DE USUARIO # 7 — Asignación de Tickets con Control de Concurrencia](#historia-de-usuario--7)
  * [HISTORIA DE USUARIO # 8 — Reasignación de Tickets por Operador](#historia-de-usuario--8)
  * [HISTORIA DE USUARIO # 9 — Atención de Tickets y Registro de Trayecto GPS](#historia-de-usuario--9)
  * [HISTORIA DE USUARIO # 10 — Registro de Soporte Manual (Presencial / Verbal)](#historia-de-usuario--10)
  * [HISTORIA DE USUARIO # 11 — Derivación de Soporte entre Técnicos e Historial de Etapas](#historia-de-usuario--11)
  * [HISTORIA DE USUARIO # 12 — Finalización de Soporte y Carga de Acta de Conformidad](#historia-de-usuario--12)
  * [HISTORIA DE USUARIO # 13 — Historial Organizado por Fecha y Filtro de Calendario](#historia-de-usuario--13)
  * [HISTORIA DE USUARIO # 14 — Exportación de Reportes a Excel (.xlsx)](#historia-de-usuario--14)
  * [HISTORIA DE USUARIO # 15 — Notificaciones Push, Campanita y Acceso Directo al Ticket](#historia-de-usuario--15)
  * [HISTORIA DE USUARIO # 16 — Gestión Multi-Rol y Configuración de Opciones de Soporte](#historia-de-usuario--16)

---

# 1. Introducción

El **Módulo de Soporte Técnico (App de Soporte Institucional)** forma parte del Sistema Integral de Gestión Hospitalaria **SIGHO V2** del Seguro Social Universitario La Paz (**SSU La Paz**). Este módulo permite registrar incidentes informáticos desde teléfonos móviles Android (APK) y navegadores Web (PWA), asignar técnicos, monitorear tiempos de respuesta en vivo, cargar actas de conformidad y emitir reportes de gestión en Excel.

Ha sido diseñado y desarrollado de acuerdo con las necesidades operativas actuales de la Unidad de Tecnologías de Información y Comunicación, integrándose con los esquemas institucionales de `administracion` (usuarios y personas) y `plataforma` (sedes y consultorios). Su objetivo es agilizar la atención técnica, garantizar la trazabilidad completa de cada ticket y proteger el acceso mediante autenticación JWT, biometría y cierre automático por inactividad.

El presente documento describe las Historias de Usuario de la App de Soporte, definiendo de manera detallada las interacciones entre los distintos actores y el sistema. Servirá como referencia para las fases de análisis, diseño, desarrollo, pruebas y control de calidad.

---

# 2. Descripción del Sistema

Las siguientes historias de usuario reflejan las necesidades y expectativas de los distintos perfiles involucrados en el proceso de soporte técnico institucional.

Cada historia describe de forma clara y específica el objetivo que el usuario espera alcanzar al interactuar con la aplicación móvil o web, su estimación, prioridad y los criterios de validación necesarios para verificar su correcto funcionamiento.

---

# 3. Actores

Durante el análisis del Módulo de Soporte Técnico, se identificaron los siguientes actores principales:

* **Usuario Solicitante:** Funcionario institucional del SSU La Paz que reporta incidentes técnicos en su oficina o consultorio, adjunta evidencias fotográficas, realiza seguimiento en tiempo real, envía insistencias ante demoras y califica la atención recibida.
* **Operador de Mesa de Ayuda:** Encargado de supervisar la bandeja general de tickets, monitorear los tiempos de espera y atención en vivo, asignar o reasignar técnicos con prioridad e indicaciones, revisar alertas de insistencia y exportar reportes globales en Excel.
* **Técnico de Soporte:** Especialista de TIC responsable de atender las asignaciones recibidas, registrar soportes presenciales/manuales, marcar su trayecto (en camino y llegada con GPS), poner tickets en proceso, derivar casos a otros técnicos, subir actas de conformidad y exportar su historial personal.
* **Administrador de Soporte:** Responsable de administrar los roles de acceso (`USUARIO`, `OPERADOR`, `TECNICO`, `ADMINISTRADOR`) de los funcionarios registrados en SIGHO V2 y configurar las subopciones dinámicas de cada categoría de soporte.

---

# 4. Historias de Usuario

## HISTORIA DE USUARIO # 1

| Campo | Detalle |
| :--- | :--- |
| **NOMBRE:** | INICIO DE SESIÓN, BIOMETRÍA Y CONTROL DE INACTIVIDAD |
| **USUARIO:** | Todos los actores (Usuario, Operador, Técnico y Administrador) |
| **DESCRIPCIÓN:** | **Como** funcionario del SSU La Paz **quiero** iniciar sesión con mi cuenta institucional (y huella digital en el celular) con cierre automático por inactividad **para** acceder de forma segura y rápida a mis bandejas según mis roles asignados. |
| **ESTIMACIÓN:** | 3 días |
| **PRIORIDAD:** | ALTA |
| **CRITERIO DE VALIDACIÓN:** | • El sistema debe autenticar al usuario contra `administracion.users` generando un token JWT válido.<br>• En dispositivos móviles compatibles (Android 9+), el sistema debe permitir el ingreso con huella/biometría sin provocar cierres inesperados y ofrecer el acceso alternativo con contraseña.<br>• El sistema debe permitir cambiar de rol activo desde el menú lateral si el usuario tiene múltiples roles.<br>• Si el usuario no tiene roles en el módulo de soporte, el sistema debe mostrar la pantalla informativa de acceso pendiente.<br>• El sistema debe cerrar sesión automáticamente al vencer el JWT (`401`) o tras 15 minutos de inactividad real del usuario (sin contar el refresco automático de la bandeja). |

---

## HISTORIA DE USUARIO # 2

| Campo | Detalle |
| :--- | :--- |
| **NOMBRE:** | REGISTRO DE NUEVA SOLICITUD DE SOPORTE |
| **USUARIO:** | Usuario Solicitante |
| **DESCRIPCIÓN:** | **Como** usuario solicitante **quiero** registrar un ticket indicando mi sede/piso, tipo de ambiente (oficina o consultorio), categoría del problema, foto opcional y descripción **para** solicitar asistencia técnica de manera clara y sin errores de ubicación. |
| **ESTIMACIÓN:** | 4 días |
| **PRIORIDAD:** | ALTA |
| **CRITERIO DE VALIDACIÓN:** | • El sistema debe permitir escribir el piso/sede o elegirlo desde el selector agrupado de `plataforma.sedes`.<br>• El sistema debe mostrar botones segmentados para elegir el tipo de ambiente (`Oficina` o `Consultorio`); al elegir `Consultorio`, debe sugerir los consultorios del piso desde `plataforma.consultorio`.<br>• El sistema debe permitir seleccionar la categoría del problema, su subopción, adjuntar una foto desde galería o cámara (máx. 5 MB) e ingresar una descripción detallada obligatoria.<br>• El sistema debe resaltar en rojo los campos obligatorios faltantes y mostrar alertas claras tanto en Android como en Web.<br>• Al guardar exitosamente, el sistema debe generar el código correlativo diario (`SOP-YYYYMMDD-NNN`) y guardar la ubicación en el historial de ubicaciones recientes. |

---

## HISTORIA DE USUARIO # 3

| Campo | Detalle |
| :--- | :--- |
| **NOMBRE:** | SEGUIMIENTO DE SOLICITUDES Y ADICIÓN DE PROBLEMAS |
| **USUARIO:** | Usuario Solicitante |
| **DESCRIPCIÓN:** | **Como** usuario solicitante **quiero** ver el estado actual de mis tickets y añadir otro problema a una solicitud abierta **para** dar seguimiento a mi atención sin tener que crear múltiples tickets por la misma visita. |
| **ESTIMACIÓN:** | 2 días |
| **PRIORIDAD:** | MEDIA |
| **CRITERIO DE VALIDACIÓN:** | • El sistema debe mostrar en la bandeja del usuario sus solicitudes activas y concluidas con el estado actualizado (`PENDIENTE`, `ASIGNADA`, `EN_PROCESO`, `FINALIZADA`) y el técnico asignado.<br>• Al abrir el detalle de un ticket no finalizado, el sistema debe permitir agregar un problema adicional seleccionando su categoría y descripción.<br>• La bandeja debe actualizarse automáticamente al regresar desde la pantalla de detalle. |

---

## HISTORIA DE USUARIO # 4

| Campo | Detalle |
| :--- | :--- |
| **NOMBRE:** | ENVÍO DE INSISTENCIAS POR ATENCIÓN DEMORADA |
| **USUARIO:** | Usuario Solicitante |
| **DESCRIPCIÓN:** | **Como** usuario solicitante **quiero** enviar una insistencia con un comentario cuando mi ticket tarda en ser atendido **para** alertar de inmediato a los operadores y al técnico asignado. |
| **ESTIMACIÓN:** | 2 días |
| **PRIORIDAD:** | ALTA |
| **CRITERIO DE VALIDACIÓN:** | • El sistema debe permitir registrar insistencias con comentario opcional en tickets que no estén finalizados.<br>• Cada insistencia debe guardarse en `soporte.soporte_re_solicitudes` y disparar notificación push/campanita y alerta emergente (que desaparece automáticamente tras unos segundos) al operador y al técnico.<br>• El sistema debe mostrar el historial completo de todas las insistencias (`#1`, `#2`, etc.) con sus comentarios y fechas tanto en la tarjeta de bandeja como en el detalle del ticket. |

---

## HISTORIA DE USUARIO # 5

| Campo | Detalle |
| :--- | :--- |
| **NOMBRE:** | CALIFICACIÓN DE LA ATENCIÓN TÉCNICA |
| **USUARIO:** | Usuario Solicitante |
| **DESCRIPCIÓN:** | **Como** usuario solicitante **quiero** calificar el servicio recibido cuando mi ticket finaliza **para** retroalimentar a la Unidad de TIC sobre la calidad de la atención. |
| **ESTIMACIÓN:** | 2 días |
| **PRIORIDAD:** | MEDIA |
| **CRITERIO DE VALIDACIÓN:** | • Al finalizar un ticket, el sistema debe habilitar las opciones de calificación (`Muy bien`, `Bien`, `Mal`) únicamente para el usuario dueño de la solicitud.<br>• El sistema debe permitir registrar una sola calificación por ticket (`UNIQUE id_solicitud`).<br>• La calificación registrada debe visualizarse en el detalle del ticket para el Operador. |

---

## HISTORIA DE USUARIO # 6

| Campo | Detalle |
| :--- | :--- |
| **NOMBRE:** | MONITOREO EN VIVO DE LA BANDEJA Y TIEMPOS DE ATENCIÓN |
| **USUARIO:** | Operador de Mesa de Ayuda |
| **DESCRIPCIÓN:** | **Como** operador **quiero** visualizar en tiempo real todas las solicitudes con KPIs, datos del solicitante y cronómetros en vivo por etapa **para** priorizar la atención y detectar demoras oportunamente. |
| **ESTIMACIÓN:** | 3 días |
| **PRIORIDAD:** | ALTA |
| **CRITERIO DE VALIDACIÓN:** | • El sistema debe mostrar KPIs filtrables (`Pendientes`, `Asignadas`, `En proceso`, `Finalizadas`) y refrescar los datos automáticamente.<br>• Cada tarjeta debe mostrar el nombre completo y CI del solicitante, ubicación, prioridad, técnico asignado e insistencias.<br>• Los cronómetros en vivo (`Sin asignar`, `Tiempo asignado`, `En proceso`) deben basarse en el tiempo del servidor PostgreSQL y avanzar segundo a segundo sin congelarse en `0m 0s`.<br>• Las bandejas activas deben ordenar los tickets de forma ascendente (atendiendo primero los más antiguos). |

---

## HISTORIA DE USUARIO # 7

| Campo | Detalle |
| :--- | :--- |
| **NOMBRE:** | ASIGNACIÓN DE TICKETS CON CONTROL DE CONCURRENCIA |
| **USUARIO:** | Operador de Mesa de Ayuda |
| **DESCRIPCIÓN:** | **Como** operador **quiero** asignar un ticket pendiente a un técnico disponible indicando prioridad e indicaciones internas **para** despachar el soporte sin riesgo de asignar dos veces el mismo caso si otro operador actúa al mismo tiempo. |
| **ESTIMACIÓN:** | 3 días |
| **PRIORIDAD:** | ALTA |
| **CRITERIO DE VALIDACIÓN:** | • El sistema debe listar los técnicos disponibles, permitir elegir prioridad (`BAJA`, `MEDIA`, `ALTA`) y escribir indicaciones visibles únicamente para el técnico.<br>• El backend debe aplicar bloqueo transaccional (`SELECT ... FOR UPDATE`) sobre la solicitud; si dos operadores asignan simultáneamente, solo el primero debe completarse y el segundo debe recibir un aviso de conflicto (`409`) regresando a la bandeja actualizada.<br>• Al asignarse el ticket, el técnico debe recibir una notificación inmediata. |

---

## HISTORIA DE USUARIO # 8

| Campo | Detalle |
| :--- | :--- |
| **NOMBRE:** | REASIGNACIÓN DE TICKETS POR OPERADOR |
| **USUARIO:** | Operador de Mesa de Ayuda |
| **DESCRIPCIÓN:** | **Como** operador **quiero** reasignar un ticket ya asignado a otro técnico registrando el motivo **para** balancear la carga laboral o cubrir ausencias sin perder la trazabilidad del ticket. |
| **ESTIMACIÓN:** | 2 días |
| **PRIORIDAD:** | ALTA |
| **CRITERIO DE VALIDACIÓN:** | • El sistema debe exigir una justificación obligatoria para confirmar la reasignación.<br>• El sistema debe registrar el movimiento en `soporte.soporte_reasignaciones` con `rol_derivacion = 'OPERADOR'`, actualizar la prioridad/indicaciones si se modificaron y notificar al nuevo técnico. |

---

## HISTORIA DE USUARIO # 9

| Campo | Detalle |
| :--- | :--- |
| **NOMBRE:** | ATENCIÓN DE TICKETS Y REGISTRO DE TRAYECTO GPS |
| **USUARIO:** | Técnico de Soporte |
| **DESCRIPCIÓN:** | **Como** técnico de soporte **quiero** ver mis tickets asignados, leer las indicaciones del operador, marcar cuándo salgo en camino y cuándo llego (con GPS) y poner el ticket en proceso **para** registrar con exactitud mis tiempos de desplazamiento y atención. |
| **ESTIMACIÓN:** | 3 días |
| **PRIORIDAD:** | ALTA |
| **CRITERIO DE VALIDACIÓN:** | • El sistema debe mostrar en el detalle del técnico las indicaciones privadas dejadas por el operador.<br>• El sistema debe permitir registrar los hitos `En camino` y `Llegada` guardando fecha/hora y coordenadas de latitud/longitud.<br>• Al pulsar `Poner en proceso`, el estado debe cambiar a `EN_PROCESO` e iniciar el conteo de tiempo efectivo de trabajo. |

---

## HISTORIA DE USUARIO # 10

| Campo | Detalle |
| :--- | :--- |
| **NOMBRE:** | REGISTRO DE SOPORTE MANUAL (PRESENCIAL / VERBAL) |
| **USUARIO:** | Técnico de Soporte |
| **DESCRIPCIÓN:** | **Como** técnico de soporte **quiero** registrar directamente un soporte manual cuando un funcionario me solicita ayuda de manera presencial o verbal **para** que ese trabajo quede contabilizado y respaldado en el sistema desde el inicio. |
| **ESTIMACIÓN:** | 3 días |
| **PRIORIDAD:** | ALTA |
| **CRITERIO DE VALIDACIÓN:** | • El modal de registro manual debe solicitar nombre del solicitante, Piso/Sede (con selector de `plataforma.sedes`), Tipo de ambiente (`Oficina` o `Consultorio` con chips sugeridos), descripción del problema y prioridad.<br>• Al guardar, el ticket debe crearse con `es_manual = TRUE`, asignado automáticamente al técnico autenticado y en estado `EN_PROCESO`.<br>• La tarjeta debe identificarse claramente con la etiqueta `MANUAL` y el nombre del solicitante verbal. |

---

## HISTORIA DE USUARIO # 11

| Campo | Detalle |
| :--- | :--- |
| **NOMBRE:** | DERIVACIÓN DE SOPORTE ENTRE TÉCNICOS E HISTORIAL DE ETAPAS |
| **USUARIO:** | Técnico de Soporte / Operador de Mesa de Ayuda |
| **DESCRIPCIÓN:** | **Como** técnico **quiero** derivar un soporte a otro técnico indicando el motivo, y como operador/técnico quiero consultar la línea de tiempo de todos los técnicos involucrados **para** mantener transparencia total sobre quién atendió cada etapa y cuánto tiempo tomó. |
| **ESTIMACIÓN:** | 3 días |
| **PRIORIDAD:** | MEDIA |
| **CRITERIO DE VALIDACIÓN:** | • El técnico debe poder derivar un ticket asignado o en proceso seleccionando a otro técnico y registrando un motivo obligatorio.<br>• El ticket derivado debe pasar a la bandeja `Derivadas` del técnico saliente y notificarse al técnico receptor.<br>• El botón `Ver técnicos y tiempos anteriores` debe abrir un modal de línea de tiempo por pasos mostrando actor, técnico receptor, tiempo asignado, tiempo en proceso y motivo de cada transferencia. |

---

## HISTORIA DE USUARIO # 12

| Campo | Detalle |
| :--- | :--- |
| **NOMBRE:** | FINALIZACIÓN DE SOPORTE Y CARGA DE ACTA DE CONFORMIDAD |
| **USUARIO:** | Técnico de Soporte |
| **DESCRIPCIÓN:** | **Como** técnico de soporte **quiero** registrar el diagnóstico final y adjuntar la fotografía o PDF del acta firmada al cerrar un ticket **para** dejar respaldo documental auditable de la atención brindada. |
| **ESTIMACIÓN:** | 3 días |
| **PRIORIDAD:** | ALTA |
| **CRITERIO DE VALIDACIÓN:** | • El sistema debe permitir ingresar la observación/diagnóstico final y adjuntar un archivo de acta desde cámara, galería o documentos.<br>• Al finalizar, el ticket debe pasar a estado `FINALIZADA`, registrar `fecha_fin` y moverse a la pestaña de Historial.<br>• El acta adjunta debe poder visualizarse y descargarse desde el detalle del ticket finalizado. |

---

## HISTORIA DE USUARIO # 13

| Campo | Detalle |
| :--- | :--- |
| **NOMBRE:** | HISTORIAL ORGANIZADO POR FECHA Y FILTRO DE CALENDARIO |
| **USUARIO:** | Operador, Técnico y Usuario Solicitante |
| **DESCRIPCIÓN:** | **Como** usuario, operador o técnico **quiero** consultar mi historial de soportes concluidos agrupado por día con filtros rápidos y selector de fecha específica **para** encontrar rápidamente atenciones pasadas sin recorrer toda la lista. |
| **ESTIMACIÓN:** | 2 días |
| **PRIORIDAD:** | MEDIA |
| **CRITERIO DE VALIDACIÓN:** | • En la pestaña de Historial, los tickets deben agruparse bajo encabezados de fecha ordenados del más reciente al más antiguo (ej. `Hoy`, `Ayer`, fecha específica) mostrando el contador de soportes por día.<br>• El sistema debe ofrecer chips de filtro rápido (`Todas las fechas`, `Hoy`, `Ayer`, `Últimos 7 días`, `Este mes`) y un botón `Elegir fecha` que abra un calendario mensual marcando los días con registros. |

---

## HISTORIA DE USUARIO # 14

| Campo | Detalle |
| :--- | :--- |
| **NOMBRE:** | EXPORTACIÓN DE REPORTES A EXCEL (.XLSX) |
| **USUARIO:** | Operador de Mesa de Ayuda / Técnico de Soporte |
| **DESCRIPCIÓN:** | **Como** operador o técnico **quiero** exportar a Excel (`.xlsx`) el historial de soportes concluidos respetando el filtro de fechas activo **para** elaborar informes mensuales y respaldar la gestión de la Unidad de TIC. |
| **ESTIMACIÓN:** | 3 días |
| **PRIORIDAD:** | MEDIA |
| **CRITERIO DE VALIDACIÓN:** | • El botón verde `Exportar Excel` debe mostrarse únicamente en el historial de los roles `OPERADOR` y `TECNICO`.<br>• El reporte del Operador debe incluir todos los soportes concluidos del rango seleccionado; el del Técnico debe incluir únicamente sus propios soportes concluidos.<br>• El archivo `.xlsx` debe generarse en el servidor con formato institucional SSU (título, subtítulo con rol y filtro, encabezados azul `#0B3D78` con AutoFilter, rayado cebra y fila de total).<br>• La descarga debe funcionar tanto en Web como en Android mediante un enlace JWT temporal de 2 minutos sin requerir librerías nativas adicionales. |

---

## HISTORIA DE USUARIO # 15

| Campo | Detalle |
| :--- | :--- |
| **NOMBRE:** | NOTIFICACIONES PUSH, CAMPANITA Y ACCESO DIRECTO AL TICKET |
| **USUARIO:** | Operador, Técnico y Usuario Solicitante |
| **DESCRIPCIÓN:** | **Como** operador o técnico **quiero** recibir notificaciones en mi celular y verlas en la campanita con contador de pendientes, pudiendo abrir el ticket con un toque o descartar avisos **para** responder oportunamente sin perder seguimiento. |
| **ESTIMACIÓN:** | 3 días |
| **PRIORIDAD:** | ALTA |
| **CRITERIO DE VALIDACIÓN:** | • Al crearse una solicitud, asignarse/derivarse un ticket o enviarse una insistencia, el sistema debe registrar la notificación en `soporte.soporte_notificaciones` y enviar push FCM a los dispositivos vinculados.<br>• La campanita debe mostrar el número de notificaciones no leídas; al tocar una notificación push o de la campanita, debe cambiar al rol correspondiente si hace falta y abrir directo el detalle del ticket.<br>• Cada tarjeta de notificación debe poder cerrarse/marcarse como leída tocando `✕`, deslizándola hacia la derecha o usando `Marcar todas como leídas`, desapareciendo de la lista. |

---

## HISTORIA DE USUARIO # 16

| Campo | Detalle |
| :--- | :--- |
| **NOMBRE:** | GESTIÓN MULTI-ROL Y CONFIGURACIÓN DE OPCIONES DE SOPORTE |
| **USUARIO:** | Administrador de Soporte |
| **DESCRIPCIÓN:** | **Como** administrador **quiero** buscar funcionarios por nombre, usuario, correo electrónico o CI para asignar/revocar roles de soporte y administrar las subopciones de problemas **para** mantener actualizado el acceso y el catálogo del sistema sin intervención de desarrollo. |
| **ESTIMACIÓN:** | 3 días |
| **PRIORIDAD:** | ALTA |
| **CRITERIO DE VALIDACIÓN:** | • El buscador de personal debe filtrar en tiempo real por nombre completo, usuario (`name`), correo electrónico (`email`), CI o rol.<br>• El administrador debe poder asignar múltiples roles a un funcionario y revocarlos, bloqueando únicamente que se quite su propio rol de `ADMINISTRADOR`.<br>• Desde `Configurar opciones de soporte`, el administrador debe poder crear nuevas subopciones por categoría y habilitarlas o deshabilitarlas dinámicamente. |
