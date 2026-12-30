--
-- PostgreSQL database dump
--

\restrict LwbUGOHvPbaCTpC45C3NH15YQThk1m01FWXuoiCXZuqdeRqHoag5N99jHWPYBq8

-- Dumped from database version 17.10 (Debian 17.10-1.pgdg12+1)
-- Dumped by pg_dump version 18.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: administracion; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA administracion;
CREATE SCHEMA IF NOT EXISTS soporte;


--
-- Name: actualizar_estado_afiliado(); Type: FUNCTION; Schema: administracion; Owner: -
--

CREATE FUNCTION administracion.actualizar_estado_afiliado() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
	IF (SELECT AFILIADO FROM ADMINISTRACION.PERSONA WHERE ID = NEW.ID_PERSONA) = FALSE THEN
		UPDATE ADMINISTRACION.PERSONA
		SET AFILIADO = TRUE
		WHERE ADMINISTRACION.PERSONA.ID = NEW.ID_PERSONA;
	END IF;
	RETURN NEW;
END;
$$;


--
-- Name: actualizar_estado_anterior(); Type: FUNCTION; Schema: administracion; Owner: -
--

CREATE FUNCTION administracion.actualizar_estado_anterior() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE ADMINISTRACION.CREDENCIAL_ASUSS
    SET ESTADO = FALSE
    WHERE ID = (
        SELECT ID
        FROM ADMINISTRACION.CREDENCIAL_ASUSS
        ORDER BY ID DESC
        LIMIT 1
    );

    RETURN NEW;
END;
$$;


--
-- Name: actualizar_valor_complemento_nulo(); Type: FUNCTION; Schema: administracion; Owner: -
--

CREATE FUNCTION administracion.actualizar_valor_complemento_nulo() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
	IF NEW.COMPLEMENTO = '' THEN
		NEW.COMPLEMENTO := NULL;
	END IF;
	RETURN NEW;
END;
$$;


--
-- Name: fn_listar_pacientes(character varying, character varying, character varying, character varying, integer, integer); Type: FUNCTION; Schema: administracion; Owner: -
--

CREATE FUNCTION administracion.fn_listar_pacientes(p_termino character varying DEFAULT NULL::character varying, p_ci character varying DEFAULT NULL::character varying, p_matricula character varying DEFAULT NULL::character varying, p_nombre character varying DEFAULT NULL::character varying, p_limit integer DEFAULT 20, p_offset integer DEFAULT 0) RETURNS TABLE(id_persona integer, ci character varying, matricula character varying, nombre_completo text, fecha_nacimiento date, sexo character varying, tipo_asegurado character varying, afiliado boolean, institucion text, total_registros bigint)
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_clean_ci VARCHAR;
    v_term_upper VARCHAR;
    v_total BIGINT;
BEGIN
    v_clean_ci := UPPER(REGEXP_REPLACE(COALESCE(p_ci, ''), '[-\s]', '', 'g'));
    v_term_upper := UPPER(TRIM(COALESCE(p_termino, '')));

    -- 1. Conteo rápido y limpio sin subconsultas pesadas
    SELECT COUNT(*) INTO v_total
    FROM administracion.persona p
    WHERE p.id_tipo_asegurado IS NOT NULL 
      AND p.id_tipo_asegurado > 0
      AND (
          p_ci IS NULL OR TRIM(p_ci) = '' OR
          p.clave_unica = v_clean_ci OR 
          p.ci = v_clean_ci OR 
          p.ci LIKE v_clean_ci || '%' OR
          p.clave_unica LIKE v_clean_ci || '%'
      )
      AND (
          p_matricula IS NULL OR TRIM(p_matricula) = '' OR
          p.matricula_seguro LIKE UPPER(TRIM(p_matricula)) || '%'
      )
      AND (
          p_nombre IS NULL OR TRIM(p_nombre) = '' OR
          UPPER(CONCAT_WS(' ', p.nombres, p.p_apellido, p.s_apellido)) LIKE '%' || UPPER(TRIM(p_nombre)) || '%'
      )
      AND (
          p_termino IS NULL OR TRIM(p_termino) = '' OR
          p.clave_unica LIKE UPPER(REGEXP_REPLACE(v_term_upper, '[-\s]', '', 'g')) || '%' OR
          p.ci LIKE v_term_upper || '%' OR
          p.matricula_seguro LIKE v_term_upper || '%' OR
          UPPER(CONCAT_WS(' ', p.nombres, p.p_apellido, p.s_apellido)) LIKE '%' || v_term_upper || '%'
      );

    -- 2. Retornar los registros aplicando LIMIT/OFFSET PRIMERO sobre la tabla base
    RETURN QUERY
    WITH pagina_personas AS (
        SELECT 
            p.id,
            p.ci,
            p.complemento,
            p.matricula_seguro,
            p.nombres,
            p.p_apellido,
            p.s_apellido,
            p.fecha_nacimiento,
            p.sexo,
            p.id_tipo_asegurado,
            p.afiliado,
            ta.tipo_asegurado AS tipo_asegurado_nom
        FROM administracion.persona p
        LEFT JOIN administracion.tipo_asegurado ta ON ta.id = p.id_tipo_asegurado
        WHERE p.id_tipo_asegurado IS NOT NULL 
          AND p.id_tipo_asegurado > 0
          AND (
              p_ci IS NULL OR TRIM(p_ci) = '' OR
              p.clave_unica = v_clean_ci OR 
              p.ci = v_clean_ci OR 
              p.ci LIKE v_clean_ci || '%' OR
              p.clave_unica LIKE v_clean_ci || '%'
          )
          AND (
              p_matricula IS NULL OR TRIM(p_matricula) = '' OR
              p.matricula_seguro LIKE UPPER(TRIM(p_matricula)) || '%'
          )
          AND (
              p_nombre IS NULL OR TRIM(p_nombre) = '' OR
              UPPER(CONCAT_WS(' ', p.nombres, p.p_apellido, p.s_apellido)) LIKE '%' || UPPER(TRIM(p_nombre)) || '%'
          )
          AND (
              p_termino IS NULL OR TRIM(p_termino) = '' OR
              p.clave_unica LIKE UPPER(REGEXP_REPLACE(v_term_upper, '[-\s]', '', 'g')) || '%' OR
              p.ci LIKE v_term_upper || '%' OR
              p.matricula_seguro LIKE v_term_upper || '%' OR
              UPPER(CONCAT_WS(' ', p.nombres, p.p_apellido, p.s_apellido)) LIKE '%' || v_term_upper || '%'
          )
        ORDER BY p.id DESC
        LIMIT p_limit OFFSET p_offset
    )
    SELECT 
        p.id AS id_persona,
        CASE 
            WHEN p.complemento IS NOT NULL AND TRIM(p.complemento) <> '' 
            THEN CONCAT(p.ci, '-', TRIM(p.complemento))
            ELSE COALESCE(p.ci, '')
        END::VARCHAR AS ci,
        COALESCE(p.matricula_seguro, '')::VARCHAR AS matricula,
        TRIM(CONCAT_WS(' ', p.nombres, p.p_apellido, p.s_apellido))::TEXT AS nombre_completo,
        p.fecha_nacimiento,
        COALESCE(p.sexo, '')::VARCHAR AS sexo,
        COALESCE(p.tipo_asegurado_nom, 'TITULAR')::VARCHAR AS tipo_asegurado,
        COALESCE(p.afiliado, true) AS afiliado,
        CASE 
            WHEN p.id_tipo_asegurado = 11 OR UPPER(COALESCE(p.tipo_asegurado_nom, '')) LIKE '%ESTUDIANTE%' 
                THEN 'APORTE UMSA ESTUDIANTE'
            WHEN p.id_tipo_asegurado IN (9, 10) OR UPPER(COALESCE(p.tipo_asegurado_nom, '')) LIKE '%INTERIOR%' 
                THEN 'SEGURO SOCIAL UNIVERSITARIO DEL INTERIOR'
            WHEN UPPER(COALESCE(p.tipo_asegurado_nom, '')) LIKE '%BENEFICIARIO%' 
                THEN COALESCE((
                    SELECT i.nombre
                    FROM afiliacion.beneficiario b
                    JOIN afiliacion.titular_institucion ti ON ti.id_titular = b.id_titular
                    JOIN aportes.institucion i ON i.id = ti.id_institucion
                    WHERE b.id_persona = p.id AND ti.fecha_baja IS NULL
                    ORDER BY (ti.tipo_institucion = 'PATRONAL') DESC, ti.updated_at DESC
                    LIMIT 1
                ), 'PARTICULAR / SIN INSTITUCIÓN')
            ELSE COALESCE((
                SELECT i.nombre
                FROM afiliacion.titular t
                JOIN afiliacion.titular_institucion ti ON ti.id_titular = t.id
                JOIN aportes.institucion i ON i.id = ti.id_institucion
                WHERE t.id_persona = p.id AND ti.fecha_baja IS NULL
                ORDER BY (ti.tipo_institucion = 'PATRONAL') DESC, ti.updated_at DESC
                LIMIT 1
            ), 'PARTICULAR / SIN INSTITUCIÓN')
        END::TEXT AS institucion,
        v_total AS total_registros
    FROM pagina_personas p;
END;
$$;


--
-- Name: generar_codigo_ticket_diario(); Type: FUNCTION; Schema: administracion; Owner: -
--

CREATE FUNCTION soporte.generar_codigo_ticket_diario() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
  fecha_ticket DATE;
  numero_ticket INTEGER;
BEGIN
  IF NEW.codigo_ticket IS NULL OR BTRIM(NEW.codigo_ticket) = '' THEN
    fecha_ticket := COALESCE(NEW.created_at::date, CURRENT_DATE);

    INSERT INTO soporte.soporte_contadores_diarios (fecha, ultimo_numero)
    VALUES (fecha_ticket, 1)
    ON CONFLICT (fecha) DO UPDATE
      SET ultimo_numero = soporte.soporte_contadores_diarios.ultimo_numero + 1
    RETURNING ultimo_numero INTO numero_ticket;

    NEW.codigo_ticket := 'SOP-' || TO_CHAR(fecha_ticket, 'YYYYMMDD') || '-' || LPAD(numero_ticket::text, 3, '0');
  END IF;

  RETURN NEW;
END;
$$;


--
-- Name: usuarios_api_actualizar_auditoria(); Type: FUNCTION; Schema: administracion; Owner: -
--

CREATE FUNCTION administracion.usuarios_api_actualizar_auditoria() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.username := lower(btrim(NEW.username));
    IF TG_OP = 'INSERT' THEN
        NEW.created_at := CURRENT_TIMESTAMP;
        NEW.password_changed_at := CURRENT_TIMESTAMP;
    ELSE
        NEW.created_at := OLD.created_at;
        IF NEW.password IS DISTINCT FROM OLD.password THEN
            NEW.password_changed_at := CURRENT_TIMESTAMP;
        ELSE
            NEW.password_changed_at := OLD.password_changed_at;
        END IF;
    END IF;
    NEW.updated_at := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;


--
-- Name: verificar_apellidos_trigger(); Type: FUNCTION; Schema: administracion; Owner: -
--

CREATE FUNCTION administracion.verificar_apellidos_trigger() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NEW.P_APELLIDO LIKE '%--%' THEN
        NEW.P_APELLIDO := NULL;
    END IF;

    IF NEW.S_APELLIDO LIKE '%--%' THEN
        NEW.S_APELLIDO := NULL;
    END IF;

    RETURN NEW;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: acceso_asuss_token; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.acceso_asuss_token (
    id integer NOT NULL,
    username character varying,
    password character varying,
    token text,
    estado boolean,
    ip character varying,
    nombre_equipo character varying,
    id_user_created integer,
    created_at timestamp without time zone,
    updated_at timestamp without time zone
);


--
-- Name: acceso_asuss_token_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.acceso_asuss_token_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: acceso_asuss_token_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.acceso_asuss_token_id_seq OWNED BY administracion.acceso_asuss_token.id;


--
-- Name: api_replica_logs; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.api_replica_logs (
    id integer NOT NULL,
    sistema_destino character varying(255) NOT NULL,
    datos_enviados jsonb,
    codigo_respuesta integer NOT NULL,
    respuesta_servidor jsonb,
    mensaje_error text,
    fecha_replicacion timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    created_at timestamp without time zone,
    updated_at timestamp without time zone,
    modulo_destino character varying(255) NOT NULL,
    modulo_emisor character varying(255) NOT NULL,
    id_user_created integer
);


--
-- Name: api_replica_logs_apk; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.api_replica_logs_apk (
    id integer NOT NULL,
    sistema_destino character varying(255) NOT NULL,
    datos_enviados jsonb,
    codigo_respuesta integer NOT NULL,
    respuesta_servidor jsonb,
    mensaje_error text,
    fecha_replicacion timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    created_at timestamp without time zone,
    updated_at timestamp without time zone,
    modulo_destino character varying(255) NOT NULL,
    modulo_emisor character varying(255) NOT NULL,
    id_user_created integer
);


--
-- Name: api_replica_logs_apk_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.api_replica_logs_apk_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: api_replica_logs_apk_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.api_replica_logs_apk_id_seq OWNED BY administracion.api_replica_logs_apk.id;


--
-- Name: api_replica_logs_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.api_replica_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: api_replica_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.api_replica_logs_id_seq OWNED BY administracion.api_replica_logs.id;


--
-- Name: cache; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.cache (
    key character varying(255) NOT NULL,
    value text NOT NULL,
    expiration integer NOT NULL
);


--
-- Name: cache_locks; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.cache_locks (
    key character varying(255) NOT NULL,
    owner character varying(255) NOT NULL,
    expiration integer NOT NULL
);


