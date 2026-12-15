-- ** Diff code generated with pgModeler (PostgreSQL Database Modeler)
-- ** pgModeler version: 1.2.0-beta1
-- ** Diff date: 2026-12-13 20:43:28
-- ** Source model: music_catalogue
-- ** Database: music_catalogue
-- ** PostgreSQL version: 17.0

-- ** [ Diff summary ]
-- ** Dropped objects: 0
-- ** Created objects: 4
-- ** Changed objects: 1

SET search_path=public,pg_catalog,music;
-- ddl-end --


-- ** [ Created objects ]

-- object: length | type: COLUMN --
ALTER TABLE public.composition ADD COLUMN length varchar(80);
-- ddl-end --


-- object: country | type: COLUMN --
ALTER TABLE public.performer ADD COLUMN country varchar(80);
-- ddl-end --




-- ** [ Changed objects ]

ALTER TABLE public.performer ALTER COLUMN start_date SET NOT NULL;
-- ddl-end --


-- ** [ Created constraints ]

-- object: length_check | type: CONSTRAINT --
-- ALTER TABLE public.composition DROP CONSTRAINT IF EXISTS length_check CASCADE;
ALTER TABLE public.composition ADD CONSTRAINT length_check CHECK (length ~* '\d+\:\d{2}');
-- ddl-end --

-- object: email_check | type: CONSTRAINT --
-- ALTER TABLE public.publisher DROP CONSTRAINT IF EXISTS email_check CASCADE;
ALTER TABLE public.publisher ADD CONSTRAINT email_check CHECK (email ~* '\w+@\w+\.\w+');
-- ddl-end --

