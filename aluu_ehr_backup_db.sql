--
-- PostgreSQL database dump
-- username aluu_ehr1

\restrict CuqC1UHOzTSpfBHtRuvHy6UVbaJ09tUpKSsU1gDjhH4fA2cKcDMqmtGFf7BLUiR

-- Dumped from database version 18.7 (Debian 18.7-1.pgdg12+5)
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
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

-- *not* creating schema, since initdb creates it


--
-- Name: pg_trgm; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pg_trgm WITH SCHEMA public;


--
-- Name: EXTENSION pg_trgm; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pg_trgm IS 'text similarity measurement and index searching based on trigrams';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: appointments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.appointments (
    id bigint NOT NULL,
    patient_id integer NOT NULL,
    scheduled_at timestamp with time zone NOT NULL,
    reason character varying(300) NOT NULL,
    notes text,
    status character varying(20) DEFAULT 'Scheduled'::character varying NOT NULL,
    created_by integer NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT appointments_status_check CHECK (((status)::text = ANY ((ARRAY['Scheduled'::character varying, 'Completed'::character varying, 'Cancelled'::character varying, 'No-show'::character varying])::text[])))
);


--
-- Name: appointments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.appointments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: appointments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.appointments_id_seq OWNED BY public.appointments.id;


--
-- Name: audit_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.audit_log (
    id bigint NOT NULL,
    user_id integer,
    action character varying(40) NOT NULL,
    entity character varying(30) NOT NULL,
    entity_id integer,
    details jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: audit_log_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.audit_log_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: audit_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.audit_log_id_seq OWNED BY public.audit_log.id;


--
-- Name: clinical_notes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.clinical_notes (
    id bigint NOT NULL,
    patient_id integer NOT NULL,
    visit_id integer,
    note_type character varying(30) DEFAULT 'Progress'::character varying NOT NULL,
    subject character varying(160),
    body text NOT NULL,
    created_by integer NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: clinical_notes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.clinical_notes_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: clinical_notes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.clinical_notes_id_seq OWNED BY public.clinical_notes.id;


--
-- Name: lab_orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lab_orders (
    id bigint NOT NULL,
    patient_id integer NOT NULL,
    visit_id integer,
    test_name character varying(160) NOT NULL,
    clinical_notes text,
    status character varying(20) DEFAULT 'Ordered'::character varying NOT NULL,
    ordered_by integer NOT NULL,
    ordered_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT lab_orders_status_check CHECK (((status)::text = ANY ((ARRAY['Ordered'::character varying, 'Collected'::character varying, 'Processing'::character varying, 'Completed'::character varying, 'Cancelled'::character varying])::text[])))
);


--
-- Name: lab_orders_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lab_orders_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lab_orders_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lab_orders_id_seq OWNED BY public.lab_orders.id;


--
-- Name: lab_results; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lab_results (
    id bigint NOT NULL,
    order_id bigint NOT NULL,
    result_text text NOT NULL,
    result_unit character varying(50),
    reference_range character varying(100),
    abnormal_flag character varying(20),
    reported_by integer NOT NULL,
    reported_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT lab_results_abnormal_flag_check CHECK (((abnormal_flag)::text = ANY ((ARRAY['Normal'::character varying, 'Low'::character varying, 'High'::character varying, 'Critical'::character varying, 'Not assessed'::character varying])::text[])))
);


--
-- Name: lab_results_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lab_results_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lab_results_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lab_results_id_seq OWNED BY public.lab_results.id;


--
-- Name: patient_number_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.patient_number_seq
    START WITH 1000
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: patients; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.patients (
    id integer NOT NULL,
    patient_number character varying(20) DEFAULT ('PT-'::text || nextval('public.patient_number_seq'::regclass)) NOT NULL,
    first_name character varying(80) NOT NULL,
    last_name character varying(80) NOT NULL,
    date_of_birth date NOT NULL,
    sex character varying(10) NOT NULL,
    phone character varying(30) NOT NULL,
    phone_digits character varying(30) NOT NULL,
    email character varying(120),
    address text,
    emergency_contact_name character varying(120),
    emergency_contact_phone character varying(30),
    allergies text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by integer,
    updated_by integer,
    CONSTRAINT patients_date_of_birth_check CHECK ((date_of_birth <= CURRENT_DATE)),
    CONSTRAINT patients_sex_check CHECK (((sex)::text = ANY ((ARRAY['Female'::character varying, 'Male'::character varying, 'Other'::character varying, 'Unknown'::character varying])::text[])))
);


--
-- Name: patients_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.patients_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: patients_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.patients_id_seq OWNED BY public.patients.id;


--
-- Name: prescriptions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.prescriptions (
    id bigint NOT NULL,
    patient_id integer NOT NULL,
    visit_id integer,
    medication_name character varying(160) NOT NULL,
    strength character varying(80),
    dose character varying(120) NOT NULL,
    route character varying(40) NOT NULL,
    frequency character varying(120) NOT NULL,
    duration character varying(80),
    quantity character varying(80),
    instructions text,
    status character varying(20) DEFAULT 'Active'::character varying NOT NULL,
    prescribed_by integer NOT NULL,
    prescribed_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT prescriptions_status_check CHECK (((status)::text = ANY ((ARRAY['Active'::character varying, 'Dispensed'::character varying, 'Discontinued'::character varying, 'Cancelled'::character varying])::text[])))
);


--
-- Name: prescriptions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.prescriptions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: prescriptions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.prescriptions_id_seq OWNED BY public.prescriptions.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id integer NOT NULL,
    username character varying(50) NOT NULL,
    password_hash text NOT NULL,
    full_name character varying(120) NOT NULL,
    role character varying(20) DEFAULT 'registrar'::character varying NOT NULL,
    requested_role character varying(50),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    approval_status character varying(20) DEFAULT 'pending'::character varying NOT NULL,
    approved_by integer,
    approved_at timestamp with time zone,
    rejected_at timestamp with time zone,
    CONSTRAINT users_approval_status_check CHECK (((approval_status)::text = ANY ((ARRAY['pending'::character varying, 'approved'::character varying, 'rejected'::character varying])::text[]))),
    CONSTRAINT users_role_check CHECK (((role)::text = ANY ((ARRAY['registrar'::character varying, 'nurse'::character varying, 'doctor'::character varying, 'lab_technician'::character varying, 'pharmacist'::character varying, 'admin'::character varying])::text[])))
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: visits; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.visits (
    id integer NOT NULL,
    patient_id integer NOT NULL,
    status character varying(40) DEFAULT 'Checked In / Pending Triage'::character varying NOT NULL,
    arrival_mode character varying(20) DEFAULT 'Walk-in'::character varying NOT NULL,
    chief_complaint text,
    checked_in_by integer,
    checked_in_at timestamp with time zone DEFAULT now() NOT NULL,
    triage_started_by integer,
    triage_started_at timestamp with time zone,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT visits_arrival_mode_check CHECK (((arrival_mode)::text = ANY ((ARRAY['Walk-in'::character varying, 'Ambulance'::character varying, 'Referral'::character varying, 'Transfer'::character varying])::text[]))),
    CONSTRAINT visits_status_check CHECK (((status)::text = ANY ((ARRAY['Checked In / Pending Triage'::character varying, 'In Triage'::character varying, 'Triaged'::character varying, 'Cancelled'::character varying])::text[])))
);


--
-- Name: visits_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.visits_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: visits_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.visits_id_seq OWNED BY public.visits.id;


--
-- Name: appointments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointments ALTER COLUMN id SET DEFAULT nextval('public.appointments_id_seq'::regclass);


--
-- Name: audit_log id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_log ALTER COLUMN id SET DEFAULT nextval('public.audit_log_id_seq'::regclass);


--
-- Name: clinical_notes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clinical_notes ALTER COLUMN id SET DEFAULT nextval('public.clinical_notes_id_seq'::regclass);


--
-- Name: lab_orders id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lab_orders ALTER COLUMN id SET DEFAULT nextval('public.lab_orders_id_seq'::regclass);


--
-- Name: lab_results id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lab_results ALTER COLUMN id SET DEFAULT nextval('public.lab_results_id_seq'::regclass);


--
-- Name: patients id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.patients ALTER COLUMN id SET DEFAULT nextval('public.patients_id_seq'::regclass);


--
-- Name: prescriptions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prescriptions ALTER COLUMN id SET DEFAULT nextval('public.prescriptions_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Name: visits id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.visits ALTER COLUMN id SET DEFAULT nextval('public.visits_id_seq'::regclass);


--
-- Data for Name: appointments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.appointments (id, patient_id, scheduled_at, reason, notes, status, created_by, created_at, updated_at) FROM stdin;
1	2	2026-11-25 12:50:00+00	medication review	\N	Scheduled	1	2026-11-20 12:51:10.382829+00	2026-11-20 12:51:10.382829+00
\.


--
-- Data for Name: audit_log; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.audit_log (id, user_id, action, entity, entity_id, details, created_at) FROM stdin;
1	1	LOGIN	user	1	\N	2026-11-19 01:36:06.695823+00
2	1	LOGIN	user	1	\N	2026-11-19 01:36:30.694243+00
3	1	LOGIN	user	1	\N	2026-11-19 01:41:04.588322+00
4	2	LOGIN	user	2	\N	2026-11-19 01:42:56.788198+00
5	1	LOGIN	user	1	\N	2026-11-20 10:59:12.394659+00
6	1	SEARCH	patient	\N	{"query": "PT-1001", "results": 0}	2026-11-20 10:59:32.866766+00
7	1	CREATE	patient	1	{"patientNumber": "PT-1000"}	2026-11-20 11:05:17.367899+00
8	1	VIEW	patient	1	\N	2026-11-20 11:05:17.488372+00
9	1	SEARCH	patient	\N	{"query": "PT-1000", "results": 1}	2026-11-20 11:05:53.893724+00
10	1	VIEW	patient	1	\N	2026-11-20 11:05:57.53184+00
11	1	CHECK_IN	visit	1	{"status": "Checked In / Pending Triage", "patientId": 1}	2026-11-20 11:06:04.535264+00
12	1	VIEW	patient	1	\N	2026-11-20 11:06:04.714514+00
13	1	SEARCH	patient	\N	{"query": "PT-1000", "results": 1}	2026-11-20 11:06:04.810004+00
14	1	LOGIN	user	1	\N	2026-11-20 12:31:58.733307+00
15	1	SEARCH	patient	\N	{"query": "PT-1000", "results": 1}	2026-11-20 12:32:17.287413+00
16	1	VIEW	patient	1	\N	2026-11-20 12:32:19.103604+00
17	1	VIEW	clinical_note	\N	{"patientId": 1}	2026-11-20 12:32:25.710654+00
18	1	CREATE	clinical_note	1	{"patientId": 1}	2026-11-20 12:33:40.085886+00
19	1	VIEW	clinical_note	\N	{"patientId": 1}	2026-11-20 12:33:40.139459+00
20	1	LOGIN	user	1	\N	2026-11-20 12:47:34.074972+00
21	1	CREATE	patient	2	{"patientNumber": "PT-1001"}	2026-11-20 12:48:57.679705+00
22	1	VIEW	patient	2	\N	2026-11-20 12:48:57.80815+00
23	1	VIEW	clinical_note	\N	{"patientId": 2}	2026-11-20 12:49:12.265544+00
24	1	VIEW	lab_order	\N	{"patientId": 2}	2026-11-20 12:49:15.589603+00
25	1	CREATE	lab_order	1	{"patientId": 2}	2026-11-20 12:49:33.685812+00
26	1	VIEW	lab_order	\N	{"patientId": 2}	2026-11-20 12:49:33.752182+00
27	1	VIEW	prescription	\N	{"patientId": 2}	2026-11-20 12:49:38.088407+00
28	1	CREATE	prescription	1	{"patientId": 2}	2026-11-20 12:50:36.755033+00
29	1	VIEW	prescription	\N	{"patientId": 2}	2026-11-20 12:50:36.8621+00
30	1	CREATE	appointment	1	{"patientId": 2}	2026-11-20 12:51:10.411531+00
31	1	VIEW	lab_order	\N	{"patientId": 2}	2026-11-20 12:51:15.167414+00
32	1	VIEW	clinical_note	\N	{"patientId": 2}	2026-11-20 12:51:16.697992+00
33	1	CREATE	clinical_note	2	{"patientId": 2}	2026-11-20 12:51:53.363415+00
34	1	VIEW	clinical_note	\N	{"patientId": 2}	2026-11-20 12:51:53.433932+00
35	1	SEARCH	patient	\N	{"query": "PT-", "results": 0}	2026-11-20 12:52:08.966285+00
36	1	SEARCH	patient	\N	{"query": "PT-1001", "results": 1}	2026-11-20 12:52:14.642272+00
37	1	VIEW	patient	2	\N	2026-11-20 12:52:17.837758+00
38	1	CHECK_IN	visit	2	{"status": "Checked In / Pending Triage", "patientId": 2}	2026-11-20 12:52:23.656602+00
39	1	VIEW	patient	2	\N	2026-11-20 12:52:23.772581+00
40	1	SEARCH	patient	\N	{"query": "PT-1001", "results": 1}	2026-11-20 12:52:23.876996+00
41	1	START_TRIAGE	visit	2	\N	2026-11-20 12:52:44.441368+00
42	1	VIEW	clinical_note	\N	{"patientId": 1}	2026-11-20 12:53:14.012731+00
43	1	VIEW	lab_order	\N	{"patientId": 1}	2026-11-20 12:53:22.331199+00
44	1	VIEW	prescription	\N	{"patientId": 1}	2026-11-20 12:53:24.382523+00
45	1	VIEW	lab_order	\N	{"patientId": 2}	2026-11-20 12:53:34.886386+00
46	1	VIEW	prescription	\N	{"patientId": 2}	2026-11-20 12:53:37.218723+00
47	1	CANCEL_CHECK_IN	visit	1	\N	2026-11-20 12:53:52.392529+00
48	1	SEARCH	patient	\N	{"query": "PT-1000", "results": 1}	2026-11-20 12:54:59.468406+00
49	1	VIEW	patient	1	\N	2026-11-20 12:55:00.447502+00
50	1	CHECK_IN	visit	3	{"status": "Checked In / Pending Triage", "patientId": 1}	2026-11-20 12:55:56.26843+00
51	1	VIEW	patient	1	\N	2026-11-20 12:55:56.376773+00
52	1	SEARCH	patient	\N	{"query": "PT-1000", "results": 1}	2026-11-20 12:55:56.499836+00
53	1	LOGIN	user	1	\N	2026-11-20 13:14:58.974064+00
54	2	LOGIN	user	2	\N	2026-11-20 13:15:20.477018+00
55	1	LOGIN	user	1	\N	2026-11-20 13:15:39.075822+00
56	2	LOGIN	user	2	\N	2026-11-20 14:14:36.958885+00
57	1	LOGIN	user	1	\N	2026-11-20 14:17:00.555152+00
58	2	LOGIN	user	2	\N	2026-11-20 14:28:22.265855+00
59	1	LOGIN	user	1	\N	2026-11-20 14:28:33.751924+00
60	1	LOGIN	user	1	\N	2026-11-20 14:51:48.759699+00
61	1	LOGIN	user	1	\N	2026-11-20 17:40:53.014818+00
62	2	LOGIN	user	2	\N	2026-11-20 17:57:45.48265+00
63	1	LOGIN	user	1	\N	2026-11-20 17:57:57.183208+00
64	1	LOGIN	user	1	\N	2026-11-20 18:46:38.327565+00
65	1	LOGIN	user	1	\N	2026-11-20 19:01:08.824562+00
66	1	LOGIN	user	1	\N	2026-11-21 07:21:20.515046+00
67	1	LOGIN	user	1	\N	2026-11-21 12:45:53.350383+00
68	1	LOGIN	user	1	\N	2026-11-21 13:07:26.110469+00
69	1	LOGIN	user	1	\N	2026-11-21 13:29:08.379493+00
70	1	APPROVE_USER	user	3	{"role": "doctor"}	2026-11-21 13:29:12.94255+00
71	1	LOGIN	user	1	\N	2026-11-21 13:33:31.87865+00
72	2	LOGIN	user	2	\N	2026-11-21 13:33:51.082251+00
73	2	LOGIN	user	2	\N	2026-11-21 13:35:33.675826+00
74	1	LOGIN	user	1	\N	2026-11-21 13:38:46.58382+00
75	1	APPROVE_USER	user	4	{"role": "registrar"}	2026-11-21 13:38:55.80046+00
76	4	LOGIN	user	4	\N	2026-11-21 13:39:10.084513+00
77	4	LOGIN	user	4	\N	2026-11-21 14:09:46.9266+00
78	4	LOGIN	user	4	\N	2026-11-21 14:18:57.82192+00
79	4	LOGIN	user	4	\N	2026-11-21 14:29:36.517205+00
80	4	LOGIN	user	4	\N	2026-11-21 14:30:56.817726+00
81	1	LOGIN	user	1	\N	2026-11-21 16:41:09.177755+00
82	4	LOGIN	user	4	\N	2026-11-21 16:42:11.380535+00
83	4	CREATE	patient	3	{"patientNumber": "PT-1002"}	2026-11-21 16:43:54.595836+00
84	4	VIEW	patient	3	\N	2026-11-21 16:43:55.090933+00
85	4	CHECK_IN	visit	4	{"status": "Checked In / Pending Triage", "patientId": 3}	2026-11-21 16:44:47.951018+00
86	4	VIEW	patient	3	\N	2026-11-21 16:44:48.734645+00
87	4	SEARCH	patient	\N	{"query": "Emmanuel Gabriel", "results": 1}	2026-11-21 16:46:51.132033+00
88	1	START_TRIAGE	visit	4	\N	2026-11-21 16:49:39.149027+00
89	1	VIEW	clinical_note	\N	{"patientId": 3}	2026-11-21 16:50:03.85644+00
90	4	SEARCH	patient	\N	{"query": "Emmanuel", "results": 1}	2026-11-21 16:54:18.42188+00
91	4	VIEW	clinical_note	\N	{"patientId": 1}	2026-11-21 16:54:30.787271+00
92	4	VIEW	clinical_note	\N	{"patientId": 1}	2026-11-21 16:54:40.065337+00
93	4	VIEW	clinical_note	\N	{"patientId": 1}	2026-11-21 16:56:02.351149+00
94	4	SEARCH	patient	\N	{"query": "1002", "results": 1}	2026-11-21 16:57:44.029193+00
95	4	VIEW	patient	3	\N	2026-11-21 16:57:47.707289+00
96	1	LOGIN	user	1	\N	2026-11-21 17:01:10.142639+00
97	1	VIEW	clinical_note	\N	{"patientId": 3}	2026-11-21 17:01:24.08585+00
98	1	VIEW	clinical_note	\N	{"patientId": 3}	2026-11-21 17:01:38.706399+00
99	1	APPROVE_USER	user	6	{"role": "doctor"}	2026-11-21 17:10:30.599509+00
100	4	LOGIN	user	4	\N	2026-11-21 17:10:42.852878+00
101	1	LOGIN	user	1	\N	2026-11-21 18:05:24.832862+00
102	1	LOGIN	user	1	\N	2026-11-21 18:06:33.322689+00
103	1	SEARCH	patient	\N	{"query": "Nma", "results": 0}	2026-11-21 19:20:18.673201+00
104	1	SEARCH	patient	\N	{"query": "Faith Nma", "results": 0}	2026-11-21 19:20:35.56737+00
105	1	SEARCH	patient	\N	{"query": "Faith Nma", "results": 0}	2026-11-21 19:20:39.149665+00
106	1	SEARCH	patient	\N	{"query": "Faith Nma", "results": 0}	2026-11-21 19:20:40.969473+00
107	1	SEARCH	patient	\N	{"query": "Faith Nma", "results": 0}	2026-11-21 19:20:41.961763+00
108	1	SEARCH	patient	\N	{"query": "PT-1002", "results": 1}	2026-11-21 19:21:15.242295+00
109	1	SEARCH	patient	\N	{"query": "Faith Nma", "results": 0}	2026-11-21 19:21:58.159464+00
110	1	SEARCH	patient	\N	{"query": "Faith Nma", "results": 0}	2026-11-21 19:22:00.192665+00
111	1	SEARCH	patient	\N	{"query": "Faith Nma", "results": 0}	2026-11-21 19:22:01.24891+00
112	1	SEARCH	patient	\N	{"query": "faith", "results": 0}	2026-11-21 19:22:22.225225+00
113	1	SEARCH	patient	\N	{"query": "Ejegba Evelyn", "results": 1}	2026-11-21 19:24:37.449877+00
114	1	SEARCH	patient	\N	{"query": "Ejegba Evelyn", "results": 1}	2026-11-21 19:24:59.155667+00
115	6	LOGIN	user	6	\N	2026-11-21 19:42:23.498758+00
116	6	SEARCH	patient	\N	{"query": "1002", "results": 1}	2026-11-21 19:42:32.947407+00
117	6	VIEW	patient	3	\N	2026-11-21 19:42:36.007914+00
118	6	SEARCH	patient	\N	{"query": "1002", "results": 1}	2026-11-21 19:43:08.264215+00
119	1	VIEW	clinical_note	\N	{"patientId": 2}	2026-11-21 19:46:40.791418+00
120	6	SEARCH	patient	\N	{"query": "1002", "results": 1}	2026-11-21 20:23:12.814492+00
121	6	VIEW	patient	3	\N	2026-11-21 20:23:18.653553+00
122	6	VIEW	patient	3	\N	2026-11-21 20:23:42.102265+00
123	6	SEARCH	patient	\N	{"query": "1002", "results": 1}	2026-11-21 20:24:37.834622+00
124	6	VIEW	clinical_note	\N	{"patientId": 3}	2026-11-21 20:24:39.709067+00
125	1	LOGIN	user	1	\N	2026-11-22 11:57:02.859851+00
126	1	SEARCH	patient	\N	{"query": "Nma", "results": 0}	2026-11-22 11:57:19.972035+00
127	1	SEARCH	patient	\N	{"query": "Nma", "results": 0}	2026-11-22 11:57:21.684714+00
128	1	SEARCH	patient	\N	{"query": "Faith", "results": 0}	2026-11-22 11:57:28.963273+00
129	1	SEARCH	patient	\N	{"query": "Faith Nma", "results": 0}	2026-11-22 11:57:33.687976+00
130	1	SEARCH	patient	\N	{"query": "Faith Nma", "results": 0}	2026-11-22 11:57:34.738194+00
131	1	SEARCH	patient	\N	{"query": "PT-1002", "results": 1}	2026-11-22 11:58:04.812926+00
132	1	SEARCH	patient	\N	{"query": "PT-1003", "results": 0}	2026-11-22 11:58:10.304028+00
133	1	SEARCH	patient	\N	{"query": "PT-1002", "results": 1}	2026-11-22 11:58:19.652188+00
134	1	VIEW	clinical_note	\N	{"patientId": 3}	2026-11-22 11:58:21.833084+00
135	1	CREATE	clinical_note	3	{"patientId": 3}	2026-11-22 11:59:02.947723+00
136	1	VIEW	clinical_note	\N	{"patientId": 3}	2026-11-22 11:59:03.013864+00
137	1	LOGIN	user	1	\N	2026-11-22 11:59:46.695819+00
138	4	LOGIN	user	4	\N	2026-11-22 12:00:04.34883+00
139	4	LOGIN	user	4	\N	2026-11-22 12:43:38.469295+00
140	4	SEARCH	patient	\N	{"query": "Emmanuel", "results": 1}	2026-11-22 12:47:20.310906+00
141	4	LOGIN	user	4	\N	2026-11-22 17:30:14.092526+00
142	4	SEARCH	patient	\N	{"query": "Nma", "results": 0}	2026-11-22 17:30:58.370391+00
143	4	LOGIN	user	4	\N	2026-11-22 19:57:42.362461+00
144	1	LOGIN	user	1	\N	2026-11-23 08:35:25.025466+00
145	1	SEARCH	patient	\N	{"query": "PT-1000", "results": 1}	2026-11-23 08:36:16.920916+00
146	1	SEARCH	patient	\N	{"query": "Rita Simon", "results": 1}	2026-11-23 08:36:35.905962+00
147	1	VIEW	patient	1	\N	2026-11-23 08:36:43.916739+00
148	1	SEARCH	patient	\N	{"query": "PT-1000", "results": 1}	2026-11-23 08:38:06.297809+00
149	1	VIEW	clinical_note	\N	{"patientId": 1}	2026-11-23 08:38:09.274263+00
150	1	VIEW	lab_order	\N	{"patientId": 1}	2026-11-23 08:38:21.979146+00
151	1	VIEW	prescription	\N	{"patientId": 1}	2026-11-23 08:38:27.610824+00
152	1	SEARCH	patient	\N	{"query": "Barmington Chuku", "results": 0}	2026-11-23 08:39:19.337042+00
153	1	CREATE	patient	4	{"patientNumber": "PT-1003"}	2026-11-23 08:40:37.466551+00
154	1	VIEW	patient	4	\N	2026-11-23 08:40:37.565168+00
155	4	LOGIN	user	4	\N	2026-11-23 08:41:11.912391+00
156	2	LOGIN	user	2	\N	2026-11-23 08:42:38.825417+00
157	2	START_TRIAGE	visit	3	\N	2026-11-23 08:43:27.866403+00
158	2	LOGIN	user	2	\N	2026-12-06 22:31:19.376624+00
\.


--
-- Data for Name: clinical_notes; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.clinical_notes (id, patient_id, visit_id, note_type, subject, body, created_by, created_at, updated_at) FROM stdin;
1	1	\N	Progress	Blood test	Blood test completed	1	2026-11-20 12:33:40.082306+00	2026-11-20 12:33:40.082306+00
2	2	\N	Progress	\N	Has been booked in for medication review	1	2026-11-20 12:51:53.360574+00	2026-11-20 12:51:53.360574+00
3	3	\N	Progress	consultation	Seen and prescribed some test	1	2026-11-22 11:59:02.944592+00	2026-11-22 11:59:02.944592+00
\.


--
-- Data for Name: lab_orders; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.lab_orders (id, patient_id, visit_id, test_name, clinical_notes, status, ordered_by, ordered_at, updated_at) FROM stdin;
1	2	\N	Full blood count	\N	Ordered	1	2026-11-20 12:49:33.655433+00	2026-11-20 12:49:33.655433+00
\.


--
-- Data for Name: lab_results; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.lab_results (id, order_id, result_text, result_unit, reference_range, abnormal_flag, reported_by, reported_at) FROM stdin;
\.


--
-- Data for Name: patients; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.patients (id, patient_number, first_name, last_name, date_of_birth, sex, phone, phone_digits, email, address, emergency_contact_name, emergency_contact_phone, allergies, created_at, updated_at, created_by, updated_by) FROM stdin;
1	PT-1000	Rita	Simon	1971-04-22	Female	+23480933475	23480933475	ritasimon71@gmail.com	#71 Ohunohia nwewere street, Ezingbu, PortHarcourt	\N	\N	\N	2026-11-20 11:05:17.363387+00	2026-11-20 11:05:17.363387+00	1	1
2	PT-1001	Evelyn	Ejegba	2003-10-23	Female	+234708456658	234708456658	evelynej@yahoo.com	\N	\N	\N	\N	2026-11-20 12:48:57.675243+00	2026-11-20 12:48:57.675243+00	1	1
3	PT-1002	Emmanuel	Gabriel	2019-09-21	Male	08052584586	08052584586	\N	Mandela hostel block B	\N	\N	\N	2026-11-21 16:43:54.591908+00	2026-11-21 16:43:54.591908+00	4	4
4	PT-1003	Gift	Alex	2009-02-05	Female	+2348094466788	2348094466788	\N	\N	\N	\N	\N	2026-11-23 08:40:37.462871+00	2026-11-23 08:40:37.462871+00	1	1
\.


--
-- Data for Name: prescriptions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.prescriptions (id, patient_id, visit_id, medication_name, strength, dose, route, frequency, duration, quantity, instructions, status, prescribed_by, prescribed_at, updated_at) FROM stdin;
1	2	\N	Totema	500ml	10ml	intravenus	2	2	1	\N	Active	1	2026-11-20 12:50:36.750896+00	2026-11-20 12:50:36.750896+00
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, username, password_hash, full_name, role, requested_role, created_at, approval_status, approved_by, approved_at, rejected_at) FROM stdin;
1	admin	$2b$12$MCD7WIdE100gEAvP4wXPmu9IwkauMID0izFpw96IKsucqsH6fycw.	Barmington Chuku	admin	admin	2026-11-19 01:33:46.552492+00	approved	\N	\N	\N
2	nurse1	$2b$12$NfwAtlth7OXelJZm/4IOxexrPNzsWeHGBZApXCybeeE/kCi3LOewa	Steven Carl	nurse	nurse	2026-11-19 01:42:48.599147+00	approved	\N	\N	\N
3	alexo	$2b$12$SbFmQ3K7bobNrnKb4YHKm.Km6HJhLCEabmYHlW/GsxPXgo8zYHEBG	Alex Obong	doctor	doctor	2026-11-20 14:16:37.368853+00	approved	1	2026-11-21 13:29:12.94255+00	\N
4	Nma	$2b$12$UJlf9l0N3N2Q04ECTbszJuRTjbp2Fbd5yW1NaChvXSVmSpdn1mqUC	Faith Nma	registrar	registrar	2026-11-21 13:37:16.087316+00	approved	1	2026-11-21 13:38:55.80046+00	\N
6	JaneR	$2b$12$OjKxzmhaUeM/.WA9aC4kveLtlaTfeKTabU3YTigPYpt28lFZdc4MC	Jane Rowland	doctor	doctor	2026-11-21 17:03:39.045221+00	approved	1	2026-11-21 17:10:30.599509+00	\N
\.


--
-- Data for Name: visits; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.visits (id, patient_id, status, arrival_mode, chief_complaint, checked_in_by, checked_in_at, triage_started_by, triage_started_at, updated_at) FROM stdin;
2	2	In Triage	Walk-in	\N	1	2026-11-20 12:52:23.656602+00	1	2026-11-20 12:52:44.441368+00	2026-11-20 12:52:44.441368+00
1	1	Cancelled	Walk-in	\N	1	2026-11-20 11:06:04.535264+00	\N	\N	2026-11-20 12:53:52.392529+00
4	3	In Triage	Walk-in	Diarrhea	4	2026-11-21 16:44:47.951018+00	1	2026-11-21 16:49:39.149027+00	2026-11-21 16:49:39.149027+00
3	1	In Triage	Walk-in	Headache	1	2026-11-20 12:55:56.26843+00	2	2026-11-23 08:43:27.866403+00	2026-11-23 08:43:27.866403+00
\.


--
-- Name: appointments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.appointments_id_seq', 1, true);


--
-- Name: audit_log_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.audit_log_id_seq', 158, true);


--
-- Name: clinical_notes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.clinical_notes_id_seq', 3, true);


--
-- Name: lab_orders_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.lab_orders_id_seq', 1, true);


--
-- Name: lab_results_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.lab_results_id_seq', 1, false);


--
-- Name: patient_number_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.patient_number_seq', 1003, true);


--
-- Name: patients_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.patients_id_seq', 4, true);


--
-- Name: prescriptions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.prescriptions_id_seq', 1, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_id_seq', 6, true);


--
-- Name: visits_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.visits_id_seq', 4, true);


--
-- Name: appointments appointments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_pkey PRIMARY KEY (id);


--
-- Name: audit_log audit_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_log
    ADD CONSTRAINT audit_log_pkey PRIMARY KEY (id);


--
-- Name: clinical_notes clinical_notes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clinical_notes
    ADD CONSTRAINT clinical_notes_pkey PRIMARY KEY (id);


--
-- Name: lab_orders lab_orders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lab_orders
    ADD CONSTRAINT lab_orders_pkey PRIMARY KEY (id);


--
-- Name: lab_results lab_results_order_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lab_results
    ADD CONSTRAINT lab_results_order_id_key UNIQUE (order_id);


--
-- Name: lab_results lab_results_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lab_results
    ADD CONSTRAINT lab_results_pkey PRIMARY KEY (id);


--
-- Name: patients patients_patient_number_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT patients_patient_number_key UNIQUE (patient_number);


--
-- Name: patients patients_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT patients_pkey PRIMARY KEY (id);


--
-- Name: prescriptions prescriptions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prescriptions
    ADD CONSTRAINT prescriptions_pkey PRIMARY KEY (id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: users users_username_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_username_key UNIQUE (username);


--
-- Name: visits visits_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.visits
    ADD CONSTRAINT visits_pkey PRIMARY KEY (id);


--
-- Name: idx_appointments_patient; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_appointments_patient ON public.appointments USING btree (patient_id, scheduled_at DESC);


--
-- Name: idx_appointments_schedule; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_appointments_schedule ON public.appointments USING btree (scheduled_at, status);


--
-- Name: idx_audit_entity; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_audit_entity ON public.audit_log USING btree (entity, entity_id, created_at DESC);


--
-- Name: idx_audit_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_audit_user ON public.audit_log USING btree (user_id, created_at DESC);


--
-- Name: idx_clinical_notes_patient; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_clinical_notes_patient ON public.clinical_notes USING btree (patient_id, created_at DESC);


--
-- Name: idx_lab_orders_patient; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_lab_orders_patient ON public.lab_orders USING btree (patient_id, ordered_at DESC);


--
-- Name: idx_patients_last_first; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_patients_last_first ON public.patients USING btree (lower((last_name)::text), lower((first_name)::text));


--
-- Name: idx_patients_name_trgm; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_patients_name_trgm ON public.patients USING gin (lower((((first_name)::text || ' '::text) || (last_name)::text)) public.gin_trgm_ops);


--
-- Name: idx_patients_phone_digits; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_patients_phone_digits ON public.patients USING btree (phone_digits text_pattern_ops);


--
-- Name: idx_prescriptions_patient; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prescriptions_patient ON public.prescriptions USING btree (patient_id, prescribed_at DESC);


--
-- Name: idx_visits_patient; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_visits_patient ON public.visits USING btree (patient_id, checked_in_at DESC);


--
-- Name: idx_visits_status_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_visits_status_time ON public.visits USING btree (status, checked_in_at);


--
-- Name: uq_one_active_visit_per_patient; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_one_active_visit_per_patient ON public.visits USING btree (patient_id) WHERE ((status)::text = ANY ((ARRAY['Checked In / Pending Triage'::character varying, 'In Triage'::character varying])::text[]));


--
-- Name: appointments appointments_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: appointments appointments_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- Name: audit_log audit_log_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_log
    ADD CONSTRAINT audit_log_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: clinical_notes clinical_notes_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clinical_notes
    ADD CONSTRAINT clinical_notes_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: clinical_notes clinical_notes_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clinical_notes
    ADD CONSTRAINT clinical_notes_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- Name: clinical_notes clinical_notes_visit_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clinical_notes
    ADD CONSTRAINT clinical_notes_visit_id_fkey FOREIGN KEY (visit_id) REFERENCES public.visits(id);


--
-- Name: lab_orders lab_orders_ordered_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lab_orders
    ADD CONSTRAINT lab_orders_ordered_by_fkey FOREIGN KEY (ordered_by) REFERENCES public.users(id);


--
-- Name: lab_orders lab_orders_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lab_orders
    ADD CONSTRAINT lab_orders_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- Name: lab_orders lab_orders_visit_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lab_orders
    ADD CONSTRAINT lab_orders_visit_id_fkey FOREIGN KEY (visit_id) REFERENCES public.visits(id);


--
-- Name: lab_results lab_results_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lab_results
    ADD CONSTRAINT lab_results_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.lab_orders(id);


--
-- Name: lab_results lab_results_reported_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lab_results
    ADD CONSTRAINT lab_results_reported_by_fkey FOREIGN KEY (reported_by) REFERENCES public.users(id);


--
-- Name: patients patients_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT patients_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: patients patients_updated_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT patients_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: prescriptions prescriptions_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prescriptions
    ADD CONSTRAINT prescriptions_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id);


--
-- Name: prescriptions prescriptions_prescribed_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prescriptions
    ADD CONSTRAINT prescriptions_prescribed_by_fkey FOREIGN KEY (prescribed_by) REFERENCES public.users(id);


--
-- Name: prescriptions prescriptions_visit_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prescriptions
    ADD CONSTRAINT prescriptions_visit_id_fkey FOREIGN KEY (visit_id) REFERENCES public.visits(id);


--
-- Name: users users_approved_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES public.users(id);


--
-- Name: visits visits_checked_in_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.visits
    ADD CONSTRAINT visits_checked_in_by_fkey FOREIGN KEY (checked_in_by) REFERENCES public.users(id);


--
-- Name: visits visits_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.visits
    ADD CONSTRAINT visits_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(id) ON DELETE RESTRICT;


--
-- Name: visits visits_triage_started_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.visits
    ADD CONSTRAINT visits_triage_started_by_fkey FOREIGN KEY (triage_started_by) REFERENCES public.users(id);


--
-- Name: FUNCTION gtrgm_in(cstring); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.gtrgm_in(cstring) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION gtrgm_out(public.gtrgm); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.gtrgm_out(public.gtrgm) TO dbclinic_0jj7_user;


--
-- Name: TYPE gtrgm; Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON TYPE public.gtrgm TO dbclinic_0jj7_user;


--
-- Name: FUNCTION gin_extract_query_trgm(text, internal, smallint, internal, internal, internal, internal); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.gin_extract_query_trgm(text, internal, smallint, internal, internal, internal, internal) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION gin_extract_value_trgm(text, internal); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.gin_extract_value_trgm(text, internal) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION gin_trgm_consistent(internal, smallint, text, integer, internal, internal, internal, internal); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.gin_trgm_consistent(internal, smallint, text, integer, internal, internal, internal, internal) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION gin_trgm_triconsistent(internal, smallint, text, integer, internal, internal, internal); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.gin_trgm_triconsistent(internal, smallint, text, integer, internal, internal, internal) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION gtrgm_compress(internal); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.gtrgm_compress(internal) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION gtrgm_consistent(internal, text, smallint, oid, internal); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.gtrgm_consistent(internal, text, smallint, oid, internal) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION gtrgm_decompress(internal); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.gtrgm_decompress(internal) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION gtrgm_distance(internal, text, smallint, oid, internal); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.gtrgm_distance(internal, text, smallint, oid, internal) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION gtrgm_options(internal); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.gtrgm_options(internal) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION gtrgm_penalty(internal, internal, internal); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.gtrgm_penalty(internal, internal, internal) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION gtrgm_picksplit(internal, internal); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.gtrgm_picksplit(internal, internal) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION gtrgm_same(public.gtrgm, public.gtrgm, internal); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.gtrgm_same(public.gtrgm, public.gtrgm, internal) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION gtrgm_union(internal, internal); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.gtrgm_union(internal, internal) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION set_limit(real); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.set_limit(real) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION show_limit(); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.show_limit() TO dbclinic_0jj7_user;


--
-- Name: FUNCTION show_trgm(text); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.show_trgm(text) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION similarity(text, text); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.similarity(text, text) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION similarity_dist(text, text); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.similarity_dist(text, text) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION similarity_op(text, text); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.similarity_op(text, text) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION strict_word_similarity(text, text); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.strict_word_similarity(text, text) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION strict_word_similarity_commutator_op(text, text); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.strict_word_similarity_commutator_op(text, text) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION strict_word_similarity_dist_commutator_op(text, text); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.strict_word_similarity_dist_commutator_op(text, text) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION strict_word_similarity_dist_op(text, text); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.strict_word_similarity_dist_op(text, text) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION strict_word_similarity_op(text, text); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.strict_word_similarity_op(text, text) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION word_similarity(text, text); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.word_similarity(text, text) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION word_similarity_commutator_op(text, text); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.word_similarity_commutator_op(text, text) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION word_similarity_dist_commutator_op(text, text); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.word_similarity_dist_commutator_op(text, text) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION word_similarity_dist_op(text, text); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.word_similarity_dist_op(text, text) TO dbclinic_0jj7_user;


--
-- Name: FUNCTION word_similarity_op(text, text); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.word_similarity_op(text, text) TO dbclinic_0jj7_user;


--
-- Name: DEFAULT PRIVILEGES FOR SEQUENCES; Type: DEFAULT ACL; Schema: -; Owner: -
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres GRANT ALL ON SEQUENCES TO dbclinic_0jj7_user;


--
-- Name: DEFAULT PRIVILEGES FOR TYPES; Type: DEFAULT ACL; Schema: -; Owner: -
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres GRANT ALL ON TYPES TO dbclinic_0jj7_user;


--
-- Name: DEFAULT PRIVILEGES FOR FUNCTIONS; Type: DEFAULT ACL; Schema: -; Owner: -
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres GRANT ALL ON FUNCTIONS TO dbclinic_0jj7_user;


--
-- Name: DEFAULT PRIVILEGES FOR TABLES; Type: DEFAULT ACL; Schema: -; Owner: -
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres GRANT ALL ON TABLES TO dbclinic_0jj7_user;


--
-- PostgreSQL database dump complete
--

\unrestrict CuqC1UHOzTSpfBHtRuvHy6UVbaJ09tUpKSsU1gDjhH4fA2cKcDMqmtGFf7BLUiR