--
-- Name: certificados_no_afiliacion; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.certificados_no_afiliacion (
    id bigint NOT NULL,
    nro_certificado bigint NOT NULL,
    nombres character varying(150) NOT NULL,
    paterno character varying(150) NOT NULL,
    materno character varying(150),
    fecha_emision date NOT NULL,
    fecha_validez date NOT NULL,
    codigo_seguridad text NOT NULL,
    ip character varying(45),
    dispositivo text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: certificados_no_afiliacion_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.certificados_no_afiliacion_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: certificados_no_afiliacion_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.certificados_no_afiliacion_id_seq OWNED BY administracion.certificados_no_afiliacion.id;


--
-- Name: certificados_no_afiliacion_nro_certificado_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

ALTER TABLE administracion.certificados_no_afiliacion ALTER COLUMN nro_certificado ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME administracion.certificados_no_afiliacion_nro_certificado_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: comunicado; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.comunicado (
    id integer NOT NULL,
    nro_comunicado integer,
    comunicado character varying,
    fecha_inicio date,
    fecha_fin date,
    id_usuario_emisor integer,
    estado boolean,
    id_user_created integer,
    id_user_updated integer,
    created_at timestamp without time zone,
    updated_at timestamp without time zone
);


--
-- Name: comunicado_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.comunicado_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: comunicado_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.comunicado_id_seq OWNED BY administracion.comunicado.id;


--
-- Name: contrastacion_datos; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.contrastacion_datos (
    id integer NOT NULL,
    id_persona integer,
    id_tipo_asegurado integer,
    id_corresponde integer,
    datos_personales_old jsonb,
    datos_referenciales_old jsonb,
    created_at timestamp without time zone,
    updated_at timestamp without time zone,
    id_user_created integer,
    id_user_updated integer
);


--
-- Name: contrastacion_datos_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.contrastacion_datos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: contrastacion_datos_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.contrastacion_datos_id_seq OWNED BY administracion.contrastacion_datos.id;


--
-- Name: control_registro_asuss; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.control_registro_asuss (
    id integer NOT NULL,
    id_persona bigint NOT NULL,
    id_tipo_asegurado integer NOT NULL,
    id_corresponde bigint NOT NULL,
    id_titular bigint,
    id_institucion integer,
    respuesta_contrastacion_json jsonb,
    respuesta_insercion_json jsonb,
    registro_existoso boolean,
    afiliacion boolean,
    id_user_created bigint,
    id_user_updated bigint,
    created_at timestamp without time zone,
    updated_at timestamp without time zone
);


--
-- Name: control_registro_asuss_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.control_registro_asuss_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: control_registro_asuss_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.control_registro_asuss_id_seq OWNED BY administracion.control_registro_asuss.id;


--
-- Name: credencial_asuss; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.credencial_asuss (
    id integer NOT NULL,
    usuario_asuss character varying,
    password_asuss character varying,
    estado boolean DEFAULT true,
    id_user_created integer,
    id_user_updated integer,
    created_at timestamp without time zone,
    updated_at timestamp without time zone
);


--
-- Name: credencial_asuss_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.credencial_asuss_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: credencial_asuss_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.credencial_asuss_id_seq OWNED BY administracion.credencial_asuss.id;


--
-- Name: departamento; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.departamento (
    id integer NOT NULL,
    nombre character varying NOT NULL,
    sigla character varying(4) NOT NULL,
    id_user_created integer,
    id_user_updated integer,
    created_at timestamp without time zone,
    updated_at timestamp without time zone
);


--
-- Name: departamento_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.departamento_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: departamento_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.departamento_id_seq OWNED BY administracion.departamento.id;


--
-- Name: especialidad; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.especialidad (
    id integer NOT NULL,
    especialidad character varying,
    sigla character varying(10),
    id_user_created integer,
    id_user_updated integer,
    created_at timestamp without time zone,
    updated_at timestamp without time zone,
    estado boolean,
    estudiantes boolean,
    externo boolean,
    especialidad_imagenologia boolean DEFAULT false
);


--
-- Name: persona; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.persona (
    id integer NOT NULL,
    complemento character varying(4),
    nombres character varying NOT NULL,
    p_apellido character varying,
    s_apellido character varying,
    sexo character(1),
    id_estado_civil integer,
    id_nacimiento_municipio integer,
    id_dept_exp integer,
    fecha_nacimiento date,
    matricula_seguro character varying,
    id_tipo_asegurado integer DEFAULT 0 NOT NULL,
    es_extranjero boolean,
    estado_asuss boolean,
    afiliado boolean DEFAULT false NOT NULL,
    id_user_created integer,
    id_user_updated integer,
    created_at timestamp without time zone,
    updated_at timestamp without time zone,
    clave_unica character varying NOT NULL,
    grupo_sanguineo character varying,
    alergias character varying,
    ci character varying NOT NULL,
    excepcion boolean DEFAULT false,
    migracion_etp3 boolean DEFAULT true,
    observaciones text
);


--
-- Name: users; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.users (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    email character varying(255) NOT NULL,
    email_verified_at timestamp(0) without time zone,
    password character varying(255) NOT NULL,
    remember_token character varying(100),
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    session_token character varying(255),
    id_user_created bigint,
    id_user_updated bigint,
    estado boolean,
    imagen character varying,
    last_login_at timestamp without time zone,
    id_persona integer,
    socket_id character varying(255),
    primer_inicio_sesion timestamp without time zone
);


--
-- Name: detalle_agendas; Type: VIEW; Schema: administracion; Owner: -
--

CREATE VIEW administracion.detalle_agendas AS
 SELECT a.id,
    p.matricula_seguro,
    p.p_apellido,
    p.s_apellido,
    p.nombres,
    COALESCE(ult_afil.estado_vigencia, 'NO VIGENTE'::text) AS vigencia_actual,
    COALESCE(ult_inst.nombre_institucion, 'NO ASEGURADO'::character varying) AS nombre_institucion,
    esp.especialidad,
    med.p_apellido AS medico_p_apellido,
    med.s_apellido AS medico_s_apellido,
    med.nombres AS medico_nombres,
    a.fecha_agenda,
    a.hora_agenda,
    a.created_at,
    sp.nombre_servicio,
    u.name AS usuario_creacion,
    a.anulacion_ficha,
    a.fecha_anulacion,
    a.motivo_anulacion,
    a.id_suspension_horario
   FROM (((((((((plataforma.agenda a
     JOIN administracion.persona p ON ((a.id_persona = p.id)))
     LEFT JOIN LATERAL ( SELECT sub.id_registro AS id_afiliacion_record,
            sub.id_relacion_padre,
            sub.estado_vigencia,
            sub.fecha_afiliacion,
            sub.fecha_reafiliacion
           FROM ( SELECT t.id AS id_registro,
                    t.id_persona,
                    (t.estado_vigencia)::text AS estado_vigencia,
                    t.fecha_afiliacion,
                    t.fecha_reafiliacion,
                    NULL::bigint AS id_relacion_padre
                   FROM afiliacion.titular t
                  WHERE (p.id_tipo_asegurado = 1)
                UNION ALL
                 SELECT b.id,
                    b.id_persona,
                    (b.vigencia)::text AS vigencia,
                    b.fecha_afiliacion,
                    b.fecha_reafiliacion,
                    b.id_titular
                   FROM afiliacion.beneficiario b
                  WHERE (p.id_tipo_asegurado = ANY (ARRAY[2, 3, 4, 5, 6, 7, 12, 13]))
                UNION ALL
                 SELECT e.id,
                    e.id_persona,
                    'VIGENTE'::text AS text,
                    e.fecha_afiliacion,
                    e.fecha_reafiliacion,
                    NULL::bigint AS int8
                   FROM afiliacion.estudiante e
                  WHERE (p.id_tipo_asegurado = 11)
                UNION ALL
                 SELECT c.id,
                    c.id_persona,
                    'VIGENTE'::text AS text,
                    c.fecha_inicio,
                    c.fecha_inicio,
                    NULL::bigint AS int8
                   FROM vvdd.convenio c
                  WHERE (p.id_tipo_asegurado = 8)) sub
          WHERE (sub.id_persona = p.id)
          ORDER BY COALESCE(sub.fecha_reafiliacion, sub.fecha_afiliacion) DESC
         LIMIT 1) ult_afil ON (true))
     LEFT JOIN LATERAL ( SELECT COALESCE(t_inst.nombre, b_inst.nombre, (e_inst.nombre)::character varying, (conv_inst.nombre)::character varying, aint_inst.nombre) AS nombre_institucion
           FROM (((((( SELECT 1 AS "?column?") dummy
             LEFT JOIN LATERAL ( SELECT i.nombre
                   FROM (afiliacion.titular_institucion ti
                     JOIN aportes.institucion i ON ((i.id = ti.id_institucion)))
                  WHERE ((ti.id_titular = ult_afil.id_afiliacion_record) AND (p.id_tipo_asegurado = 1))
                 LIMIT 1) t_inst ON (true))
             LEFT JOIN LATERAL ( SELECT i.nombre
                   FROM (afiliacion.titular_institucion ti
                     JOIN aportes.institucion i ON ((i.id = ti.id_institucion)))
                  WHERE ((ti.id_titular = ult_afil.id_relacion_padre) AND (p.id_tipo_asegurado = ANY (ARRAY[2, 3, 4, 5, 6, 7, 12, 13])))
                 LIMIT 1) b_inst ON (true))
             LEFT JOIN ( SELECT 'UMSA ESTUDIANTES'::text AS nombre
                  WHERE (p.id_tipo_asegurado = 11)) e_inst ON (true))
             LEFT JOIN ( SELECT 'CONVENIO DE EMERGENCIA'::text AS nombre
                  WHERE (p.id_tipo_asegurado = 8)) conv_inst ON (true))
             LEFT JOIN LATERAL ( SELECT s.nombre_seguro AS nombre
                   FROM (vvdd.autorizacion_interior ai
                     JOIN vvdd.seguro_interior s ON ((s.id = ai.id_seguro_interior)))
                  WHERE ((ai.id = ult_afil.id_afiliacion_record) AND (p.id_tipo_asegurado = ANY (ARRAY[9, 10])))
                 LIMIT 1) aint_inst ON (true))) ult_inst ON (true))
     JOIN plataforma.asignacion_horario ah ON ((ah.id = a.id_asignacion_horario)))
     JOIN plataforma.especialista es ON ((es.id = ah.id_especialista)))
     JOIN administracion.especialidad esp ON ((esp.id = es.id_especialidad)))
     JOIN administracion.persona med ON ((med.id = es.id_persona)))
     JOIN plataforma.servicios_plataforma sp ON ((sp.id = a.id_servicio_plataforma)))
     JOIN administracion.users u ON ((u.id = a.id_user_created)))
  ORDER BY a.id;


--
-- Name: documentos_pdf; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.documentos_pdf (
    id integer NOT NULL,
    id_tipo_documento integer,
    codigo_seguridad character varying,
    modulo character varying,
    fecha_generado timestamp without time zone,
    cantidad_paginas integer,
    pertenece_a integer NOT NULL,
    fecha_vigencia_inicio date,
    fecha_vigencia_fin date,
    indefinido boolean,
    id_usuario_created integer
);


--
-- Name: documentos_pdf_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.documentos_pdf_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: documentos_pdf_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.documentos_pdf_id_seq OWNED BY administracion.documentos_pdf.id;


--
-- Name: especialidad_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.especialidad_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: especialidad_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.especialidad_id_seq OWNED BY administracion.especialidad.id;


--
-- Name: estado; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.estado (
    id integer NOT NULL,
    descripcion character varying,
    numero integer
);


--
-- Name: estado_civil; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.estado_civil (
    id integer NOT NULL,
    nombre character varying NOT NULL,
    id_user_created integer,
    id_user_updated integer,
    created_at timestamp without time zone,
    updated_at timestamp without time zone,
    sigla_asuss character varying
);


--
-- Name: estado_civil_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.estado_civil_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: estado_civil_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.estado_civil_id_seq OWNED BY administracion.estado_civil.id;


--
-- Name: failed_jobs; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.failed_jobs (
    id bigint NOT NULL,
    uuid character varying(255) NOT NULL,
    connection text NOT NULL,
    queue text NOT NULL,
    payload text NOT NULL,
    exception text NOT NULL,
    failed_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: failed_jobs_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.failed_jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: failed_jobs_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.failed_jobs_id_seq OWNED BY administracion.failed_jobs.id;


--
-- Name: imagen; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.imagen (
    id integer NOT NULL,
    nombre_imagen character varying NOT NULL,
    descripcion character varying,
    estado boolean,
    id_user_created integer,
    id_user_updated integer,
    created_at timestamp without time zone,
    updated_at timestamp without time zone
);


--
-- Name: imagen_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

ALTER TABLE administracion.imagen ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME administracion.imagen_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: job_batches; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.job_batches (
    id character varying(255) NOT NULL,
    name character varying(255) NOT NULL,
    total_jobs integer NOT NULL,
    pending_jobs integer NOT NULL,
    failed_jobs integer NOT NULL,
    failed_job_ids text NOT NULL,
    options text,
    cancelled_at integer,
    created_at integer NOT NULL,
    finished_at integer
);


--
-- Name: jobs; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.jobs (
    id bigint NOT NULL,
    queue character varying(255) NOT NULL,
    payload text NOT NULL,
    attempts smallint NOT NULL,
    reserved_at integer,
    available_at integer NOT NULL,
    created_at integer NOT NULL
);


--
-- Name: jobs_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: jobs_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.jobs_id_seq OWNED BY administracion.jobs.id;


--
-- Name: link_asuss; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.link_asuss (
    id integer NOT NULL,
    link text,
    descripcion character varying,
    estado boolean DEFAULT true,
    id_user_created integer,
    id_user_updated integer,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: link_asuss_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.link_asuss_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: link_asuss_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.link_asuss_id_seq OWNED BY administracion.link_asuss.id;


--
-- Name: link_servicio; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.link_servicio (
    id integer NOT NULL,
    nombre_servicio character varying,
    link_servicio character varying,
    estado boolean DEFAULT true,
    id_user_created integer,
    id_user_updated integer,
    created_at timestamp without time zone,
    updated_at timestamp without time zone,
    modulo character varying
);


--
-- Name: link_servicio_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.link_servicio_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: link_servicio_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.link_servicio_id_seq OWNED BY administracion.link_servicio.id;


--
-- Name: manuales; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.manuales (
    id bigint NOT NULL,
    modulo character varying(100) NOT NULL,
    titulo character varying(180) NOT NULL,
    descripcion text,
    version character varying(30) DEFAULT '1.0'::character varying NOT NULL,
    nombre_archivo character varying(255),
    ruta_ftp character varying(500),
    tamano_bytes bigint,
    estado boolean DEFAULT true NOT NULL,
    id_user_created bigint,
    id_user_updated bigint,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: manuales_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.manuales_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: manuales_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.manuales_id_seq OWNED BY administracion.manuales.id;


--
-- Name: migrations; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.migrations (
    id integer NOT NULL,
    migration character varying(255) NOT NULL,
    batch integer NOT NULL
);


--
-- Name: migrations_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.migrations_id_seq OWNED BY administracion.migrations.id;


--
-- Name: model_has_permissions; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.model_has_permissions (
    permission_id bigint NOT NULL,
    model_type character varying(255) NOT NULL,
    model_id bigint NOT NULL
);


--
-- Name: model_has_roles; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.model_has_roles (
    role_id bigint NOT NULL,
    model_type character varying(255) NOT NULL,
    model_id bigint NOT NULL
);


--
-- Name: municipio; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.municipio (
    id integer NOT NULL,
    nombre character varying NOT NULL,
    id_provincia integer NOT NULL,
    id_user_created integer,
    id_user_updated integer,
    created_at timestamp without time zone,
    updated_at timestamp without time zone,
    sigla_asuss integer
);


--
-- Name: municipio_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.municipio_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: municipio_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.municipio_id_seq OWNED BY administracion.municipio.id;


--
-- Name: notificaciones_usuarios; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.notificaciones_usuarios (
    id bigint NOT NULL,
    estado character varying(255) NOT NULL,
    prioridades integer NOT NULL,
    id_usu_emisor integer NOT NULL,
    id_usu_receptor integer NOT NULL,
    fecha_hora_enviada timestamp(0) without time zone NOT NULL,
    fecha_hora_leida timestamp(0) without time zone,
    fecha_hora_abierto timestamp(0) without time zone,
    asunto character varying(255) NOT NULL,
    mensaje text NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: notificaciones_usuarios_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.notificaciones_usuarios_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: notificaciones_usuarios_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.notificaciones_usuarios_id_seq OWNED BY administracion.notificaciones_usuarios.id;


--
-- Name: password_reset_tokens; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.password_reset_tokens (
    email character varying(255) NOT NULL,
    token character varying(255) NOT NULL,
    created_at timestamp(0) without time zone
);


--
-- Name: permissions; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.permissions (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    guard_name character varying(255) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    permissions_enabled boolean
);


--
-- Name: permissions_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.permissions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.permissions_id_seq OWNED BY administracion.permissions.id;


--
-- Name: persona_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.persona_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: persona_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.persona_id_seq OWNED BY administracion.persona.id;


--
-- Name: personal_access_tokens; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.personal_access_tokens (
    id bigint NOT NULL,
    tokenable_type character varying(255) NOT NULL,
    tokenable_id bigint NOT NULL,
    name character varying(255) NOT NULL,
    token character varying(64) NOT NULL,
    abilities text,
    last_used_at timestamp(0) without time zone,
    expires_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: personal_access_tokens_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.personal_access_tokens_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: personal_access_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.personal_access_tokens_id_seq OWNED BY administracion.personal_access_tokens.id;


--
-- Name: personal_ssu; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.personal_ssu (
    id integer DEFAULT nextval('administracion.persona_id_seq'::regclass) NOT NULL,
    id_persona integer,
    observacion character varying,
    id_user_created integer,
    id_user_updated integer,
    created_at timestamp without time zone,
    updated_at timestamp without time zone,
    cargo character varying,
    permanente boolean,
    fecha_ini_contrato date,
    fecha_fin_contrato date,
    estado boolean,
    interino boolean,
    mencion character varying,
    sigla_mencion character varying
);


--
-- Name: provincia; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.provincia (
    id integer NOT NULL,
    nombre character varying NOT NULL,
    id_departamento integer NOT NULL,
    id_user_created integer,
    id_user_updated integer,
    created_at timestamp without time zone,
    updated_at timestamp without time zone
);


--
-- Name: residencia; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.residencia (
    id integer NOT NULL,
    direccion character varying NOT NULL,
    nro_vivienda character varying(200) NOT NULL,
    id_zona integer NOT NULL,
    id_user_created integer,
    id_user_updated integer,
    created_at timestamp without time zone,
    updated_at timestamp without time zone,
    latitud text,
    longitud text
);


--
-- Name: servicio; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.servicio (
    id integer NOT NULL,
    servicio character varying NOT NULL,
    id_user_created integer,
    id_user_updated integer,
    created_at timestamp without time zone,
    updated_at timestamp without time zone,
    estado boolean
);


--
-- Name: tipo_asegurado; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.tipo_asegurado (
    id integer NOT NULL,
    tipo_asegurado character varying NOT NULL,
    id_user_created integer,
    id_user_updated integer,
    created_at timestamp without time zone,
    updated_at timestamp without time zone
);


--
-- Name: zona; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.zona (
    id integer NOT NULL,
    id_municipio integer NOT NULL,
    estado boolean,
    id_user_created integer,
    id_user_updated integer,
    created_at timestamp without time zone,
    updated_at timestamp without time zone,
    nombre character varying
);


--
-- Name: poblacion_asegurada; Type: VIEW; Schema: administracion; Owner: -
--

CREATE VIEW administracion.poblacion_asegurada AS
 SELECT p.matricula_seguro,
    p.ci,
    p.complemento,
    p.nombres,
    p.p_apellido,
    p.s_apellido,
    p.fecha_nacimiento,
    p.sexo,
    p.es_extranjero,
    p.grupo_sanguineo,
    p.alergias,
    p.afiliado,
    EXTRACT(year FROM age((CURRENT_DATE)::timestamp with time zone, (p.fecha_nacimiento)::timestamp with time zone)) AS edad,
    COALESCE(ta_hist.tipo_asegurado, ta.tipo_asegurado) AS tipo_asegurado,
    ec.nombre AS estado_civil,
    m.nombre AS municipio_nacimiento,
    prov.nombre AS provincia_nacimiento,
    dept.nombre AS departamento_nacimiento,
    COALESCE(hist_data.fecha_afiliacion, ult_afil.fecha_afiliacion) AS fecha_ingreso_ssu,
    COALESCE(hist_data.fecha_reafiliacion, ult_afil.fecha_reafiliacion) AS fecha_reafiliacion,
    COALESCE(hist_data.telefono, ult_afil.telefono) AS telefono,
    COALESCE(hist_data.telefono_referencia, ult_afil.telefono_referencia) AS telefono_referencia,
    COALESCE(hist_data.nombre_referencia, ult_afil.nombre_referencia) AS nombre_referencia,
    COALESCE(hist_data.observacion, ult_afil.observacion) AS observaciones,
    ult_afil.estado_vigencia AS vigencia_actual,
    ult_baja.motivo_baja_nombre AS motivo_baja,
    ult_afil.otras_limitaciones AS otras_limitaciones_interior,
    ult_especialidades.especialidades_concatenadas,
    ult_servicios.servicios_concatenados,
    r.nro_vivienda,
    r.direccion AS direccion_residencia,
    z.nombre AS nombre_zona,
    ult_inst.nombre_institucion,
    ult_inst.cargo_actual,
    ult_inst.tipo_institucion,
    ca.nombre AS nombre_carrera,
    fa.nombre AS nombre_facultad,
    COALESCE(hist_data.tipo_rentista, ult_afil.tipo_rentista) AS tipo_rentista
   FROM (((((((((((((((((administracion.persona p
     LEFT JOIN administracion.tipo_asegurado ta ON ((p.id_tipo_asegurado = ta.id)))
     LEFT JOIN administracion.estado_civil ec ON ((p.id_estado_civil = ec.id)))
     LEFT JOIN administracion.municipio m ON ((p.id_nacimiento_municipio = m.id)))
     LEFT JOIN administracion.provincia prov ON ((m.id_provincia = prov.id)))
     LEFT JOIN administracion.departamento dept ON ((prov.id_departamento = dept.id)))
     LEFT JOIN LATERAL ( SELECT h.id_tipo_asegurado AS tipo_historico,
            h.id_corresponde
           FROM vvdd.historial_asegurado h
          WHERE (h.id_persona = p.id)
          ORDER BY h.id DESC
         LIMIT 1) hist_record ON ((p.id_tipo_asegurado = 0)))
     LEFT JOIN LATERAL ( SELECT hist_data_sub.id_registro,
            hist_data_sub.fecha_afiliacion,
            hist_data_sub.fecha_reafiliacion,
            hist_data_sub.telefono,
            hist_data_sub.telefono_referencia,
            hist_data_sub.nombre_referencia,
            hist_data_sub.observacion,
            hist_data_sub.estado_vigencia,
            hist_data_sub.id_residencia,
            hist_data_sub.id_relacion_padre,
            hist_data_sub.tipo_titular_flag,
            hist_data_sub.id_carrera,
            hist_data_sub.otras_limitaciones,
            hist_data_sub.tipo_rentista
           FROM ( SELECT t.id AS id_registro,
                    t.fecha_afiliacion,
                    t.fecha_reafiliacion,
                    t.telefono,
                    t.telefono_referencia,
                    t.nombre_referencia,
                    t.observacion,
                    t.estado_vigencia,
                    t.id_residencia,
                    t.tipo_rentista,
                    NULL::bigint AS id_relacion_padre,
                    t.tipo_titular AS tipo_titular_flag,
                    NULL::bigint AS id_carrera,
                    NULL::character varying AS otras_limitaciones
                   FROM afiliacion.titular t
                  WHERE ((hist_record.tipo_historico = 1) AND (t.id = hist_record.id_corresponde))
                UNION ALL
                 SELECT b.id AS id_registro,
                    b.fecha_afiliacion,
                    b.fecha_reafiliacion,
                    b.telefono,
                    b.telefono_referencia,
                    b.nombre_referencia,
                    b.observacion,
                    b.vigencia AS estado_vigencia,
                    b.id_residencia,
                    NULL::character varying AS tipo_rentista,
                    b.id_titular AS id_relacion_padre,
                    NULL::boolean AS tipo_titular_flag,
                    NULL::bigint AS id_carrera,
                    NULL::character varying AS otras_limitaciones
                   FROM afiliacion.beneficiario b
                  WHERE ((hist_record.tipo_historico = ANY (ARRAY[2, 3, 4, 5, 6, 7, 12, 13])) AND (b.id = hist_record.id_corresponde))
                UNION ALL
                 SELECT e.id AS id_registro,
                    e.fecha_afiliacion,
                    e.fecha_reafiliacion,
                    e.telefono,
                    e.telefono_referencia,
                    e.nombre_referencia,
                    e.observacion,
                    'VIGENTE'::character varying AS estado_vigencia,
                    e.id_residencia,
                    NULL::character varying AS tipo_rentista,
                    NULL::bigint AS id_relacion_padre,
                    NULL::boolean AS tipo_titular_flag,
                    e.id_carrera,
                    NULL::character varying AS otras_limitaciones
                   FROM afiliacion.estudiante e
                  WHERE ((hist_record.tipo_historico = 11) AND (e.id = hist_record.id_corresponde))
                UNION ALL
                 SELECT c.id AS id_registro,
                    c.fecha_inicio AS fecha_afiliacion,
                    c.fecha_inicio AS fecha_reafiliacion,
                    NULL::integer AS telefono,
                    NULL::integer AS telefono_referencia,
                    NULL::character varying AS nombre_referencia,
                    c.observacion,
                    'VIGENTE'::character varying AS estado_vigencia,
                    NULL::bigint AS id_residencia,
                    NULL::character varying AS tipo_rentista,
                    NULL::bigint AS id_relacion_padre,
                    NULL::boolean AS tipo_titular_flag,
                    NULL::bigint AS id_carrera,
                    c.otras_limitaciones
                   FROM vvdd.convenio c
                  WHERE ((hist_record.tipo_historico = 8) AND (c.id = hist_record.id_corresponde))
                UNION ALL
                 SELECT ai.id AS id_registro,
                    ai.fecha_inicio AS fecha_afiliacion,
                    ai.fecha_inicio AS fecha_reafiliacion,
                    ai.telefono,
                    ai.telefono_referencia,
                    ai.datos_referencia AS nombre_referencia,
                    ai.observacion,
                    'VIGENTE'::character varying AS estado_vigencia,
                    NULL::bigint AS id_residencia,
                    NULL::character varying AS tipo_rentista,
                    NULL::bigint AS id_relacion_padre,
                    NULL::boolean AS tipo_titular_flag,
                    NULL::bigint AS id_carrera,
                    ai.otras_limitaciones
                   FROM vvdd.autorizacion_interior ai
                  WHERE ((hist_record.tipo_historico = ANY (ARRAY[9, 10])) AND (ai.id = hist_record.id_corresponde))) hist_data_sub
         LIMIT 1) hist_data ON ((hist_record.* IS NOT NULL)))
     LEFT JOIN administracion.tipo_asegurado ta_hist ON ((hist_record.tipo_historico = ta_hist.id)))
     LEFT JOIN LATERAL ( SELECT mb.motivo_baja AS motivo_baja_nombre
           FROM (vvdd.baja_institucional bi
             JOIN vvdd.motivo_baja mb ON ((mb.id = bi.id_motivo_baja)))
          WHERE (bi.id_persona = p.id)
          ORDER BY bi.fecha_baja_ssu DESC
         LIMIT 1) ult_baja ON ((hist_record.* IS NOT NULL)))
     LEFT JOIN LATERAL ( SELECT sub.id_registro AS id_afiliacion_record,
            sub.id_relacion_padre,
            sub.tipo_titular_flag,
            sub.fecha_afiliacion,
            sub.fecha_reafiliacion,
            sub.telefono,
            sub.telefono_referencia,
            sub.nombre_referencia,
            sub.observacion,
            sub.estado_vigencia,
            sub.id_residencia,
            sub.id_carrera,
            sub.otras_limitaciones,
            sub.tipo_rentista
           FROM ( SELECT titular.id AS id_registro,
                    titular.fecha_afiliacion,
                    titular.fecha_reafiliacion,
                    titular.telefono,
                    titular.telefono_referencia,
                    titular.nombre_referencia,
                    titular.observacion,
                    titular.estado_vigencia,
                    titular.id_residencia,
                    titular.tipo_rentista,
                    NULL::bigint AS id_relacion_padre,
                    titular.tipo_titular AS tipo_titular_flag,
                    NULL::bigint AS id_carrera,
                    NULL::character varying AS otras_limitaciones
                   FROM afiliacion.titular
                  WHERE (((titular.estado_vigencia)::text = ANY (ARRAY[('VIGENTE'::character varying)::text, ('CESANTE'::character varying)::text])) AND (titular.id_persona = p.id) AND (p.id_tipo_asegurado = 1))
                UNION ALL
                 SELECT beneficiario.id AS id_registro,
                    beneficiario.fecha_afiliacion,
                    beneficiario.fecha_reafiliacion,
                    beneficiario.telefono,
                    beneficiario.telefono_referencia,
                    beneficiario.nombre_referencia,
                    beneficiario.observacion,
                    beneficiario.vigencia AS estado_vigencia,
                    beneficiario.id_residencia,
                    NULL::character varying AS tipo_rentista,
                    beneficiario.id_titular AS id_relacion_padre,
                    NULL::boolean AS tipo_titular_flag,
                    NULL::bigint AS id_carrera,
                    NULL::character varying AS otras_limitaciones
                   FROM afiliacion.beneficiario
                  WHERE (((beneficiario.vigencia)::text = ANY (ARRAY[('VIGENTE'::character varying)::text, ('CESANTE'::character varying)::text])) AND (beneficiario.id_persona = p.id) AND (p.id_tipo_asegurado = ANY (ARRAY[2, 3, 4, 5, 6, 7, 12, 13])))
                UNION ALL
                 SELECT estudiante.id AS id_registro,
                    estudiante.fecha_afiliacion,
                    estudiante.fecha_reafiliacion,
                    estudiante.telefono,
                    estudiante.telefono_referencia,
                    estudiante.nombre_referencia,
                    estudiante.observacion,
                    'VIGENTE'::character varying AS estado_vigencia,
                    estudiante.id_residencia,
                    NULL::character varying AS tipo_rentista,
                    NULL::bigint AS id_relacion_padre,
                    NULL::boolean AS tipo_titular_flag,
                    estudiante.id_carrera,
                    NULL::character varying AS otras_limitaciones
                   FROM afiliacion.estudiante
                  WHERE ((estudiante.estado = true) AND (estudiante.id_persona = p.id) AND (p.id_tipo_asegurado = 11))
                UNION ALL
                 SELECT convenio.id AS id_registro,
                    convenio.fecha_inicio AS fecha_afiliacion,
                    convenio.fecha_inicio AS fecha_reafiliacion,
                    NULL::integer AS telefono,
                    NULL::integer AS telefono_referencia,
                    NULL::character varying AS nombre_referencia,
                    convenio.observacion,
                    'VIGENTE'::character varying AS estado_vigencia,
                    NULL::bigint AS id_residencia,
                    NULL::character varying AS tipo_rentista,
                    NULL::bigint AS id_relacion_padre,
                    NULL::boolean AS tipo_titular_flag,
                    NULL::bigint AS id_carrera,
                    convenio.otras_limitaciones
                   FROM vvdd.convenio
                  WHERE ((convenio.estado = true) AND (convenio.id_persona = p.id) AND (p.id_tipo_asegurado = 8))
                UNION ALL
                 SELECT autorizacion_interior.id AS id_registro,
                    autorizacion_interior.fecha_inicio AS fecha_afiliacion,
                    autorizacion_interior.fecha_inicio AS fecha_reafiliacion,
                    autorizacion_interior.telefono,
                    autorizacion_interior.telefono_referencia,
                    autorizacion_interior.datos_referencia AS nombre_referencia,
                    autorizacion_interior.observacion,
                    'VIGENTE'::character varying AS estado_vigencia,
                    NULL::bigint AS id_residencia,
                    NULL::character varying AS tipo_rentista,
                    NULL::bigint AS id_relacion_padre,
                    NULL::boolean AS tipo_titular_flag,
                    NULL::bigint AS id_carrera,
                    autorizacion_interior.otras_limitaciones
                   FROM vvdd.autorizacion_interior
                  WHERE ((autorizacion_interior.estado = true) AND ((autorizacion_interior.estado_validacion)::text = 'VALIDADO'::text) AND (autorizacion_interior.id_persona_interior = p.id) AND (p.id_tipo_asegurado = ANY (ARRAY[9, 10])))) sub
          ORDER BY COALESCE(sub.fecha_reafiliacion, sub.fecha_afiliacion) DESC
         LIMIT 1) ult_afil ON (true))
     LEFT JOIN administracion.residencia r ON ((r.id = COALESCE(hist_data.id_residencia, ult_afil.id_residencia))))
     LEFT JOIN administracion.zona z ON ((z.id = r.id_zona)))
     LEFT JOIN afiliacion.carrera ca ON ((ca.id = ult_afil.id_carrera)))
     LEFT JOIN afiliacion.facultad fa ON ((fa.id = ca.id_facultad)))
     LEFT JOIN LATERAL ( SELECT string_agg((sub.nombre_especialidad)::text, ', '::text) AS especialidades_concatenadas
           FROM ( SELECT e.especialidad AS nombre_especialidad
                   FROM ((vvdd.autorizacion_interior aint
                     JOIN vvdd.autorizacionint_especialidad aiesp ON ((aiesp.id_autorizacion_interior = aint.id)))
                     JOIN administracion.especialidad e ON ((e.id = aiesp.id_especialidad)))
                  WHERE ((aint.id = ult_afil.id_afiliacion_record) AND (p.id_tipo_asegurado = ANY (ARRAY[9, 10])))
                UNION ALL
                 SELECT e.especialidad AS nombre_especialidad
                   FROM ((vvdd.convenio conv
                     JOIN vvdd.convenio_especialidad cesp ON ((cesp.id_convenio = conv.id)))
                     JOIN administracion.especialidad e ON ((e.id = cesp.id_especialidad)))
                  WHERE ((conv.id = ult_afil.id_afiliacion_record) AND (p.id_tipo_asegurado = 8))) sub) ult_especialidades ON ((ult_afil.id_afiliacion_record IS NOT NULL)))
     LEFT JOIN LATERAL ( SELECT string_agg((sub.nombre_servicio)::text, ', '::text) AS servicios_concatenados
           FROM ( SELECT serv.servicio AS nombre_servicio
                   FROM ((vvdd.autorizacion_interior aint
                     JOIN vvdd.autorizacionint_servicio aiserv ON ((aiserv.id_autorizacion_interior = aint.id)))
                     JOIN administracion.servicio serv ON ((serv.id = aiserv.id_servicio)))
                  WHERE ((aint.id = ult_afil.id_afiliacion_record) AND (p.id_tipo_asegurado = ANY (ARRAY[9, 10])))
                UNION ALL
                 SELECT serv.servicio AS nombre_servicio
                   FROM ((vvdd.convenio conv
                     JOIN vvdd.convenio_servicio cserv ON ((cserv.id_convenio = conv.id)))
                     JOIN administracion.servicio serv ON ((serv.id = cserv.id_servicio)))
                  WHERE ((conv.id = ult_afil.id_afiliacion_record) AND (p.id_tipo_asegurado = 8))) sub) ult_servicios ON ((ult_afil.id_afiliacion_record IS NOT NULL)))
     LEFT JOIN LATERAL ( SELECT COALESCE(t_inst.nombre_institucion, b_inst.nombre_institucion, (e_inst.nombre_institucion)::character varying, (conv_inst.nombre_institucion)::character varying, aint_inst.nombre_institucion) AS nombre_institucion,
            COALESCE(t_inst.cargo_actual, b_inst.cargo_actual) AS cargo_actual,
            COALESCE(t_inst.tipo_institucion, b_inst.tipo_institucion) AS tipo_institucion
           FROM (((((( SELECT 1 AS "?column?") dummy_row
             LEFT JOIN LATERAL ( SELECT ti_sub.cargo_actual,
                    ti_sub.tipo_institucion,
                    i_sub.nombre AS nombre_institucion
                   FROM ((afiliacion.titular t
                     JOIN afiliacion.titular_institucion ti_sub ON ((ti_sub.id_titular = t.id)))
                     JOIN aportes.institucion i_sub ON ((i_sub.id = ti_sub.id_institucion)))
                  WHERE ((t.id = ult_afil.id_afiliacion_record) AND (t.tipo_titular = true) AND (p.id_tipo_asegurado = 1))
                  ORDER BY ti_sub.id
                 LIMIT 1) t_inst ON (true))
             LEFT JOIN LATERAL ( SELECT NULL::character varying AS cargo_actual,
                    ti_sub.tipo_institucion,
                    i_sub.nombre AS nombre_institucion
                   FROM ((afiliacion.titular t_padre
                     JOIN afiliacion.titular_institucion ti_sub ON ((ti_sub.id_titular = t_padre.id)))
                     JOIN aportes.institucion i_sub ON ((i_sub.id = ti_sub.id_institucion)))
                  WHERE ((t_padre.id = ult_afil.id_relacion_padre) AND (p.id_tipo_asegurado = ANY (ARRAY[2, 3, 4, 5, 6, 7, 12, 13])) AND (t_padre.tipo_titular = true))
                  ORDER BY ti_sub.id
                 LIMIT 1) b_inst ON (true))
             LEFT JOIN LATERAL ( SELECT NULL::character varying AS cargo_actual,
                    NULL::character varying AS tipo_institucion,
                    'UMSA ESTUDIANTES'::text AS nombre_institucion
                  WHERE (p.id_tipo_asegurado = 11)) e_inst ON (true))
             LEFT JOIN LATERAL ( SELECT NULL::character varying AS cargo_actual,
                    NULL::character varying AS tipo_institucion,
                    'CONVENIO DE EMERGENCIA'::text AS nombre_institucion
                  WHERE (p.id_tipo_asegurado = 8)) conv_inst ON (true))
             LEFT JOIN LATERAL ( SELECT NULL::character varying AS cargo_actual,
                    NULL::character varying AS tipo_institucion,
                    seg_int.nombre_seguro AS nombre_institucion
                   FROM (vvdd.autorizacion_interior aint
                     JOIN vvdd.seguro_interior seg_int ON ((seg_int.id = aint.id_seguro_interior)))
                  WHERE ((aint.id = ult_afil.id_afiliacion_record) AND ((aint.estado_validacion)::text = 'VALIDADO'::text) AND (aint.estado = true))
                  ORDER BY seg_int.id
                 LIMIT 1) aint_inst ON (true))) ult_inst ON (true))
  ORDER BY p.id;


--
-- Name: provincia_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.provincia_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: provincia_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.provincia_id_seq OWNED BY administracion.provincia.id;


--
-- Name: residencia_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.residencia_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: residencia_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.residencia_id_seq OWNED BY administracion.residencia.id;


--
-- Name: role_has_permissions; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.role_has_permissions (
    permission_id bigint NOT NULL,
    role_id bigint NOT NULL,
    created_at time without time zone,
    updated_at time without time zone,
    id_user_created integer,
    id_user_updated integer
);


--
-- Name: roles; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.roles (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    guard_name character varying(255) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    role_enabled boolean
);


--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.roles_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.roles_id_seq OWNED BY administracion.roles.id;


--
-- Name: seguimiento_obtencion_usuario; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.seguimiento_obtencion_usuario (
    id bigint NOT NULL,
    matricula_seguro character varying(50) NOT NULL,
    numero_ci character varying(20) NOT NULL,
    complemento_ci character varying(10),
    fecha_nacimiento date NOT NULL,
    ip_address character varying(45) NOT NULL,
    device_name character varying(255),
    captcha_token text NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    recuperado boolean
);


--
-- Name: seguimiento_obtencion_usuario_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.seguimiento_obtencion_usuario_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seguimiento_obtencion_usuario_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.seguimiento_obtencion_usuario_id_seq OWNED BY administracion.seguimiento_obtencion_usuario.id;


--
-- Name: servicio_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.servicio_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: servicio_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.servicio_id_seq OWNED BY administracion.servicio.id;


--
-- Name: sessions; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.sessions (
    id character varying(255) NOT NULL,
    user_id bigint,
    ip_address character varying(45),
    user_agent text,
    payload text NOT NULL,
    last_activity integer NOT NULL
);


--
-- Name: soporte_archivos_actas; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE soporte.soporte_archivos_actas (
    id integer NOT NULL,
    id_asignacion integer NOT NULL,
    nombre_archivo character varying(255) NOT NULL,
    ruta_url text NOT NULL,
    tipo_mime character varying(100),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: soporte_archivos_actas_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE soporte.soporte_archivos_actas_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: soporte_archivos_actas_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE soporte.soporte_archivos_actas_id_seq OWNED BY soporte.soporte_archivos_actas.id;


--
-- Name: soporte_asignaciones; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE soporte.soporte_asignaciones (
    id integer NOT NULL,
    id_solicitud_item integer NOT NULL,
    id_soporte bigint NOT NULL,
    id_asignado_por bigint NOT NULL,
    fecha_asignacion timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    fecha_inicio timestamp without time zone,
    fecha_fin timestamp without time zone,
    estado character varying(50) DEFAULT 'ASIGNADA'::character varying,
    observacion text,
    prioridad character varying(20) DEFAULT 'NORMAL'::character varying,
    fecha_en_camino timestamp without time zone,
    latitud_en_camino double precision,
    longitud_en_camino double precision,
    fecha_llegada timestamp without time zone,
    latitud_llegada double precision,
    longitud_llegada double precision,
    instrucciones_tecnico text
);


--
-- Name: soporte_asignaciones_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE soporte.soporte_asignaciones_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: soporte_asignaciones_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE soporte.soporte_asignaciones_id_seq OWNED BY soporte.soporte_asignaciones.id;


--
-- Name: soporte_calificaciones; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE soporte.soporte_calificaciones (
    id bigint NOT NULL,
    id_solicitud integer NOT NULL,
    id_asignacion integer NOT NULL,
    id_usuario bigint NOT NULL,
    id_tecnico bigint NOT NULL,
    calificacion character varying(20) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT soporte_calificaciones_calificacion_check CHECK (((calificacion)::text = ANY ((ARRAY['MUY_BIEN'::character varying, 'BIEN'::character varying, 'MAL'::character varying])::text[])))
);


--
-- Name: soporte_calificaciones_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE soporte.soporte_calificaciones_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: soporte_calificaciones_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE soporte.soporte_calificaciones_id_seq OWNED BY soporte.soporte_calificaciones.id;


--
-- Name: soporte_contadores_diarios; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE soporte.soporte_contadores_diarios (
    fecha date NOT NULL,
    ultimo_numero integer NOT NULL,
    CONSTRAINT soporte_contadores_diarios_ultimo_numero_check CHECK ((ultimo_numero > 0))
);


--
-- Name: soporte_fcm_tokens; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE soporte.soporte_fcm_tokens (
    id integer NOT NULL,
    id_usuario bigint NOT NULL,
    token_dispositivo character varying(255) NOT NULL,
    plataforma character varying(50),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: soporte_fcm_tokens_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE soporte.soporte_fcm_tokens_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: soporte_fcm_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE soporte.soporte_fcm_tokens_id_seq OWNED BY soporte.soporte_fcm_tokens.id;


--
-- Name: soporte_notificaciones; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE soporte.soporte_notificaciones (
    id bigint NOT NULL,
    id_usuario bigint NOT NULL,
    titulo character varying(180) NOT NULL,
    mensaje text NOT NULL,
    datos jsonb DEFAULT '{}'::jsonb NOT NULL,
    leida boolean DEFAULT false NOT NULL,
    creado_en timestamp with time zone DEFAULT now() NOT NULL,
    leida_en timestamp with time zone
);


--
-- Name: soporte_notificaciones_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE soporte.soporte_notificaciones_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: soporte_notificaciones_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE soporte.soporte_notificaciones_id_seq OWNED BY soporte.soporte_notificaciones.id;


--
-- Name: soporte_re_solicitudes; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE soporte.soporte_re_solicitudes (
    id integer NOT NULL,
    id_solicitud integer NOT NULL,
    fecha timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    motivo text NOT NULL
);


--
-- Name: soporte_re_solicitudes_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE soporte.soporte_re_solicitudes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: soporte_re_solicitudes_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE soporte.soporte_re_solicitudes_id_seq OWNED BY soporte.soporte_re_solicitudes.id;


--
-- Name: soporte_reasignaciones; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE soporte.soporte_reasignaciones (
    id integer NOT NULL,
    id_asignacion integer NOT NULL,
    id_de_soporte bigint NOT NULL,
    id_a_soporte bigint NOT NULL,
    justificacion text NOT NULL,
    fecha timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    rol_derivacion character varying(20),
    CONSTRAINT ck_soporte_reasignaciones_rol_derivacion CHECK (((rol_derivacion IS NULL) OR ((rol_derivacion)::text = ANY ((ARRAY['OPERADOR'::character varying, 'TECNICO'::character varying])::text[]))))
);


--
-- Name: soporte_reasignaciones_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE soporte.soporte_reasignaciones_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: soporte_reasignaciones_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE soporte.soporte_reasignaciones_id_seq OWNED BY soporte.soporte_reasignaciones.id;


--
-- Name: soporte_solicitud_adjuntos; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE soporte.soporte_solicitud_adjuntos (
    id bigint NOT NULL,
    id_solicitud integer NOT NULL,
    nombre_archivo character varying(255) NOT NULL,
    ruta_url text NOT NULL,
    tipo_mime character varying(120) NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: soporte_solicitud_adjuntos_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

ALTER TABLE soporte.soporte_solicitud_adjuntos ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME soporte.soporte_solicitud_adjuntos_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: soporte_solicitud_items; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE soporte.soporte_solicitud_items (
    id integer NOT NULL,
    id_solicitud integer NOT NULL,
    id_tipo_soporte integer NOT NULL,
    descripcion text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: soporte_solicitud_items_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE soporte.soporte_solicitud_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: soporte_solicitud_items_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE soporte.soporte_solicitud_items_id_seq OWNED BY soporte.soporte_solicitud_items.id;


--
-- Name: soporte_solicitudes; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE soporte.soporte_solicitudes (
    id integer NOT NULL,
    id_usuario bigint NOT NULL,
    piso character varying(50),
    oficina character varying(100),
    consultorio character varying(100),
    estado character varying(50) DEFAULT 'PENDIENTE'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    prioridad character varying(20) DEFAULT 'NORMAL'::character varying,
    es_manual boolean DEFAULT false NOT NULL,
    solicitante_manual character varying(180),
    codigo_ticket character varying(24) NOT NULL
);


--
-- Name: soporte_solicitudes_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE soporte.soporte_solicitudes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: soporte_solicitudes_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE soporte.soporte_solicitudes_id_seq OWNED BY soporte.soporte_solicitudes.id;


--
-- Name: soporte_tipo_opciones; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE soporte.soporte_tipo_opciones (
    id bigint NOT NULL,
    id_tipo_soporte integer NOT NULL,
    nombre character varying(120) NOT NULL,
    estado boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: soporte_tipo_opciones_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

ALTER TABLE soporte.soporte_tipo_opciones ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME soporte.soporte_tipo_opciones_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: soporte_tipos; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE soporte.soporte_tipos (
    id integer NOT NULL,
    nombre character varying(255) NOT NULL,
    estado boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: soporte_tipos_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE soporte.soporte_tipos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: soporte_tipos_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE soporte.soporte_tipos_id_seq OWNED BY soporte.soporte_tipos.id;


--
-- Name: soportes_usuarios_roles; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE soporte.soportes_usuarios_roles (
    id_usuario integer NOT NULL,
    rol_soporte character varying(20) NOT NULL,
    estado boolean DEFAULT true
);


--
-- Name: tipo_asegurado_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.tipo_asegurado_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tipo_asegurado_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.tipo_asegurado_id_seq OWNED BY administracion.tipo_asegurado.id;


--
-- Name: tipo_documento; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.tipo_documento (
    id integer NOT NULL,
    nombre character varying,
    descripcion character varying
);


--
-- Name: unidad; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.unidad (
    id integer NOT NULL,
    nombre character varying(100) NOT NULL,
    sigla character varying(100),
    id_unidad_dep integer,
    estado boolean,
    id_user_created integer,
    id_user_updated integer,
    created_at timestamp without time zone,
    updated_at timestamp without time zone,
    id_personal_ssu integer
);


--
-- Name: unidad_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.unidad_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: unidad_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.unidad_id_seq OWNED BY administracion.unidad.id;


--
-- Name: user_sessions; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.user_sessions (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    session_token character varying(255) NOT NULL,
    ip_address character varying(45),
    device_name character varying(255),
    user_agent text,
    login_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    logout_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: user_sessions_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.user_sessions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: user_sessions_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.user_sessions_id_seq OWNED BY administracion.user_sessions.id;


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.users_id_seq OWNED BY administracion.users.id;


--
-- Name: usuarios_api; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.usuarios_api (
    id bigint NOT NULL,
    id_user bigint NOT NULL,
    username character varying(255) NOT NULL,
    password character varying(255) NOT NULL,
    estado boolean DEFAULT true NOT NULL,
    password_changed_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    rol character varying(8) DEFAULT 'CONSULTA'::character varying NOT NULL,
    debe_cambiar_password boolean DEFAULT false NOT NULL,
    CONSTRAINT usuarios_api_password_no_vacio CHECK ((btrim((password)::text) <> ''::text)),
    CONSTRAINT usuarios_api_rol_check CHECK (((rol)::text = ANY ((ARRAY['ADMIN'::character varying, 'CONSULTA'::character varying])::text[]))),
    CONSTRAINT usuarios_api_username_no_vacio CHECK ((btrim((username)::text) <> ''::text))
);


--
-- Name: TABLE usuarios_api; Type: COMMENT; Schema: administracion; Owner: -
--

COMMENT ON TABLE administracion.usuarios_api IS 'Credenciales individuales de acceso a NestJS/documentacion. La aplicacion define los permisos; la tabla por si sola no concede acceso.';


--
-- Name: COLUMN usuarios_api.id_user; Type: COMMENT; Schema: administracion; Owner: -
--

COMMENT ON COLUMN administracion.usuarios_api.id_user IS 'Usuario institucional asociado. Una cuenta API por usuario.';


--
-- Name: COLUMN usuarios_api.username; Type: COMMENT; Schema: administracion; Owner: -
--

COMMENT ON COLUMN administracion.usuarios_api.username IS 'Inicializar con el email de administracion.users opcional. Identificador independiente: no se sincroniza automaticamente si cambia users.email.';


--
-- Name: COLUMN usuarios_api.password; Type: COMMENT; Schema: administracion; Owner: -
--

COMMENT ON COLUMN administracion.usuarios_api.password IS 'SOLO hash de la clave individual generado por el backend (bcrypt/Argon2id). Nunca texto plano. El CHECK de contenido no valida que sea un hash.';


--
-- Name: COLUMN usuarios_api.estado; Type: COMMENT; Schema: administracion; Owner: -
--

COMMENT ON COLUMN administracion.usuarios_api.estado IS 'Habilitacion de esta cuenta. El backend debe comprobar tambien el estado del usuario institucional.';


--
-- Name: COLUMN usuarios_api.password_changed_at; Type: COMMENT; Schema: administracion; Owner: -
--

COMMENT ON COLUMN administracion.usuarios_api.password_changed_at IS 'Fecha de asignacion inicial o de la ultima sustitucion del hash. Un rehash tambien actualiza esta fecha.';


--
-- Name: COLUMN usuarios_api.rol; Type: COMMENT; Schema: administracion; Owner: -
--

COMMENT ON COLUMN administracion.usuarios_api.rol IS 'ADMIN gestiona altas de cuentas Swagger; CONSULTA accede a documentacion y a su propio perfil. No concede roles sobre APIs institucionales.';


--
-- Name: COLUMN usuarios_api.debe_cambiar_password; Type: COMMENT; Schema: administracion; Owner: -
--

COMMENT ON COLUMN administracion.usuarios_api.debe_cambiar_password IS 'Las altas con clave temporal deben cambiarla en su perfil antes de acceder a la documentacion.';


--
-- Name: usuarios_api_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

ALTER TABLE administracion.usuarios_api ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME administracion.usuarios_api_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: videos; Type: TABLE; Schema: administracion; Owner: -
--

CREATE TABLE administracion.videos (
    id integer NOT NULL,
    nombre character varying,
    titulo character varying,
    descripcion character varying,
    ruta character varying,
    permanente boolean,
    fecha_inicio date,
    fecha_fin date,
    externo boolean,
    created_at timestamp without time zone,
    updated_at timestamp without time zone,
    id_user_created integer,
    id_user_updated integer,
    estado boolean
);


--
-- Name: videos_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.videos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: videos_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.videos_id_seq OWNED BY administracion.videos.id;


--
-- Name: vw_agenda_no_replicada; Type: VIEW; Schema: administracion; Owner: -
--

CREATE VIEW administracion.vw_agenda_no_replicada AS
 SELECT a.id AS id_agenda_tabla,
    ((api.datos_enviados -> 'agenda'::text) ->> 'id_agenda'::text) AS id_agenda_replica_log,
    a.replicado AS replicado_agenda,
    a.fecha_agenda,
    a.hora_agenda,
    ((api.datos_enviados -> 'agenda'::text) ->> 'ci_paciente'::text) AS ci_paciente,
    ((api.datos_enviados -> 'agenda'::text) ->> 'ci_medico'::text) AS ci_medico,
    ((api.datos_enviados -> 'agenda'::text) ->> 'matricula'::text) AS matricula,
    api.respuesta_servidor,
    api.datos_enviados,
    api.codigo_respuesta
   FROM plataforma.agenda a,
    administracion.api_replica_logs api
  WHERE ((a.id = (((api.datos_enviados -> 'agenda'::text) ->> 'id_agenda'::text))::integer) AND (a.replicado = false))
  ORDER BY a.id DESC;


--
-- Name: zona_id_seq; Type: SEQUENCE; Schema: administracion; Owner: -
--

CREATE SEQUENCE administracion.zona_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: zona_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: -
--

ALTER SEQUENCE administracion.zona_id_seq OWNED BY administracion.zona.id;


--
-- Name: acceso_asuss_token id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.acceso_asuss_token ALTER COLUMN id SET DEFAULT nextval('administracion.acceso_asuss_token_id_seq'::regclass);


--
-- Name: api_replica_logs id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.api_replica_logs ALTER COLUMN id SET DEFAULT nextval('administracion.api_replica_logs_id_seq'::regclass);


--
-- Name: api_replica_logs_apk id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.api_replica_logs_apk ALTER COLUMN id SET DEFAULT nextval('administracion.api_replica_logs_apk_id_seq'::regclass);


--
-- Name: certificados_no_afiliacion id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.certificados_no_afiliacion ALTER COLUMN id SET DEFAULT nextval('administracion.certificados_no_afiliacion_id_seq'::regclass);


--
-- Name: comunicado id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.comunicado ALTER COLUMN id SET DEFAULT nextval('administracion.comunicado_id_seq'::regclass);


--
-- Name: contrastacion_datos id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.contrastacion_datos ALTER COLUMN id SET DEFAULT nextval('administracion.contrastacion_datos_id_seq'::regclass);


--
-- Name: control_registro_asuss id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.control_registro_asuss ALTER COLUMN id SET DEFAULT nextval('administracion.control_registro_asuss_id_seq'::regclass);


--
-- Name: credencial_asuss id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.credencial_asuss ALTER COLUMN id SET DEFAULT nextval('administracion.credencial_asuss_id_seq'::regclass);


--
-- Name: departamento id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.departamento ALTER COLUMN id SET DEFAULT nextval('administracion.departamento_id_seq'::regclass);


--
-- Name: documentos_pdf id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.documentos_pdf ALTER COLUMN id SET DEFAULT nextval('administracion.documentos_pdf_id_seq'::regclass);


--
-- Name: especialidad id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.especialidad ALTER COLUMN id SET DEFAULT nextval('administracion.especialidad_id_seq'::regclass);


--
-- Name: estado_civil id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.estado_civil ALTER COLUMN id SET DEFAULT nextval('administracion.estado_civil_id_seq'::regclass);


--
-- Name: failed_jobs id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.failed_jobs ALTER COLUMN id SET DEFAULT nextval('administracion.failed_jobs_id_seq'::regclass);


--
-- Name: jobs id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.jobs ALTER COLUMN id SET DEFAULT nextval('administracion.jobs_id_seq'::regclass);


--
-- Name: link_asuss id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.link_asuss ALTER COLUMN id SET DEFAULT nextval('administracion.link_asuss_id_seq'::regclass);


--
-- Name: link_servicio id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.link_servicio ALTER COLUMN id SET DEFAULT nextval('administracion.link_servicio_id_seq'::regclass);


--
-- Name: manuales id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.manuales ALTER COLUMN id SET DEFAULT nextval('administracion.manuales_id_seq'::regclass);


--
-- Name: migrations id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.migrations ALTER COLUMN id SET DEFAULT nextval('administracion.migrations_id_seq'::regclass);


--
-- Name: municipio id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.municipio ALTER COLUMN id SET DEFAULT nextval('administracion.municipio_id_seq'::regclass);


--
-- Name: notificaciones_usuarios id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.notificaciones_usuarios ALTER COLUMN id SET DEFAULT nextval('administracion.notificaciones_usuarios_id_seq'::regclass);


--
-- Name: permissions id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.permissions ALTER COLUMN id SET DEFAULT nextval('administracion.permissions_id_seq'::regclass);


--
-- Name: persona id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.persona ALTER COLUMN id SET DEFAULT nextval('administracion.persona_id_seq'::regclass);


--
-- Name: personal_access_tokens id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.personal_access_tokens ALTER COLUMN id SET DEFAULT nextval('administracion.personal_access_tokens_id_seq'::regclass);


--
-- Name: provincia id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.provincia ALTER COLUMN id SET DEFAULT nextval('administracion.provincia_id_seq'::regclass);


--
-- Name: residencia id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.residencia ALTER COLUMN id SET DEFAULT nextval('administracion.residencia_id_seq'::regclass);


--
-- Name: roles id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.roles ALTER COLUMN id SET DEFAULT nextval('administracion.roles_id_seq'::regclass);


--
-- Name: seguimiento_obtencion_usuario id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.seguimiento_obtencion_usuario ALTER COLUMN id SET DEFAULT nextval('administracion.seguimiento_obtencion_usuario_id_seq'::regclass);


--
-- Name: servicio id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.servicio ALTER COLUMN id SET DEFAULT nextval('administracion.servicio_id_seq'::regclass);


--
-- Name: soporte_archivos_actas id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_archivos_actas ALTER COLUMN id SET DEFAULT nextval('soporte.soporte_archivos_actas_id_seq'::regclass);


--
-- Name: soporte_asignaciones id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_asignaciones ALTER COLUMN id SET DEFAULT nextval('soporte.soporte_asignaciones_id_seq'::regclass);


--
-- Name: soporte_calificaciones id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_calificaciones ALTER COLUMN id SET DEFAULT nextval('soporte.soporte_calificaciones_id_seq'::regclass);


--
-- Name: soporte_fcm_tokens id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_fcm_tokens ALTER COLUMN id SET DEFAULT nextval('soporte.soporte_fcm_tokens_id_seq'::regclass);


--
-- Name: soporte_notificaciones id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_notificaciones ALTER COLUMN id SET DEFAULT nextval('soporte.soporte_notificaciones_id_seq'::regclass);


--
-- Name: soporte_re_solicitudes id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_re_solicitudes ALTER COLUMN id SET DEFAULT nextval('soporte.soporte_re_solicitudes_id_seq'::regclass);


--
-- Name: soporte_reasignaciones id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_reasignaciones ALTER COLUMN id SET DEFAULT nextval('soporte.soporte_reasignaciones_id_seq'::regclass);


--
-- Name: soporte_solicitud_items id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_solicitud_items ALTER COLUMN id SET DEFAULT nextval('soporte.soporte_solicitud_items_id_seq'::regclass);


--
-- Name: soporte_solicitudes id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_solicitudes ALTER COLUMN id SET DEFAULT nextval('soporte.soporte_solicitudes_id_seq'::regclass);


--
-- Name: soporte_tipos id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_tipos ALTER COLUMN id SET DEFAULT nextval('soporte.soporte_tipos_id_seq'::regclass);


--
-- Name: tipo_asegurado id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.tipo_asegurado ALTER COLUMN id SET DEFAULT nextval('administracion.tipo_asegurado_id_seq'::regclass);


--
-- Name: unidad id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.unidad ALTER COLUMN id SET DEFAULT nextval('administracion.unidad_id_seq'::regclass);


--
-- Name: user_sessions id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.user_sessions ALTER COLUMN id SET DEFAULT nextval('administracion.user_sessions_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.users ALTER COLUMN id SET DEFAULT nextval('administracion.users_id_seq'::regclass);


--
-- Name: videos id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.videos ALTER COLUMN id SET DEFAULT nextval('administracion.videos_id_seq'::regclass);


--
-- Name: zona id; Type: DEFAULT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.zona ALTER COLUMN id SET DEFAULT nextval('administracion.zona_id_seq'::regclass);


--
-- Name: acceso_asuss_token acceso_asuss_token_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.acceso_asuss_token
    ADD CONSTRAINT acceso_asuss_token_pkey PRIMARY KEY (id);


--
-- Name: failed_jobs administracion_failed_jobs_uuid_unique; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.failed_jobs
    ADD CONSTRAINT administracion_failed_jobs_uuid_unique UNIQUE (uuid);


--
-- Name: permissions administracion_permissions_name_guard_name_unique; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.permissions
    ADD CONSTRAINT administracion_permissions_name_guard_name_unique UNIQUE (name, guard_name);


--
-- Name: personal_access_tokens administracion_personal_access_tokens_token_unique; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.personal_access_tokens
    ADD CONSTRAINT administracion_personal_access_tokens_token_unique UNIQUE (token);


--
-- Name: roles administracion_roles_name_guard_name_unique; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.roles
    ADD CONSTRAINT administracion_roles_name_guard_name_unique UNIQUE (name, guard_name);


--
-- Name: users administracion_users_email_unique; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.users
    ADD CONSTRAINT administracion_users_email_unique UNIQUE (email);


--
-- Name: api_replica_logs_apk api_replica_logs_apk_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.api_replica_logs_apk
    ADD CONSTRAINT api_replica_logs_apk_pkey PRIMARY KEY (id);


--
-- Name: api_replica_logs api_replica_logs_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.api_replica_logs
    ADD CONSTRAINT api_replica_logs_pkey PRIMARY KEY (id);


--
-- Name: cache_locks cache_locks_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.cache_locks
    ADD CONSTRAINT cache_locks_pkey PRIMARY KEY (key);


--
-- Name: cache cache_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.cache
    ADD CONSTRAINT cache_pkey PRIMARY KEY (key);


--
-- Name: certificados_no_afiliacion certificados_no_afiliacion_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.certificados_no_afiliacion
    ADD CONSTRAINT certificados_no_afiliacion_pkey PRIMARY KEY (id);


--
-- Name: comunicado comunicado_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.comunicado
    ADD CONSTRAINT comunicado_pkey PRIMARY KEY (id);


--
-- Name: contrastacion_datos contrastacion_datos_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.contrastacion_datos
    ADD CONSTRAINT contrastacion_datos_pkey PRIMARY KEY (id);


--
-- Name: control_registro_asuss control_registro_asuss_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.control_registro_asuss
    ADD CONSTRAINT control_registro_asuss_pkey PRIMARY KEY (id);


--
-- Name: credencial_asuss credencial_asuss_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.credencial_asuss
    ADD CONSTRAINT credencial_asuss_pkey PRIMARY KEY (id);


--
-- Name: departamento departamento_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.departamento
    ADD CONSTRAINT departamento_pkey PRIMARY KEY (id);


--
-- Name: documentos_pdf documentos_pdf_codigo_seguridad_key; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.documentos_pdf
    ADD CONSTRAINT documentos_pdf_codigo_seguridad_key UNIQUE (codigo_seguridad);


--
-- Name: documentos_pdf documentos_pdf_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.documentos_pdf
    ADD CONSTRAINT documentos_pdf_pkey PRIMARY KEY (id);


--
-- Name: especialidad especialidad_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.especialidad
    ADD CONSTRAINT especialidad_pkey PRIMARY KEY (id);


--
-- Name: estado_civil estado_civil_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.estado_civil
    ADD CONSTRAINT estado_civil_pkey PRIMARY KEY (id);


--
-- Name: estado estado_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.estado
    ADD CONSTRAINT estado_pkey PRIMARY KEY (id);


--
-- Name: failed_jobs failed_jobs_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.failed_jobs
    ADD CONSTRAINT failed_jobs_pkey PRIMARY KEY (id);


--
-- Name: imagen imagen_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.imagen
    ADD CONSTRAINT imagen_pkey PRIMARY KEY (id);


--
-- Name: job_batches job_batches_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.job_batches
    ADD CONSTRAINT job_batches_pkey PRIMARY KEY (id);


--
-- Name: jobs jobs_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.jobs
    ADD CONSTRAINT jobs_pkey PRIMARY KEY (id);


--
-- Name: link_asuss link_asuss_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.link_asuss
    ADD CONSTRAINT link_asuss_pkey PRIMARY KEY (id);


--
-- Name: link_servicio link_servicio_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.link_servicio
    ADD CONSTRAINT link_servicio_pkey PRIMARY KEY (id);


--
-- Name: manuales manuales_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.manuales
    ADD CONSTRAINT manuales_pkey PRIMARY KEY (id);


--
-- Name: migrations migrations_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.migrations
    ADD CONSTRAINT migrations_pkey PRIMARY KEY (id);


--
-- Name: model_has_permissions model_has_permissions_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.model_has_permissions
    ADD CONSTRAINT model_has_permissions_pkey PRIMARY KEY (permission_id, model_id, model_type);


--
-- Name: model_has_roles model_has_roles_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.model_has_roles
    ADD CONSTRAINT model_has_roles_pkey PRIMARY KEY (role_id, model_id, model_type);


--
-- Name: municipio municipio_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.municipio
    ADD CONSTRAINT municipio_pkey PRIMARY KEY (id);


--
-- Name: notificaciones_usuarios notificaciones_usuarios_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.notificaciones_usuarios
    ADD CONSTRAINT notificaciones_usuarios_pkey PRIMARY KEY (id);


--
-- Name: password_reset_tokens password_reset_tokens_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_pkey PRIMARY KEY (email);


--
-- Name: permissions permissions_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.permissions
    ADD CONSTRAINT permissions_pkey PRIMARY KEY (id);


--
-- Name: persona persona_clave_unica_key; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.persona
    ADD CONSTRAINT persona_clave_unica_key UNIQUE (clave_unica);


--
-- Name: persona persona_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.persona
    ADD CONSTRAINT persona_pkey PRIMARY KEY (id);


--
-- Name: personal_access_tokens personal_access_tokens_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.personal_access_tokens
    ADD CONSTRAINT personal_access_tokens_pkey PRIMARY KEY (id);


--
-- Name: personal_ssu personal_ssu_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.personal_ssu
    ADD CONSTRAINT personal_ssu_pkey PRIMARY KEY (id);


--
-- Name: provincia provincia_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.provincia
    ADD CONSTRAINT provincia_pkey PRIMARY KEY (id);


--
-- Name: residencia residencia_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.residencia
    ADD CONSTRAINT residencia_pkey PRIMARY KEY (id);


--
-- Name: role_has_permissions role_has_permissions_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.role_has_permissions
    ADD CONSTRAINT role_has_permissions_pkey PRIMARY KEY (permission_id, role_id);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: seguimiento_obtencion_usuario seguimiento_obtencion_usuario_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.seguimiento_obtencion_usuario
    ADD CONSTRAINT seguimiento_obtencion_usuario_pkey PRIMARY KEY (id);


--
-- Name: servicio servicio_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.servicio
    ADD CONSTRAINT servicio_pkey PRIMARY KEY (id);


--
-- Name: sessions sessions_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.sessions
    ADD CONSTRAINT sessions_pkey PRIMARY KEY (id);


--
-- Name: soporte_archivos_actas soporte_archivos_actas_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_archivos_actas
    ADD CONSTRAINT soporte_archivos_actas_pkey PRIMARY KEY (id);


--
-- Name: soporte_asignaciones soporte_asignaciones_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_asignaciones
    ADD CONSTRAINT soporte_asignaciones_pkey PRIMARY KEY (id);


--
-- Name: soporte_calificaciones soporte_calificaciones_id_solicitud_key; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_calificaciones
    ADD CONSTRAINT soporte_calificaciones_id_solicitud_key UNIQUE (id_solicitud);


--
-- Name: soporte_calificaciones soporte_calificaciones_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_calificaciones
    ADD CONSTRAINT soporte_calificaciones_pkey PRIMARY KEY (id);


--
-- Name: soporte_contadores_diarios soporte_contadores_diarios_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_contadores_diarios
    ADD CONSTRAINT soporte_contadores_diarios_pkey PRIMARY KEY (fecha);


--
-- Name: soporte_fcm_tokens soporte_fcm_tokens_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_fcm_tokens
    ADD CONSTRAINT soporte_fcm_tokens_pkey PRIMARY KEY (id);


--
-- Name: soporte_notificaciones soporte_notificaciones_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_notificaciones
    ADD CONSTRAINT soporte_notificaciones_pkey PRIMARY KEY (id);


--
-- Name: soporte_re_solicitudes soporte_re_solicitudes_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_re_solicitudes
    ADD CONSTRAINT soporte_re_solicitudes_pkey PRIMARY KEY (id);


--
-- Name: soporte_reasignaciones soporte_reasignaciones_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_reasignaciones
    ADD CONSTRAINT soporte_reasignaciones_pkey PRIMARY KEY (id);


--
-- Name: soporte_solicitud_adjuntos soporte_solicitud_adjuntos_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_solicitud_adjuntos
    ADD CONSTRAINT soporte_solicitud_adjuntos_pkey PRIMARY KEY (id);


--
-- Name: soporte_solicitud_items soporte_solicitud_items_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_solicitud_items
    ADD CONSTRAINT soporte_solicitud_items_pkey PRIMARY KEY (id);


--
-- Name: soporte_solicitudes soporte_solicitudes_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_solicitudes
    ADD CONSTRAINT soporte_solicitudes_pkey PRIMARY KEY (id);


--
-- Name: soporte_tipo_opciones soporte_tipo_opciones_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_tipo_opciones
    ADD CONSTRAINT soporte_tipo_opciones_pkey PRIMARY KEY (id);


--
-- Name: soporte_tipos soporte_tipos_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_tipos
    ADD CONSTRAINT soporte_tipos_pkey PRIMARY KEY (id);


--
-- Name: tipo_documento tipoDocumento_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.tipo_documento
    ADD CONSTRAINT "tipoDocumento_pkey" PRIMARY KEY (id);


--
-- Name: tipo_asegurado tipo_asegurado_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.tipo_asegurado
    ADD CONSTRAINT tipo_asegurado_pkey PRIMARY KEY (id);


--
-- Name: unidad unidad_nombre_key; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.unidad
    ADD CONSTRAINT unidad_nombre_key UNIQUE (nombre);


--
-- Name: unidad unidad_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.unidad
    ADD CONSTRAINT unidad_pkey PRIMARY KEY (id);


--
-- Name: soporte_tipo_opciones uq_soporte_tipo_opciones_tipo_nombre; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_tipo_opciones
    ADD CONSTRAINT uq_soporte_tipo_opciones_tipo_nombre UNIQUE (id_tipo_soporte, nombre);


--
-- Name: user_sessions user_sessions_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.user_sessions
    ADD CONSTRAINT user_sessions_pkey PRIMARY KEY (id);


--
-- Name: users users_id_persona_key; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.users
    ADD CONSTRAINT users_id_persona_key UNIQUE (id_persona);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: usuarios_api usuarios_api_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.usuarios_api
    ADD CONSTRAINT usuarios_api_pkey PRIMARY KEY (id);


--
-- Name: usuarios_api usuarios_api_user_unique; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.usuarios_api
    ADD CONSTRAINT usuarios_api_user_unique UNIQUE (id_user);


--
-- Name: videos videos_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.videos
    ADD CONSTRAINT videos_pkey PRIMARY KEY (id);


--
-- Name: zona zona_nombre_key; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.zona
    ADD CONSTRAINT zona_nombre_key UNIQUE (nombre);


--
-- Name: zona zona_pkey; Type: CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.zona
    ADD CONSTRAINT zona_pkey PRIMARY KEY (id);


--
-- Name: administracion_jobs_queue_index; Type: INDEX; Schema: administracion; Owner: -
--

CREATE INDEX administracion_jobs_queue_index ON administracion.jobs USING btree (queue);


--
-- Name: administracion_personal_access_tokens_tokenable_type_tokenable_; Type: INDEX; Schema: administracion; Owner: -
--

CREATE INDEX administracion_personal_access_tokens_tokenable_type_tokenable_ ON administracion.personal_access_tokens USING btree (tokenable_type, tokenable_id);


--
-- Name: administracion_sessions_last_activity_index; Type: INDEX; Schema: administracion; Owner: -
--

CREATE INDEX administracion_sessions_last_activity_index ON administracion.sessions USING btree (last_activity);


--
-- Name: administracion_sessions_user_id_index; Type: INDEX; Schema: administracion; Owner: -
--

CREATE INDEX administracion_sessions_user_id_index ON administracion.sessions USING btree (user_id);


--
-- Name: idx_persona_ci; Type: INDEX; Schema: administracion; Owner: -
--

CREATE INDEX idx_persona_ci ON administracion.persona USING btree (ci);


--
-- Name: idx_persona_id_tipo_asegurado; Type: INDEX; Schema: administracion; Owner: -
--

CREATE INDEX idx_persona_id_tipo_asegurado ON administracion.persona USING btree (id_tipo_asegurado);


--
-- Name: idx_persona_matricula_seguro; Type: INDEX; Schema: administracion; Owner: -
--

CREATE INDEX idx_persona_matricula_seguro ON administracion.persona USING btree (matricula_seguro);


--
-- Name: idx_soporte_calificaciones_tecnico; Type: INDEX; Schema: administracion; Owner: -
--

CREATE INDEX idx_soporte_calificaciones_tecnico ON soporte.soporte_calificaciones USING btree (id_tecnico, created_at DESC);


--
-- Name: idx_soporte_notificaciones_usuario_creado; Type: INDEX; Schema: administracion; Owner: -
--

CREATE INDEX idx_soporte_notificaciones_usuario_creado ON soporte.soporte_notificaciones USING btree (id_usuario, creado_en DESC);


--
-- Name: idx_soporte_notificaciones_usuario_no_leida; Type: INDEX; Schema: administracion; Owner: -
--

CREATE INDEX idx_soporte_notificaciones_usuario_no_leida ON soporte.soporte_notificaciones USING btree (id_usuario, leida) WHERE (leida = false);


--
-- Name: idx_soporte_solicitud_adjuntos_solicitud; Type: INDEX; Schema: administracion; Owner: -
--

CREATE INDEX idx_soporte_solicitud_adjuntos_solicitud ON soporte.soporte_solicitud_adjuntos USING btree (id_solicitud);


--
-- Name: idx_soporte_tipo_opciones_tipo_estado; Type: INDEX; Schema: administracion; Owner: -
--

CREATE INDEX idx_soporte_tipo_opciones_tipo_estado ON soporte.soporte_tipo_opciones USING btree (id_tipo_soporte, estado);


--
-- Name: model_has_permissions_model_id_model_type_index; Type: INDEX; Schema: administracion; Owner: -
--

CREATE INDEX model_has_permissions_model_id_model_type_index ON administracion.model_has_permissions USING btree (model_id, model_type);


--
-- Name: model_has_roles_model_id_model_type_index; Type: INDEX; Schema: administracion; Owner: -
--

CREATE INDEX model_has_roles_model_id_model_type_index ON administracion.model_has_roles USING btree (model_id, model_type);


--
-- Name: uq_soporte_solicitudes_codigo_ticket; Type: INDEX; Schema: administracion; Owner: -
--

CREATE UNIQUE INDEX uq_soporte_solicitudes_codigo_ticket ON soporte.soporte_solicitudes USING btree (codigo_ticket);


--
-- Name: usuarios_api_username_unique; Type: INDEX; Schema: administracion; Owner: -
--

CREATE UNIQUE INDEX usuarios_api_username_unique ON administracion.usuarios_api USING btree (lower(btrim((username)::text)));


--
-- Name: persona tr_audit_persona; Type: TRIGGER; Schema: administracion; Owner: -
--

CREATE TRIGGER tr_audit_persona AFTER INSERT OR DELETE OR UPDATE ON administracion.persona FOR EACH ROW EXECUTE FUNCTION audit.fn_audit_persona();

ALTER TABLE administracion.persona DISABLE TRIGGER tr_audit_persona;


--
-- Name: users tr_audit_users; Type: TRIGGER; Schema: administracion; Owner: -
--

CREATE TRIGGER tr_audit_users AFTER INSERT OR DELETE OR UPDATE ON administracion.users FOR EACH ROW EXECUTE FUNCTION audit.fn_audit_users();


--
-- Name: soporte_solicitudes trg_generar_codigo_ticket_diario; Type: TRIGGER; Schema: administracion; Owner: -
--

CREATE TRIGGER trg_generar_codigo_ticket_diario BEFORE INSERT ON soporte.soporte_solicitudes FOR EACH ROW EXECUTE FUNCTION soporte.generar_codigo_ticket_diario();


--
-- Name: credencial_asuss trigger_actualizar_estado_anterior; Type: TRIGGER; Schema: administracion; Owner: -
--

CREATE TRIGGER trigger_actualizar_estado_anterior BEFORE INSERT ON administracion.credencial_asuss FOR EACH ROW EXECUTE FUNCTION administracion.actualizar_estado_anterior();


--
-- Name: persona trigger_actualizar_valor_complemento_nulo; Type: TRIGGER; Schema: administracion; Owner: -
--

CREATE TRIGGER trigger_actualizar_valor_complemento_nulo BEFORE INSERT ON administracion.persona FOR EACH ROW EXECUTE FUNCTION administracion.actualizar_valor_complemento_nulo();

ALTER TABLE administracion.persona DISABLE TRIGGER trigger_actualizar_valor_complemento_nulo;


--
-- Name: usuarios_api usuarios_api_auditoria; Type: TRIGGER; Schema: administracion; Owner: -
--

CREATE TRIGGER usuarios_api_auditoria BEFORE INSERT OR UPDATE ON administracion.usuarios_api FOR EACH ROW EXECUTE FUNCTION administracion.usuarios_api_actualizar_auditoria();


--
-- Name: persona verificar_apellidos; Type: TRIGGER; Schema: administracion; Owner: -
--

CREATE TRIGGER verificar_apellidos BEFORE INSERT OR UPDATE ON administracion.persona FOR EACH ROW EXECUTE FUNCTION administracion.verificar_apellidos_trigger();

ALTER TABLE administracion.persona DISABLE TRIGGER verificar_apellidos;


--
-- Name: acceso_asuss_token acceso_asuss_token_id_user_created_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.acceso_asuss_token
    ADD CONSTRAINT acceso_asuss_token_id_user_created_fkey FOREIGN KEY (id_user_created) REFERENCES administracion.users(id);


--
-- Name: model_has_permissions administracion_model_has_permissions_permission_id_foreign; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.model_has_permissions
    ADD CONSTRAINT administracion_model_has_permissions_permission_id_foreign FOREIGN KEY (permission_id) REFERENCES administracion.permissions(id) ON DELETE CASCADE;


--
-- Name: model_has_roles administracion_model_has_roles_role_id_foreign; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.model_has_roles
    ADD CONSTRAINT administracion_model_has_roles_role_id_foreign FOREIGN KEY (role_id) REFERENCES administracion.roles(id) ON DELETE CASCADE;


--
-- Name: role_has_permissions administracion_role_has_permissions_permission_id_foreign; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.role_has_permissions
    ADD CONSTRAINT administracion_role_has_permissions_permission_id_foreign FOREIGN KEY (permission_id) REFERENCES administracion.permissions(id) ON DELETE CASCADE;


--
-- Name: role_has_permissions administracion_role_has_permissions_role_id_foreign; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.role_has_permissions
    ADD CONSTRAINT administracion_role_has_permissions_role_id_foreign FOREIGN KEY (role_id) REFERENCES administracion.roles(id) ON DELETE CASCADE;


--
-- Name: user_sessions administracion_user_sessions_user_id_foreign; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.user_sessions
    ADD CONSTRAINT administracion_user_sessions_user_id_foreign FOREIGN KEY (user_id) REFERENCES administracion.users(id) ON DELETE CASCADE;


--
-- Name: comunicado comunicado_id_user_created_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.comunicado
    ADD CONSTRAINT comunicado_id_user_created_fkey FOREIGN KEY (id_user_created) REFERENCES administracion.users(id);


--
-- Name: comunicado comunicado_id_user_updated_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.comunicado
    ADD CONSTRAINT comunicado_id_user_updated_fkey FOREIGN KEY (id_user_updated) REFERENCES administracion.users(id);


--
-- Name: comunicado comunicado_id_usuario_emisor_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.comunicado
    ADD CONSTRAINT comunicado_id_usuario_emisor_fkey FOREIGN KEY (id_usuario_emisor) REFERENCES administracion.users(id);


--
-- Name: contrastacion_datos contrastacion_datos_id_persona_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.contrastacion_datos
    ADD CONSTRAINT contrastacion_datos_id_persona_fkey FOREIGN KEY (id_persona) REFERENCES administracion.persona(id);


--
-- Name: contrastacion_datos contrastacion_datos_id_tipo_asegurado_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.contrastacion_datos
    ADD CONSTRAINT contrastacion_datos_id_tipo_asegurado_fkey FOREIGN KEY (id_tipo_asegurado) REFERENCES administracion.tipo_asegurado(id);


--
-- Name: contrastacion_datos contrastacion_datos_id_user_created_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.contrastacion_datos
    ADD CONSTRAINT contrastacion_datos_id_user_created_fkey FOREIGN KEY (id_user_created) REFERENCES administracion.users(id);


--
-- Name: contrastacion_datos contrastacion_datos_id_user_updated_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.contrastacion_datos
    ADD CONSTRAINT contrastacion_datos_id_user_updated_fkey FOREIGN KEY (id_user_updated) REFERENCES administracion.users(id);


--
-- Name: control_registro_asuss control_registro_asuss_id_institucion_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.control_registro_asuss
    ADD CONSTRAINT control_registro_asuss_id_institucion_fkey FOREIGN KEY (id_institucion) REFERENCES aportes.institucion(id);


--
-- Name: control_registro_asuss control_registro_asuss_id_persona_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.control_registro_asuss
    ADD CONSTRAINT control_registro_asuss_id_persona_fkey FOREIGN KEY (id_persona) REFERENCES administracion.persona(id);


--
-- Name: control_registro_asuss control_registro_asuss_id_tipo_asegurado_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.control_registro_asuss
    ADD CONSTRAINT control_registro_asuss_id_tipo_asegurado_fkey FOREIGN KEY (id_tipo_asegurado) REFERENCES administracion.tipo_asegurado(id);


--
-- Name: control_registro_asuss control_registro_asuss_id_titular_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.control_registro_asuss
    ADD CONSTRAINT control_registro_asuss_id_titular_fkey FOREIGN KEY (id_titular) REFERENCES afiliacion.titular(id);


--
-- Name: control_registro_asuss control_registro_asuss_id_user_created_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.control_registro_asuss
    ADD CONSTRAINT control_registro_asuss_id_user_created_fkey FOREIGN KEY (id_user_created) REFERENCES administracion.users(id);


--
-- Name: control_registro_asuss control_registro_asuss_id_user_updated_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.control_registro_asuss
    ADD CONSTRAINT control_registro_asuss_id_user_updated_fkey FOREIGN KEY (id_user_updated) REFERENCES administracion.users(id);


--
-- Name: credencial_asuss credencial_asuss_id_user_created_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.credencial_asuss
    ADD CONSTRAINT credencial_asuss_id_user_created_fkey FOREIGN KEY (id_user_created) REFERENCES administracion.users(id);


--
-- Name: credencial_asuss credencial_asuss_id_user_updated_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.credencial_asuss
    ADD CONSTRAINT credencial_asuss_id_user_updated_fkey FOREIGN KEY (id_user_updated) REFERENCES administracion.users(id);


--
-- Name: departamento departamento_id_user_created_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.departamento
    ADD CONSTRAINT departamento_id_user_created_fkey FOREIGN KEY (id_user_created) REFERENCES administracion.users(id);


--
-- Name: departamento departamento_id_user_updated_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.departamento
    ADD CONSTRAINT departamento_id_user_updated_fkey FOREIGN KEY (id_user_updated) REFERENCES administracion.users(id);


--
-- Name: documentos_pdf documentos_pdf_id_tipo_documento_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.documentos_pdf
    ADD CONSTRAINT documentos_pdf_id_tipo_documento_fkey FOREIGN KEY (id_tipo_documento) REFERENCES administracion.tipo_documento(id);


--
-- Name: documentos_pdf documentos_pdf_id_usuario_created_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.documentos_pdf
    ADD CONSTRAINT documentos_pdf_id_usuario_created_fkey FOREIGN KEY (id_usuario_created) REFERENCES administracion.users(id);


--
-- Name: especialidad especialidad_id_user_created_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.especialidad
    ADD CONSTRAINT especialidad_id_user_created_fkey FOREIGN KEY (id_user_created) REFERENCES administracion.users(id);


--
-- Name: especialidad especialidad_id_user_updated_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.especialidad
    ADD CONSTRAINT especialidad_id_user_updated_fkey FOREIGN KEY (id_user_updated) REFERENCES administracion.users(id);


--
-- Name: estado_civil estado_civil_id_user_created_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.estado_civil
    ADD CONSTRAINT estado_civil_id_user_created_fkey FOREIGN KEY (id_user_created) REFERENCES administracion.users(id);


--
-- Name: estado_civil estado_civil_id_user_updated_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.estado_civil
    ADD CONSTRAINT estado_civil_id_user_updated_fkey FOREIGN KEY (id_user_updated) REFERENCES administracion.users(id);


--
-- Name: unidad fk_personal_ssu; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.unidad
    ADD CONSTRAINT fk_personal_ssu FOREIGN KEY (id_personal_ssu) REFERENCES administracion.personal_ssu(id);


--
-- Name: soporte_archivos_actas fk_soporte_actas_asignacion; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_archivos_actas
    ADD CONSTRAINT fk_soporte_actas_asignacion FOREIGN KEY (id_asignacion) REFERENCES soporte.soporte_asignaciones(id) ON DELETE CASCADE;


--
-- Name: soporte_asignaciones fk_soporte_asignacion_item; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_asignaciones
    ADD CONSTRAINT fk_soporte_asignacion_item FOREIGN KEY (id_solicitud_item) REFERENCES soporte.soporte_solicitud_items(id) ON DELETE CASCADE;


--
-- Name: soporte_asignaciones fk_soporte_asignacion_operador; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_asignaciones
    ADD CONSTRAINT fk_soporte_asignacion_operador FOREIGN KEY (id_asignado_por) REFERENCES administracion.users(id);


--
-- Name: soporte_asignaciones fk_soporte_asignacion_soporte; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_asignaciones
    ADD CONSTRAINT fk_soporte_asignacion_soporte FOREIGN KEY (id_soporte) REFERENCES administracion.users(id);


--
-- Name: soporte_fcm_tokens fk_soporte_fcm_usuario; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_fcm_tokens
    ADD CONSTRAINT fk_soporte_fcm_usuario FOREIGN KEY (id_usuario) REFERENCES administracion.users(id) ON DELETE CASCADE;


--
-- Name: soporte_solicitud_items fk_soporte_item_solicitud; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_solicitud_items
    ADD CONSTRAINT fk_soporte_item_solicitud FOREIGN KEY (id_solicitud) REFERENCES soporte.soporte_solicitudes(id) ON DELETE CASCADE;


--
-- Name: soporte_solicitud_items fk_soporte_item_tipo; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_solicitud_items
    ADD CONSTRAINT fk_soporte_item_tipo FOREIGN KEY (id_tipo_soporte) REFERENCES soporte.soporte_tipos(id);


--
-- Name: soporte_reasignaciones fk_soporte_reasignacion_a; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_reasignaciones
    ADD CONSTRAINT fk_soporte_reasignacion_a FOREIGN KEY (id_a_soporte) REFERENCES administracion.users(id);


--
-- Name: soporte_reasignaciones fk_soporte_reasignacion_asignacion; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_reasignaciones
    ADD CONSTRAINT fk_soporte_reasignacion_asignacion FOREIGN KEY (id_asignacion) REFERENCES soporte.soporte_asignaciones(id) ON DELETE CASCADE;


--
-- Name: soporte_reasignaciones fk_soporte_reasignacion_de; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_reasignaciones
    ADD CONSTRAINT fk_soporte_reasignacion_de FOREIGN KEY (id_de_soporte) REFERENCES administracion.users(id);


--
-- Name: soporte_re_solicitudes fk_soporte_resolicitud_solicitud; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_re_solicitudes
    ADD CONSTRAINT fk_soporte_resolicitud_solicitud FOREIGN KEY (id_solicitud) REFERENCES soporte.soporte_solicitudes(id) ON DELETE CASCADE;


--
-- Name: soporte_solicitud_adjuntos fk_soporte_solicitud_adjuntos_solicitud; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_solicitud_adjuntos
    ADD CONSTRAINT fk_soporte_solicitud_adjuntos_solicitud FOREIGN KEY (id_solicitud) REFERENCES soporte.soporte_solicitudes(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: soporte_solicitudes fk_soporte_solicitud_usuario; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_solicitudes
    ADD CONSTRAINT fk_soporte_solicitud_usuario FOREIGN KEY (id_usuario) REFERENCES administracion.users(id) ON DELETE CASCADE;


--
-- Name: soporte_tipo_opciones fk_soporte_tipo_opciones_tipo; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_tipo_opciones
    ADD CONSTRAINT fk_soporte_tipo_opciones_tipo FOREIGN KEY (id_tipo_soporte) REFERENCES soporte.soporte_tipos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: unidad fk_unidad_dep; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.unidad
    ADD CONSTRAINT fk_unidad_dep FOREIGN KEY (id_unidad_dep) REFERENCES administracion.unidad(id);


--
-- Name: imagen imagen_id_user_created_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.imagen
    ADD CONSTRAINT imagen_id_user_created_fkey FOREIGN KEY (id_user_created) REFERENCES administracion.users(id) NOT VALID;


--
-- Name: imagen imagen_id_user_updated_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.imagen
    ADD CONSTRAINT imagen_id_user_updated_fkey FOREIGN KEY (id_user_updated) REFERENCES administracion.users(id) NOT VALID;


--
-- Name: link_asuss link_asuss_id_user_created_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.link_asuss
    ADD CONSTRAINT link_asuss_id_user_created_fkey FOREIGN KEY (id_user_created) REFERENCES administracion.users(id);


--
-- Name: link_asuss link_asuss_id_user_updated_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.link_asuss
    ADD CONSTRAINT link_asuss_id_user_updated_fkey FOREIGN KEY (id_user_updated) REFERENCES administracion.users(id);


--
-- Name: link_servicio link_servicio_id_user_created_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.link_servicio
    ADD CONSTRAINT link_servicio_id_user_created_fkey FOREIGN KEY (id_user_created) REFERENCES administracion.users(id);


--
-- Name: link_servicio link_servicio_id_user_updated_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.link_servicio
    ADD CONSTRAINT link_servicio_id_user_updated_fkey FOREIGN KEY (id_user_updated) REFERENCES administracion.users(id);


--
-- Name: municipio municipio_id_provincia_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.municipio
    ADD CONSTRAINT municipio_id_provincia_fkey FOREIGN KEY (id_provincia) REFERENCES administracion.provincia(id);


--
-- Name: municipio municipio_id_user_created_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.municipio
    ADD CONSTRAINT municipio_id_user_created_fkey FOREIGN KEY (id_user_created) REFERENCES administracion.users(id);


--
-- Name: municipio municipio_id_user_updated_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.municipio
    ADD CONSTRAINT municipio_id_user_updated_fkey FOREIGN KEY (id_user_updated) REFERENCES administracion.users(id);


--
-- Name: persona persona_id_departamento_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.persona
    ADD CONSTRAINT persona_id_departamento_fkey FOREIGN KEY (id_dept_exp) REFERENCES administracion.departamento(id);


--
-- Name: persona persona_id_estado_civil_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.persona
    ADD CONSTRAINT persona_id_estado_civil_fkey FOREIGN KEY (id_estado_civil) REFERENCES administracion.estado_civil(id);


--
-- Name: persona persona_id_municipio_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.persona
    ADD CONSTRAINT persona_id_municipio_fkey FOREIGN KEY (id_nacimiento_municipio) REFERENCES administracion.municipio(id);


--
-- Name: persona persona_id_tipo_asegurado_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.persona
    ADD CONSTRAINT persona_id_tipo_asegurado_fkey FOREIGN KEY (id_tipo_asegurado) REFERENCES administracion.tipo_asegurado(id);


--
-- Name: persona persona_id_user_created_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.persona
    ADD CONSTRAINT persona_id_user_created_fkey FOREIGN KEY (id_user_created) REFERENCES administracion.users(id);


--
-- Name: persona persona_id_user_updated_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.persona
    ADD CONSTRAINT persona_id_user_updated_fkey FOREIGN KEY (id_user_updated) REFERENCES administracion.users(id);


--
-- Name: personal_ssu personal_ssu_id_persona_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.personal_ssu
    ADD CONSTRAINT personal_ssu_id_persona_fkey FOREIGN KEY (id_persona) REFERENCES administracion.persona(id);


--
-- Name: personal_ssu personal_ssu_id_user_created_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.personal_ssu
    ADD CONSTRAINT personal_ssu_id_user_created_fkey FOREIGN KEY (id_user_created) REFERENCES administracion.users(id);


--
-- Name: personal_ssu personal_ssu_id_user_updated_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.personal_ssu
    ADD CONSTRAINT personal_ssu_id_user_updated_fkey FOREIGN KEY (id_user_updated) REFERENCES administracion.users(id);


--
-- Name: provincia provincia_id_departamento_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.provincia
    ADD CONSTRAINT provincia_id_departamento_fkey FOREIGN KEY (id_departamento) REFERENCES administracion.departamento(id);


--
-- Name: provincia provincia_id_user_created_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.provincia
    ADD CONSTRAINT provincia_id_user_created_fkey FOREIGN KEY (id_user_created) REFERENCES administracion.users(id);


--
-- Name: provincia provincia_id_user_updated_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.provincia
    ADD CONSTRAINT provincia_id_user_updated_fkey FOREIGN KEY (id_user_updated) REFERENCES administracion.users(id);


--
-- Name: residencia residencia_id_user_created_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.residencia
    ADD CONSTRAINT residencia_id_user_created_fkey FOREIGN KEY (id_user_created) REFERENCES administracion.users(id);


--
-- Name: residencia residencia_id_user_updated_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.residencia
    ADD CONSTRAINT residencia_id_user_updated_fkey FOREIGN KEY (id_user_updated) REFERENCES administracion.users(id);


--
-- Name: residencia residencia_id_zona_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.residencia
    ADD CONSTRAINT residencia_id_zona_fkey FOREIGN KEY (id_zona) REFERENCES administracion.zona(id);


--
-- Name: servicio servicio_id_user_created_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.servicio
    ADD CONSTRAINT servicio_id_user_created_fkey FOREIGN KEY (id_user_created) REFERENCES administracion.users(id);


--
-- Name: servicio servicio_id_user_updated_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.servicio
    ADD CONSTRAINT servicio_id_user_updated_fkey FOREIGN KEY (id_user_updated) REFERENCES administracion.users(id);


--
-- Name: soporte_calificaciones soporte_calificaciones_id_asignacion_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_calificaciones
    ADD CONSTRAINT soporte_calificaciones_id_asignacion_fkey FOREIGN KEY (id_asignacion) REFERENCES soporte.soporte_asignaciones(id);


--
-- Name: soporte_calificaciones soporte_calificaciones_id_solicitud_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY soporte.soporte_calificaciones
    ADD CONSTRAINT soporte_calificaciones_id_solicitud_fkey FOREIGN KEY (id_solicitud) REFERENCES soporte.soporte_solicitudes(id) ON DELETE CASCADE;


--
-- Name: tipo_asegurado tipo_asegurado_id_user_created_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.tipo_asegurado
    ADD CONSTRAINT tipo_asegurado_id_user_created_fkey FOREIGN KEY (id_user_created) REFERENCES administracion.users(id);


--
-- Name: tipo_asegurado tipo_asegurado_id_user_updated_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.tipo_asegurado
    ADD CONSTRAINT tipo_asegurado_id_user_updated_fkey FOREIGN KEY (id_user_updated) REFERENCES administracion.users(id);


--
-- Name: unidad unidad_id_user_created_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.unidad
    ADD CONSTRAINT unidad_id_user_created_fkey FOREIGN KEY (id_user_created) REFERENCES administracion.users(id);


--
-- Name: unidad unidad_id_user_updated_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.unidad
    ADD CONSTRAINT unidad_id_user_updated_fkey FOREIGN KEY (id_user_updated) REFERENCES administracion.users(id);


--
-- Name: users users_id_persona_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.users
    ADD CONSTRAINT users_id_persona_fkey FOREIGN KEY (id_persona) REFERENCES administracion.persona(id);


--
-- Name: usuarios_api usuarios_api_user_fk; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.usuarios_api
    ADD CONSTRAINT usuarios_api_user_fk FOREIGN KEY (id_user) REFERENCES administracion.users(id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: videos videos_id_user_created_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.videos
    ADD CONSTRAINT videos_id_user_created_fkey FOREIGN KEY (id_user_created) REFERENCES administracion.users(id);


--
-- Name: videos videos_id_user_updated_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.videos
    ADD CONSTRAINT videos_id_user_updated_fkey FOREIGN KEY (id_user_updated) REFERENCES administracion.users(id);


--
-- Name: zona zona_id_municipio_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.zona
    ADD CONSTRAINT zona_id_municipio_fkey FOREIGN KEY (id_municipio) REFERENCES administracion.municipio(id);


--
-- Name: zona zona_id_user_created_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.zona
    ADD CONSTRAINT zona_id_user_created_fkey FOREIGN KEY (id_user_created) REFERENCES administracion.users(id);


--
-- Name: zona zona_id_user_updated_fkey; Type: FK CONSTRAINT; Schema: administracion; Owner: -
--

ALTER TABLE ONLY administracion.zona
    ADD CONSTRAINT zona_id_user_updated_fkey FOREIGN KEY (id_user_updated) REFERENCES administracion.users(id);


--
-- PostgreSQL database dump complete
--

\unrestrict LwbUGOHvPbaCTpC45C3NH15YQThk1m01FWXuoiCXZuqdeRqHoag5N99jHWPYBq8

