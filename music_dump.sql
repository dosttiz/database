--
-- PostgreSQL database dump
--

\restrict szkhOypyWUO8goK2TGWy3nBlN1aStXYEgNmVyvo82EfQfs3OO2O8lVWu71BIjnV

-- Dumped from database version 17.12 (Debian 17.12-0+deb13u1)
-- Dumped by pg_dump version 17.12 (Debian 17.12-0+deb13u1)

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
-- Name: music; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA music;


--
-- Name: update_mean_rating(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_mean_rating() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
	IF TG_OP = 'INSERT' THEN
		UPDATE composition 
		SET mean_rating = (SELECT AVG(mark) FROM rating WHERE composition_id = NEW.composition_id)
		WHERE id_composition = NEW.composition_id;
		RETURN NEW;
	ELSIF TG_OP = 'UPDATE' THEN 
		IF NEW.mark <> OLD.mark THEN 
			UPDATE composition
			SET mean_rating = (SELECT AVG(mark) FROM rating WHERE composition_id = NEW.composition_id)
			WHERE id_composition = NEW.composition_id;
		END IF;
		RETURN NEW;
	ELSIF TG_OP = 'DELETE' THEN 
		UPDATE composition 
		SET mean_rating = (SELECT AVG(mark) FROM rating WHERE composition_id = OLD.composition_id)
		WHERE id_composition = OLD.composition_id;
		RETURN OLD;
	END IF;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: album; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.album (
    album_id integer NOT NULL,
    name character varying(80) NOT NULL,
    release_year smallint,
    release_country character varying(80),
    CONSTRAINT year_check CHECK ((release_year > 0))
);


--
-- Name: album_album_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.album_album_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: album_album_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.album_album_id_seq OWNED BY public.album.album_id;


--
-- Name: bands; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.bands (
    performer_id integer NOT NULL,
    musician_id integer NOT NULL,
    role character varying(80) NOT NULL
);


--
-- Name: composition; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.composition (
    id_composition integer NOT NULL,
    title character varying(120) NOT NULL,
    mean_rating numeric(10,2),
    listen_link character varying(120),
    length character varying(80),
    CONSTRAINT length_check CHECK (((length)::text ~* '\d+\:\d{2}'::text)),
    CONSTRAINT link_check CHECK (((listen_link)::text ~* '^https?://'::text))
);


--
-- Name: composition_id_composition_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.composition_id_composition_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: composition_id_composition_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.composition_id_composition_seq OWNED BY public.composition.id_composition;


--
-- Name: contents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.contents (
    composition_id integer NOT NULL,
    album_id integer NOT NULL
);


--
-- Name: discography; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.discography (
    album_id integer NOT NULL,
    performer_id integer NOT NULL
);


--
-- Name: genre_distributions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.genre_distributions (
    composition_id integer NOT NULL,
    name_genre character varying(80) NOT NULL
);


--
-- Name: label_collection; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.label_collection (
    album_id integer NOT NULL,
    label_name character varying(80) NOT NULL
);


--
-- Name: musicians; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.musicians (
    musician_id integer NOT NULL,
    country character varying(80),
    first_name character varying(80) NOT NULL,
    last_name character varying(80) NOT NULL
);


--
-- Name: musicians_musician_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.musicians_musician_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: musicians_musician_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.musicians_musician_id_seq OWNED BY public.musicians.musician_id;


--
-- Name: performer; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.performer (
    performer_id integer NOT NULL,
    name character varying(80) NOT NULL,
    start_date date NOT NULL,
    end_date date,
    country character varying(80)
);


--
-- Name: performer_performer_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.performer_performer_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: performer_performer_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.performer_performer_id_seq OWNED BY public.performer.performer_id;


--
-- Name: publisher; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.publisher (
    publisher_name character varying(80) NOT NULL,
    country character varying(80),
    independent boolean,
    email character varying,
    CONSTRAINT email_check CHECK (((email)::text ~* '\w+@\w+\.\w+'::text))
);


--
-- Name: rating; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rating (
    rating_number integer NOT NULL,
    mark integer NOT NULL,
    author character varying(80) NOT NULL,
    comment character varying(300),
    composition_id integer NOT NULL,
    CONSTRAINT mark_constr CHECK (((mark > 0) AND (mark < 5)))
);


--
-- Name: rating_rating_number_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.rating_rating_number_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rating_rating_number_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.rating_rating_number_seq OWNED BY public.rating.rating_number;


--
-- Name: roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.roles (
    role character varying(80) NOT NULL
);


--
-- Name: album album_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.album ALTER COLUMN album_id SET DEFAULT nextval('public.album_album_id_seq'::regclass);


--
-- Name: composition id_composition; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.composition ALTER COLUMN id_composition SET DEFAULT nextval('public.composition_id_composition_seq'::regclass);


--
-- Name: musicians musician_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.musicians ALTER COLUMN musician_id SET DEFAULT nextval('public.musicians_musician_id_seq'::regclass);


--
-- Name: performer performer_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.performer ALTER COLUMN performer_id SET DEFAULT nextval('public.performer_performer_id_seq'::regclass);


--
-- Name: rating rating_number; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rating ALTER COLUMN rating_number SET DEFAULT nextval('public.rating_rating_number_seq'::regclass);


--
-- Data for Name: album; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.album (album_id, name, release_year, release_country) FROM stdin;
\.


--
-- Data for Name: bands; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.bands (performer_id, musician_id, role) FROM stdin;
\.


--
-- Data for Name: composition; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.composition (id_composition, title, mean_rating, listen_link, length) FROM stdin;
\.


--
-- Data for Name: contents; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.contents (composition_id, album_id) FROM stdin;
\.


--
-- Data for Name: discography; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.discography (album_id, performer_id) FROM stdin;
\.


--
-- Data for Name: genre_distributions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.genre_distributions (composition_id, name_genre) FROM stdin;
\.


--
-- Data for Name: label_collection; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.label_collection (album_id, label_name) FROM stdin;
\.


--
-- Data for Name: musicians; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.musicians (musician_id, country, first_name, last_name) FROM stdin;
\.


--
-- Data for Name: performer; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.performer (performer_id, name, start_date, end_date, country) FROM stdin;
\.


--
-- Data for Name: publisher; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.publisher (publisher_name, country, independent, email) FROM stdin;
\.


--
-- Data for Name: rating; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.rating (rating_number, mark, author, comment, composition_id) FROM stdin;
\.


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.roles (role) FROM stdin;
\.


--
-- Name: album_album_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.album_album_id_seq', 1, false);


--
-- Name: composition_id_composition_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.composition_id_composition_seq', 6, true);


--
-- Name: musicians_musician_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.musicians_musician_id_seq', 1, false);


--
-- Name: performer_performer_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.performer_performer_id_seq', 1, false);


--
-- Name: rating_rating_number_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.rating_rating_number_seq', 12, true);


--
-- Name: album album_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.album
    ADD CONSTRAINT album_pk PRIMARY KEY (album_id);


--
-- Name: bands bands_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bands
    ADD CONSTRAINT bands_pk PRIMARY KEY (performer_id, musician_id, role);


--
-- Name: composition composition_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.composition
    ADD CONSTRAINT composition_pk PRIMARY KEY (id_composition);


--
-- Name: contents contents_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contents
    ADD CONSTRAINT contents_pk PRIMARY KEY (composition_id, album_id);


--
-- Name: discography discography_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discography
    ADD CONSTRAINT discography_pk PRIMARY KEY (album_id, performer_id);


--
-- Name: genre_distributions genre_distributions_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.genre_distributions
    ADD CONSTRAINT genre_distributions_pk PRIMARY KEY (composition_id, name_genre);


--
-- Name: label_collection label_collection_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.label_collection
    ADD CONSTRAINT label_collection_pk PRIMARY KEY (album_id, label_name);


--
-- Name: musicians musicians_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.musicians
    ADD CONSTRAINT musicians_pk PRIMARY KEY (musician_id);


--
-- Name: performer performer_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.performer
    ADD CONSTRAINT performer_pk PRIMARY KEY (performer_id);


--
-- Name: publisher publisher_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.publisher
    ADD CONSTRAINT publisher_pk PRIMARY KEY (publisher_name);


--
-- Name: rating rating_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rating
    ADD CONSTRAINT rating_pk PRIMARY KEY (rating_number);


--
-- Name: roles roles_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pk PRIMARY KEY (role);


--
-- Name: rating rating_changes; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER rating_changes AFTER INSERT OR DELETE OR UPDATE ON public.rating FOR EACH ROW EXECUTE FUNCTION public.update_mean_rating();


--
-- Name: contents album_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contents
    ADD CONSTRAINT album_fk FOREIGN KEY (album_id) REFERENCES public.album(album_id);


--
-- Name: discography album_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discography
    ADD CONSTRAINT album_fk FOREIGN KEY (album_id) REFERENCES public.album(album_id);


--
-- Name: label_collection album_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.label_collection
    ADD CONSTRAINT album_fk FOREIGN KEY (album_id) REFERENCES public.album(album_id);


--
-- Name: genre_distributions comp_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.genre_distributions
    ADD CONSTRAINT comp_fk FOREIGN KEY (composition_id) REFERENCES public.composition(id_composition) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: contents composition_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contents
    ADD CONSTRAINT composition_fk FOREIGN KEY (composition_id) REFERENCES public.composition(id_composition);


--
-- Name: rating composition_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rating
    ADD CONSTRAINT composition_fk FOREIGN KEY (composition_id) REFERENCES public.composition(id_composition);


--
-- Name: label_collection label_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.label_collection
    ADD CONSTRAINT label_fk FOREIGN KEY (label_name) REFERENCES public.publisher(publisher_name);


--
-- Name: bands musician_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bands
    ADD CONSTRAINT musician_fk FOREIGN KEY (musician_id) REFERENCES public.musicians(musician_id);


--
-- Name: bands performer_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bands
    ADD CONSTRAINT performer_fk FOREIGN KEY (performer_id) REFERENCES public.performer(performer_id);


--
-- Name: discography performer_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discography
    ADD CONSTRAINT performer_fk FOREIGN KEY (performer_id) REFERENCES public.performer(performer_id);


--
-- Name: bands role_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bands
    ADD CONSTRAINT role_fk FOREIGN KEY (role) REFERENCES public.roles(role);


--
-- PostgreSQL database dump complete
--

\unrestrict szkhOypyWUO8goK2TGWy3nBlN1aStXYEgNmVyvo82EfQfs3OO2O8lVWu71BIjnV

--
-- PostgreSQL database dump
--

\restrict NDoKBIynTfxH6AEE7Pcd6w5sNft5rTdzHOEBPXWLrph6WUfU2ttpwrgdfLpBieu

-- Dumped from database version 17.12 (Debian 17.12-0+deb13u1)
-- Dumped by pg_dump version 17.12 (Debian 17.12-0+deb13u1)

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
-- Name: music; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA music;


--
-- Name: update_mean_rating(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_mean_rating() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
	IF TG_OP = 'INSERT' THEN
		UPDATE composition 
		SET mean_rating = (SELECT AVG(mark) FROM rating WHERE composition_id = NEW.composition_id)
		WHERE id_composition = NEW.composition_id;
		RETURN NEW;
	ELSIF TG_OP = 'UPDATE' THEN 
		IF NEW.mark <> OLD.mark THEN 
			UPDATE composition
			SET mean_rating = (SELECT AVG(mark) FROM rating WHERE composition_id = NEW.composition_id)
			WHERE id_composition = NEW.composition_id;
		END IF;
		RETURN NEW;
	ELSIF TG_OP = 'DELETE' THEN 
		UPDATE composition 
		SET mean_rating = (SELECT AVG(mark) FROM rating WHERE composition_id = OLD.composition_id)
		WHERE id_composition = OLD.composition_id;
		RETURN OLD;
	END IF;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: album; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.album (
    album_id integer NOT NULL,
    name character varying(80) NOT NULL,
    release_year smallint,
    release_country character varying(80),
    CONSTRAINT year_check CHECK ((release_year > 0))
);


--
-- Name: album_album_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.album_album_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: album_album_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.album_album_id_seq OWNED BY public.album.album_id;


--
-- Name: bands; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.bands (
    performer_id integer NOT NULL,
    musician_id integer NOT NULL,
    role character varying(80) NOT NULL
);


--
-- Name: composition; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.composition (
    id_composition integer NOT NULL,
    title character varying(120) NOT NULL,
    mean_rating numeric(10,2),
    listen_link character varying(120),
    length character varying(80),
    CONSTRAINT length_check CHECK (((length)::text ~* '\d+\:\d{2}'::text)),
    CONSTRAINT link_check CHECK (((listen_link)::text ~* '^https?://'::text))
);


--
-- Name: composition_id_composition_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.composition_id_composition_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: composition_id_composition_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.composition_id_composition_seq OWNED BY public.composition.id_composition;


--
-- Name: contents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.contents (
    composition_id integer NOT NULL,
    album_id integer NOT NULL
);


--
-- Name: discography; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.discography (
    album_id integer NOT NULL,
    performer_id integer NOT NULL
);


--
-- Name: genre_distributions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.genre_distributions (
    composition_id integer NOT NULL,
    name_genre character varying(80) NOT NULL
);


--
-- Name: label_collection; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.label_collection (
    album_id integer NOT NULL,
    label_name character varying(80) NOT NULL
);


--
-- Name: musicians; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.musicians (
    musician_id integer NOT NULL,
    country character varying(80),
    first_name character varying(80) NOT NULL,
    last_name character varying(80) NOT NULL
);


--
-- Name: musicians_musician_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.musicians_musician_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: musicians_musician_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.musicians_musician_id_seq OWNED BY public.musicians.musician_id;


--
-- Name: performer; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.performer (
    performer_id integer NOT NULL,
    name character varying(80) NOT NULL,
    start_date date NOT NULL,
    end_date date,
    country character varying(80)
);


--
-- Name: performer_performer_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.performer_performer_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: performer_performer_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.performer_performer_id_seq OWNED BY public.performer.performer_id;


--
-- Name: publisher; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.publisher (
    publisher_name character varying(80) NOT NULL,
    country character varying(80),
    independent boolean,
    email character varying,
    CONSTRAINT email_check CHECK (((email)::text ~* '\w+@\w+\.\w+'::text))
);


--
-- Name: rating; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rating (
    rating_number integer NOT NULL,
    mark integer NOT NULL,
    author character varying(80) NOT NULL,
    comment character varying(300),
    composition_id integer NOT NULL,
    CONSTRAINT mark_constr CHECK (((mark > 0) AND (mark < 5)))
);


--
-- Name: rating_rating_number_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.rating_rating_number_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rating_rating_number_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.rating_rating_number_seq OWNED BY public.rating.rating_number;


--
-- Name: roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.roles (
    role character varying(80) NOT NULL
);


--
-- Name: album album_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.album ALTER COLUMN album_id SET DEFAULT nextval('public.album_album_id_seq'::regclass);


--
-- Name: composition id_composition; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.composition ALTER COLUMN id_composition SET DEFAULT nextval('public.composition_id_composition_seq'::regclass);


--
-- Name: musicians musician_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.musicians ALTER COLUMN musician_id SET DEFAULT nextval('public.musicians_musician_id_seq'::regclass);


--
-- Name: performer performer_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.performer ALTER COLUMN performer_id SET DEFAULT nextval('public.performer_performer_id_seq'::regclass);


--
-- Name: rating rating_number; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rating ALTER COLUMN rating_number SET DEFAULT nextval('public.rating_rating_number_seq'::regclass);


--
-- Data for Name: album; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.album (album_id, name, release_year, release_country) FROM stdin;
\.


--
-- Data for Name: bands; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.bands (performer_id, musician_id, role) FROM stdin;
\.


--
-- Data for Name: composition; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.composition (id_composition, title, mean_rating, listen_link, length) FROM stdin;
\.


--
-- Data for Name: contents; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.contents (composition_id, album_id) FROM stdin;
\.


--
-- Data for Name: discography; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.discography (album_id, performer_id) FROM stdin;
\.


--
-- Data for Name: genre_distributions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.genre_distributions (composition_id, name_genre) FROM stdin;
\.


--
-- Data for Name: label_collection; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.label_collection (album_id, label_name) FROM stdin;
\.


--
-- Data for Name: musicians; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.musicians (musician_id, country, first_name, last_name) FROM stdin;
\.


--
-- Data for Name: performer; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.performer (performer_id, name, start_date, end_date, country) FROM stdin;
\.


--
-- Data for Name: publisher; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.publisher (publisher_name, country, independent, email) FROM stdin;
\.


--
-- Data for Name: rating; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.rating (rating_number, mark, author, comment, composition_id) FROM stdin;
\.


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.roles (role) FROM stdin;
\.


--
-- Name: album_album_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.album_album_id_seq', 1, false);


--
-- Name: composition_id_composition_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.composition_id_composition_seq', 6, true);


--
-- Name: musicians_musician_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.musicians_musician_id_seq', 1, false);


--
-- Name: performer_performer_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.performer_performer_id_seq', 1, false);


--
-- Name: rating_rating_number_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.rating_rating_number_seq', 12, true);


--
-- Name: album album_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.album
    ADD CONSTRAINT album_pk PRIMARY KEY (album_id);


--
-- Name: bands bands_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bands
    ADD CONSTRAINT bands_pk PRIMARY KEY (performer_id, musician_id, role);


--
-- Name: composition composition_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.composition
    ADD CONSTRAINT composition_pk PRIMARY KEY (id_composition);


--
-- Name: contents contents_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contents
    ADD CONSTRAINT contents_pk PRIMARY KEY (composition_id, album_id);


--
-- Name: discography discography_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discography
    ADD CONSTRAINT discography_pk PRIMARY KEY (album_id, performer_id);


--
-- Name: genre_distributions genre_distributions_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.genre_distributions
    ADD CONSTRAINT genre_distributions_pk PRIMARY KEY (composition_id, name_genre);


--
-- Name: label_collection label_collection_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.label_collection
    ADD CONSTRAINT label_collection_pk PRIMARY KEY (album_id, label_name);


--
-- Name: musicians musicians_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.musicians
    ADD CONSTRAINT musicians_pk PRIMARY KEY (musician_id);


--
-- Name: performer performer_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.performer
    ADD CONSTRAINT performer_pk PRIMARY KEY (performer_id);


--
-- Name: publisher publisher_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.publisher
    ADD CONSTRAINT publisher_pk PRIMARY KEY (publisher_name);


--
-- Name: rating rating_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rating
    ADD CONSTRAINT rating_pk PRIMARY KEY (rating_number);


--
-- Name: roles roles_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pk PRIMARY KEY (role);


--
-- Name: rating rating_changes; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER rating_changes AFTER INSERT OR DELETE OR UPDATE ON public.rating FOR EACH ROW EXECUTE FUNCTION public.update_mean_rating();


--
-- Name: contents album_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contents
    ADD CONSTRAINT album_fk FOREIGN KEY (album_id) REFERENCES public.album(album_id);


--
-- Name: discography album_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discography
    ADD CONSTRAINT album_fk FOREIGN KEY (album_id) REFERENCES public.album(album_id);


--
-- Name: label_collection album_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.label_collection
    ADD CONSTRAINT album_fk FOREIGN KEY (album_id) REFERENCES public.album(album_id);


--
-- Name: genre_distributions comp_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.genre_distributions
    ADD CONSTRAINT comp_fk FOREIGN KEY (composition_id) REFERENCES public.composition(id_composition) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: contents composition_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contents
    ADD CONSTRAINT composition_fk FOREIGN KEY (composition_id) REFERENCES public.composition(id_composition);


--
-- Name: rating composition_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rating
    ADD CONSTRAINT composition_fk FOREIGN KEY (composition_id) REFERENCES public.composition(id_composition);


--
-- Name: label_collection label_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.label_collection
    ADD CONSTRAINT label_fk FOREIGN KEY (label_name) REFERENCES public.publisher(publisher_name);


--
-- Name: bands musician_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bands
    ADD CONSTRAINT musician_fk FOREIGN KEY (musician_id) REFERENCES public.musicians(musician_id);


--
-- Name: bands performer_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bands
    ADD CONSTRAINT performer_fk FOREIGN KEY (performer_id) REFERENCES public.performer(performer_id);


--
-- Name: discography performer_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discography
    ADD CONSTRAINT performer_fk FOREIGN KEY (performer_id) REFERENCES public.performer(performer_id);


--
-- Name: bands role_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bands
    ADD CONSTRAINT role_fk FOREIGN KEY (role) REFERENCES public.roles(role);


--
-- PostgreSQL database dump complete
--

\unrestrict NDoKBIynTfxH6AEE7Pcd6w5sNft5rTdzHOEBPXWLrph6WUfU2ttpwrgdfLpBieu

