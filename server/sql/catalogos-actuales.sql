--
-- PostgreSQL database dump
--

\restrict cHiLYDWbfkfPfH1ZUR5LfkG9GAczaip2VBs81K3cjo6IhiRg97B3eE7FVkrRMFP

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
-- Data for Name: soporte_tipos; Type: TABLE DATA; Schema: soporte; Owner: -
--

COPY soporte.soporte_tipos (id, nombre, estado, created_at, updated_at) FROM stdin;
1	Problema de Hardware	t	2026-11-20 10:58:05.348653	2026-11-20 10:58:05.348653
2	Sistemas Institucionales	t	2026-11-20 10:58:05.348653	2026-11-20 10:58:05.348653
3	Programas y ofimáticas	t	2026-11-20 10:58:05.348653	2026-11-20 10:58:05.348653
4	Redes e Internet	t	2026-11-20 10:58:05.348653	2026-11-20 10:58:05.348653
\.


--
-- Data for Name: soporte_tipo_opciones; Type: TABLE DATA; Schema: soporte; Owner: -
--

COPY soporte.soporte_tipo_opciones (id, id_tipo_soporte, nombre, estado, created_at, updated_at) FROM stdin;
1	1	Monitor	t	2026-11-20 18:32:42.986621	2026-11-20 18:32:42.986621
2	1	Teclado	t	2026-11-20 19:03:04.457726	2026-11-20 19:03:04.457726
3	1	Mouse	t	2026-11-20 19:03:24.771023	2026-11-20 19:03:24.771023
4	1	Otros	t	2026-11-20 19:03:30.244578	2026-11-20 19:03:30.244578
5	2	Sigho V2 Salud	t	2026-11-20 19:03:55.794406	2026-11-20 19:04:08.306396
6	2	Sigho V2 Financiero	t	2026-11-20 19:05:33.176359	2026-11-20 19:05:33.176359
7	3	Word	t	2026-11-20 19:05:48.784079	2026-11-20 19:05:48.784079
8	3	Excel	t	2026-11-20 19:05:56.45945	2026-11-20 19:05:56.45945
9	4	Sin Internet	t	2026-11-20 19:06:15.720451	2026-11-20 19:06:15.720451
10	3	Otros	t	2026-11-20 19:06:21.394628	2026-11-20 19:06:21.394628
11	2	Otros	t	2026-11-20 19:06:26.373415	2026-11-20 19:06:26.373415
12	4	Otros	t	2026-11-20 19:06:32.930663	2026-11-20 19:06:32.930663
13	1	Cpu	t	2026-11-24 21:44:20.716599	2026-11-24 21:44:20.716599
\.


--
-- Data for Name: soportes_usuarios_roles; Type: TABLE DATA; Schema: soporte; Owner: -
--

COPY soporte.soportes_usuarios_roles (id_usuario, rol_soporte, estado) FROM stdin;
22551	ADMINISTRADOR	t
16451	OPERADOR	t
48	TECNICO	t
22551	TECNICO	t
15918	TECNICO	t
23314	TECNICO	f
23314	OPERADOR	f
14645	TECNICO	t
16451	TECNICO	t
1	ADMINISTRADOR	t
1	TECNICO	t
1	OPERADOR	t
14645	OPERADOR	t
22551	OPERADOR	t
22551	USUARIO	t
11419	TECNICO	t
32	USUARIO	t
16451	ADMINISTRADOR	f
1	USUARIO	t
11419	OPERADOR	f
\.


--
-- Name: soporte_tipo_opciones_id_seq; Type: SEQUENCE SET; Schema: soporte; Owner: -
--

SELECT pg_catalog.setval('soporte.soporte_tipo_opciones_id_seq', 13, true);


--
-- Name: soporte_tipos_id_seq; Type: SEQUENCE SET; Schema: soporte; Owner: -
--

SELECT pg_catalog.setval('soporte.soporte_tipos_id_seq', 4, true);


--
-- PostgreSQL database dump complete
--

\unrestrict cHiLYDWbfkfPfH1ZUR5LfkG9GAczaip2VBs81K3cjo6IhiRg97B3eE7FVkrRMFP

