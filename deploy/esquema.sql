--
-- PostgreSQL database dump
--


-- Dumped from database version 16.15 (Ubuntu 16.15-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.15 (Ubuntu 16.15-0ubuntu0.24.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA public;


--
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


--
-- Name: update_updated_at_column(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_updated_at_column() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: pacientes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pacientes (
    id integer NOT NULL,
    dni integer,
    password text,
    nombre character varying(100) DEFAULT ''::character varying,
    email character varying(255) DEFAULT ''::character varying,
    telefono character varying(20) DEFAULT ''::character varying,
    obra_social character varying(100),
    direccion text,
    provincia character varying(100),
    localidad character varying(100),
    codigo_postal character varying(10),
    grupo_sangre character varying(5),
    enfermedades text,
    alergias text,
    debe_cambiar_clave boolean DEFAULT true,
    estado character varying(20) DEFAULT 'pendiente'::character varying,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    reset_password_token character varying(255),
    reset_password_expires timestamp with time zone
);


--
-- Name: TABLE pacientes; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.pacientes IS 'Tabla de pacientes con autenticación segura y gestión de perfil';


--
-- Name: COLUMN pacientes.password; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pacientes.password IS 'Hash de contraseña generado con Bcrypt (60 caracteres)';


--
-- Name: COLUMN pacientes.debe_cambiar_clave; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pacientes.debe_cambiar_clave IS 'Indica si el paciente debe cambiar su contraseña inicial';


--
-- Name: pacientes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pacientes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pacientes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pacientes_id_seq OWNED BY public.pacientes.id;


--
-- Name: profesionales; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.profesionales (
    id integer NOT NULL,
    dni integer,
    password text,
    nombre character varying(100),
    email character varying(255),
    telefono character varying(20),
    especialidad character varying(100),
    matricula character varying(50),
    cuit character varying(20),
    direccion text,
    ciudad character varying(100),
    provincia character varying(100),
    codigo_postal character varying(10),
    estado character varying(20) DEFAULT 'activo'::character varying,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    clinica character varying(100)
);


--
-- Name: TABLE profesionales; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.profesionales IS 'Tabla de profesionales médicos con autenticación segura';


--
-- Name: COLUMN profesionales.password; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.profesionales.password IS 'Hash de contraseña generado con Bcrypt (60 caracteres)';


--
-- Name: COLUMN profesionales.ciudad; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.profesionales.ciudad IS 'Ciudad donde atiende el profesional';


--
-- Name: COLUMN profesionales.provincia; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.profesionales.provincia IS 'Provincia de Argentina donde atiende';


--
-- Name: COLUMN profesionales.clinica; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.profesionales.clinica IS 'Clínica o sanatorio donde atiende el profesional';


--
-- Name: profesionales_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.profesionales_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: profesionales_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.profesionales_id_seq OWNED BY public.profesionales.id;


--
-- Name: refresh_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.refresh_tokens (
    id integer NOT NULL,
    user_id integer NOT NULL,
    token character varying(255) NOT NULL,
    expires_at timestamp without time zone NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    revoked_at timestamp without time zone
);


--
-- Name: TABLE refresh_tokens; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.refresh_tokens IS 'Almacena refresh tokens seguros para renovación de sesiones';


--
-- Name: COLUMN refresh_tokens.user_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.refresh_tokens.user_id IS 'ID del usuario (paciente) asociado al token';


--
-- Name: COLUMN refresh_tokens.token; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.refresh_tokens.token IS 'Token de refresh (hash seguro)';


--
-- Name: COLUMN refresh_tokens.expires_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.refresh_tokens.expires_at IS 'Fecha de expiración del refresh token (generalmente 7-30 días)';


--
-- Name: COLUMN refresh_tokens.revoked_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.refresh_tokens.revoked_at IS 'Fecha en que el token fue revocado (logout)';


--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.refresh_tokens_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.refresh_tokens_id_seq OWNED BY public.refresh_tokens.id;


--
-- Name: turnos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.turnos (
    id integer NOT NULL,
    paciente_id integer,
    profesional_id integer,
    fecha date,
    hora time without time zone,
    especialidad character varying(100),
    clinica character varying(100),
    provincia character varying(100),
    estado character varying(20) DEFAULT 'pendiente'::character varying,
    observaciones text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    tipo_cobertura character varying(20) DEFAULT 'particular'::character varying,
    obra_social_id integer,
    nro_afiliado character varying(50),
    estado_validacion character varying(20) DEFAULT 'pendiente'::character varying,
    token_validacion character varying(10),
    monto_sena numeric(10,2) DEFAULT 10000.00,
    status_sena character varying(20) DEFAULT 'cobrada'::character varying,
    mercado_pago_id character varying(100),
    paciente_dni integer,
    paciente_nombre character varying(100),
    paciente_email character varying(255),
    paciente_telefono character varying(20),
    profesional character varying(100),
    precio_consulta numeric(10,2) DEFAULT 30000.00
);


--
-- Name: TABLE turnos; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.turnos IS 'Tabla de turnos médicos con relaciones a pacientes y profesionales';


--
-- Name: COLUMN turnos.tipo_cobertura; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.turnos.tipo_cobertura IS 'Tipo de cobertura del paciente: particular o obra_social';


--
-- Name: COLUMN turnos.obra_social_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.turnos.obra_social_id IS 'ID de la obra social (si aplica)';


--
-- Name: COLUMN turnos.nro_afiliado; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.turnos.nro_afiliado IS 'Número de afiliado del paciente (si aplica)';


--
-- Name: COLUMN turnos.estado_validacion; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.turnos.estado_validacion IS 'Estado de validación de la obra social: pendiente, validado, rechazado';


--
-- Name: COLUMN turnos.token_validacion; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.turnos.token_validacion IS 'Token de validación generado en recepción (6 dígitos)';


--
-- Name: COLUMN turnos.monto_sena; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.turnos.monto_sena IS 'Monto de la seña de compromiso para pacientes con obra social (default: $10.000)';


--
-- Name: COLUMN turnos.status_sena; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.turnos.status_sena IS 'Estado de la seña: cobrada (pagada), reintegrada (devuelta), retenida (no asistió)';


--
-- Name: COLUMN turnos.mercado_pago_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.turnos.mercado_pago_id IS 'ID del pago en Mercado Pago para rastreo de reembolsos';


--
-- Name: COLUMN turnos.precio_consulta; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.turnos.precio_consulta IS 'Precio de la consulta en pesos argentinos. Valor por defecto: 5000';


--
-- Name: turnos_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.turnos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: turnos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.turnos_id_seq OWNED BY public.turnos.id;


--
-- Name: pacientes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pacientes ALTER COLUMN id SET DEFAULT nextval('public.pacientes_id_seq'::regclass);


--
-- Name: profesionales id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profesionales ALTER COLUMN id SET DEFAULT nextval('public.profesionales_id_seq'::regclass);


--
-- Name: refresh_tokens id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens ALTER COLUMN id SET DEFAULT nextval('public.refresh_tokens_id_seq'::regclass);


--
-- Name: turnos id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.turnos ALTER COLUMN id SET DEFAULT nextval('public.turnos_id_seq'::regclass);


--
-- Name: pacientes pacientes_dni_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pacientes
    ADD CONSTRAINT pacientes_dni_key UNIQUE (dni);


--
-- Name: pacientes pacientes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pacientes
    ADD CONSTRAINT pacientes_pkey PRIMARY KEY (id);


--
-- Name: profesionales profesionales_dni_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profesionales
    ADD CONSTRAINT profesionales_dni_key UNIQUE (dni);


--
-- Name: profesionales profesionales_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profesionales
    ADD CONSTRAINT profesionales_email_key UNIQUE (email);


--
-- Name: profesionales profesionales_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profesionales
    ADD CONSTRAINT profesionales_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_token_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key UNIQUE (token);


--
-- Name: turnos turnos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.turnos
    ADD CONSTRAINT turnos_pkey PRIMARY KEY (id);


--
-- Name: idx_pacientes_debe_cambiar_clave; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pacientes_debe_cambiar_clave ON public.pacientes USING btree (debe_cambiar_clave);


--
-- Name: idx_pacientes_dni; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pacientes_dni ON public.pacientes USING btree (dni);


--
-- Name: idx_pacientes_email; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pacientes_email ON public.pacientes USING btree (email);


--
-- Name: idx_pacientes_estado; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pacientes_estado ON public.pacientes USING btree (estado);


--
-- Name: idx_pacientes_reset_token; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pacientes_reset_token ON public.pacientes USING btree (reset_password_token);


--
-- Name: idx_profesionales_dni; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_profesionales_dni ON public.profesionales USING btree (dni);


--
-- Name: idx_profesionales_email; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_profesionales_email ON public.profesionales USING btree (email);


--
-- Name: idx_profesionales_especialidad; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_profesionales_especialidad ON public.profesionales USING btree (especialidad);


--
-- Name: idx_profesionales_estado; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_profesionales_estado ON public.profesionales USING btree (estado);


--
-- Name: idx_refresh_tokens_expires_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_refresh_tokens_expires_at ON public.refresh_tokens USING btree (expires_at);


--
-- Name: idx_refresh_tokens_token; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_refresh_tokens_token ON public.refresh_tokens USING btree (token);


--
-- Name: idx_turnos_estado; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_turnos_estado ON public.turnos USING btree (estado);


--
-- Name: idx_turnos_fecha; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_turnos_fecha ON public.turnos USING btree (fecha);


--
-- Name: idx_turnos_paciente_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_turnos_paciente_id ON public.turnos USING btree (paciente_id);


--
-- Name: idx_turnos_profesional_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_turnos_profesional_id ON public.turnos USING btree (profesional_id);


--
-- Name: idx_turnos_professional_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_turnos_professional_id ON public.turnos USING btree (profesional_id);


--
-- Name: pacientes update_pacientes_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_pacientes_updated_at BEFORE UPDATE ON public.pacientes FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: profesionales update_profesionales_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_profesionales_updated_at BEFORE UPDATE ON public.profesionales FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: turnos update_turnos_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_turnos_updated_at BEFORE UPDATE ON public.turnos FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: turnos turnos_paciente_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.turnos
    ADD CONSTRAINT turnos_paciente_id_fkey FOREIGN KEY (paciente_id) REFERENCES public.pacientes(id) ON DELETE CASCADE;


--
-- Name: turnos turnos_profesional_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.turnos
    ADD CONSTRAINT turnos_profesional_id_fkey FOREIGN KEY (profesional_id) REFERENCES public.profesionales(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--


