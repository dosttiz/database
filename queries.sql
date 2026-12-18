-- procedures

-- master tables insert procedures
CREATE PROCEDURE add_composition(p_title varchar, p_listen_link varchar, p_length varchar)
LANGUAGE SQL
AS
$$
	INSERT INTO composition (title, listen_link, length)
	VALUES 
		(p_title, p_listen_link, p_length);
$$;

CREATE PROCEDURE add_album(p_name varchar, p_release_year integer, p_release_country varchar)
LANGUAGE SQL
AS 
$$
	INSERT INTO album (name, release_year, release_country)
	VALUES 
		(p_name, p_release_year, p_release_country);
$$;


CREATE PROCEDURE add_performer(p_name varchar, p_start_date date, p_end_date date, p_country varchar)
LANGUAGE SQL
AS
$$
	INSERT INTO performer (name, start_date, end_date, country)
	VALUES 
		(p_name, p_start_date, p_end_date, p_country);
$$;

CREATE PROCEDURE add_musician(p_first_name varchar, p_last_name varchar, p_country varchar)
LANGUAGE SQL
AS
$$
	INSERT INTO musicians (first_name, last_name, country)
	VALUES 
		(p_first_name, p_last_name, p_country);
$$;


CREATE PROCEDURE add_publisher(p_publisher_name varchar, p_country varchar, p_independent bool, p_email varchar)
LANGUAGE SQL
AS
$$
	INSERT INTO publisher (publisher_name, country, independent, email)
	VALUES
		(p_publisher_name, p_country, p_independent, p_email);
$$;


CREATE PROCEDURE add_role(p_role varchar)
LANGUAGE SQL
AS
$$
	INSERT INTO roles (role)
	VALUES
		(p_role);	
$$;


-- slave tables insert procedures 
CREATE PROCEDURE apply_genre(p_comp_id integer, p_genre_name varchar)
LANGUAGE SQL
AS
$$
	INSERT INTO genre_distributions (composition_id, name_genre)
	VALUES 
		(p_comp_id, p_genre_name);
$$;

CREATE PROCEDURE link_composition_album(p_comp_id integer, p_album_id integer)
LANGUAGE SQL
AS
$$
	INSERT INTO contents (composition_id, album_id)
	VALUES 
		(p_comp_id, p_album_id);
$$;


CREATE PROCEDURE add_album_to_label(p_album_id integer, p_label_name varchar)
LANGUAGE SQL
AS
$$
	INSERT INTO label_collection (album_id, label_name)
	VALUES 
		(p_album_id, p_label_name);
$$;


CREATE PROCEDURE add_album_to_performer(album_id integer, performer_id integer)
LANGUAGE SQL
AS
$$
	INSERT INTO discography (album_id, performer_id)
	VALUES 
		(album_id, performer_id);
$$;


CREATE PROCEDURE add_band_members(p_performer_id integer, p_musician_id integer, p_role varchar)
LANGUAGE SQL
AS
$$
	INSERT INTO bands (performer_id, musician_id, role)
	VALUES
		(p_performer_id, p_musician_id, p_role);
$$;


CREATE PROCEDURE add_rating(p_composition_id integer, p_mark integer, p_author varchar, p_comment varchar)
LANGUAGE SQL
AS
$$
	INSERT INTO rating (composition_id, mark, author, comment)
	VALUES
		(p_composition_id, p_mark, p_author, p_comment);		
$$;

-- views for user-friendly dataview and editing
-- view (PERFORMER, ALBUM, COMPOSITION)
CREATE VIEW v_composition_info AS
SELECT id_composition, title, listen_link, composition.length, mean_rating,
	album_id, album.name AS album_name, 
	album.release_year, album.release_country,
	performer_id, performer.name AS performer_name, 
	performer.country AS performer_country
FROM composition 
	FULL OUTER JOIN contents ON contents.composition_id = composition.id_composition
	FULL OUTER JOIN album USING (album_id)
	FULL OUTER JOIN discography USING (album_id)
	FULL OUTER JOIN performer USING (performer_id);


-- view (COMPOSITION, GENRE)
CREATE VIEW v_composition_genre AS
SELECT id_composition, title, name_genre
FROM composition
	FULL OUTER JOIN genre_distributions ON composition.id_composition = genre_distributions.composition_id;

-- view (MUSICIAN, PERFORMER, ROLE)
CREATE VIEW v_musicians_bands AS
SELECT musician_id, first_name, last_name, musicians.country AS musician_country, 
	performer.performer_id, performer.name AS performer_name, 
	performer.country AS performer_country, start_date, end_date,
	roles.role
FROM musicians
	FULL OUTER JOIN bands USING (musician_id)
	FULL OUTER JOIN performer USING (performer_id)
	FULL OUTER JOIN roles USING (role);


-- view (ALBUM, PUBLISHER)
CREATE VIEW v_publishing AS
SELECT album_id, album.name AS album_name, 
	release_year, album.release_country AS album_release_country, publisher_name, 
	country AS publisher_country
FROM album
	FULL OUTER JOIN label_collection USING (album_id)
	FULL OUTER JOIN publisher ON label_collection.label_name = publisher.publisher_name;


-- view (COMPOSITION, RATINGS)
CREATE VIEW v_ratings AS
SELECT id_composition, title, mean_rating, rating_number, mark, author, comment
FROM composition
	LEFT JOIN rating ON composition.id_composition = rating.composition_id;


-- function: find tracks by keywords
CREATE TYPE search_result AS (
	return_type varchar(80),
	title varchar(80),
	item_id integer
);
CREATE OR REPLACE FUNCTION find_tracks(keyword varchar) RETURNS SETOF search_result
LANGUAGE SQL
AS $$
	SELECT * 
	FROM 
	(
		SELECT 'Composition' AS return_type, title AS title, id_composition AS item_id
		FROM v_composition_info
		WHERE title ILIKE '%' || keyword || '%'
		UNION
		SELECT 'Album' AS return_type, album_name AS title, album_id AS item_id
		FROM v_composition_info
		WHERE album_name ILIKE '%' || keyword || '%'
		UNION
		SELECT 'Performer' AS return_type, performer_name AS title, performer_id AS item_id
		FROM v_composition_info
		WHERE performer_name ILIKE '%' || keyword || '%'
	) rt
	ORDER BY 
		CASE return_type 
			WHEN 'Composition' THEN 1 
			WHEN 'Album' THEN 2 
			WHEN 'Performer' THEN 3
		END, title;
$$;

-- indexes 
CREATE INDEX composition_idx
	ON composition(title);


CREATE INDEX album_idx
	ON album(name);

CREATE INDEX performer_idx
	ON performer(name);

-- clear database
TRUNCATE contents;
TRUNCATE label_collection;
TRUNCATE genre_distributions;
TRUNCATE discography;
TRUNCATE bands;

TRUNCATE composition CASCADE;
TRUNCATE album CASCADE;
TRUNCATE publisher CASCADE;
TRUNCATE musicians CASCADE;
TRUNCATE performer CASCADE;
TRUNCATE roles CASCADE;


-- запросы к базе данных
-- 1) чтобы привлечь внимание немолодой аудитории руководство решает расширить дискографию своего магазина.
-- теперь в их коллекции добавится все композиции, выпущенные после 2000 года, но исполнителем будет
-- "ВИА _исполнитель_", композиции будут называться "Песня о _исходное_название_", и вне зависимости, от того,
-- в каком альбоме была композиция, все они будут теперь в "_исполнитель_: Золотая Коллекция"
-- вывести на экран, полученных исполнителей, их альбомы, и композиции, 
-- в базу данных изменения не вносить 
SELECT DISTINCT 'Песня о ' || title, performer.name ||  ': Золотая Коллекция', 'ВИА ' || performer.name
FROM composition
	INNER JOIN contents ON composition.id_composition = contents.composition_id
	INNER JOIN album USING (album_id)
	INNER JOIN discography USING (album_id)
	INNER JOIN performer USING (performer_id)
WHERE album.release_year > 2000


-- 2) После распада The Beatles все участники коллектива решили начать сольную карьеру, а чтобы было проще
-- все записанные вместе песни присвоить себе в первый сольный альбом "_участник_: The New Beginning"
DO
$$
DECLARE
	comp_rec record;
	musician_rec record;
	new_performer_temp integer;
	new_album_temp integer;
BEGIN
	FOR musician_rec IN (
		SELECT DISTINCT musician_id, first_name, last_name, end_date, performer_country
		FROM v_musicians_bands
		WHERE performer_name = 'The Beatles'
		) LOOP

		CALL add_performer(musician_rec.first_name || ' ' || musician_rec.last_name, 
			musician_rec.end_date, NULL, musician_rec.performer_country);
		
		SELECT performer_id INTO new_performer_temp
		FROM performer
		WHERE name = musician_rec.first_name || ' ' || musician_rec.last_name
		ORDER BY performer_id DESC
		LIMIT 1;

		CALL add_album(musician_rec.first_name || ' ' || musician_rec.last_name || ': The New Beginning',
			extract(year from musician_rec.end_date)::integer, musician_rec.performer_country);

		SELECT album_id INTO new_album_temp
		FROM album
		WHERE name = musician_rec.first_name || ' ' || musician_rec.last_name || ': The New Beginning'
		ORDER BY album_id DESC 
		LIMIT 1;

		CALL add_album_to_performer(new_album_temp, new_performer_temp);

		INSERT INTO contents
		SELECT DISTINCT id_composition, new_album_temp
		FROM v_composition_info
		WHERE performer_name = 'The Beatles' AND id_composition IS NOT NULL;

		IF (SELECT role FROM roles WHERE role = 'Leader') IS NULL THEN
			CALL add_role('Leader');
		END IF;
		CALL add_band_members(new_performer_temp, musician_rec.musician_id, 'Leader');
			
	END LOOP;
END
$$;

SELECT DISTINCT musician_id, first_name, last_name, end_date, performer_country, role
FROM v_musicians_bands
WHERE performer_name = 'The Beatles'

SELECT * FROM v_composition_info

-- 3) Вывести топ рецензентов с наибольшим числом негативных (< 3) оценок, их самые нелюбимые композиции
WITH bad_authors AS (
	SELECT author
	FROM v_ratings
	WHERE mark < 3
	GROUP BY author 
	ORDER BY COUNT(author) DESC
),
avg_rate_per_auth AS (
	SELECT author, id_composition, AVG(mark) AS avg_mark
	FROM v_ratings
	WHERE author IN (SELECT author FROM bad_authors)
	GROUP BY author, id_composition
),
minimal_rate AS (
	SELECT author, id_composition, MIN(avg_mark) AS minimal_mark
	FROM avg_rate_per_auth
	GROUP BY author, id_composition
)
SELECT author, title, minimal_mark
FROM minimal_rate
	INNER JOIN composition USING(id_composition)

SELECT * FROM v_ratings
-- 4) Всю электронную музыку (жанры=EDM, Electronic, %synth%, %electro% итд итп), то есть, альбомы, содержащие хотя бы одну 
-- композицию в таких жанрах добавить издателю "MIET RECORDS"
DO
$$
DECLARE 
	alb_id integer;
BEGIN
	FOR alb_id IN (
		SELECT DISTINCT album_id 
		FROM genre_distributions
			INNER JOIN v_composition_info 
			ON v_composition_info.id_composition = genre_distributions.composition_id
		WHERE (name_genre ~* 'EDM' OR name_genre ~* '.*elec.*' OR name_genre ~* '.*synth.*')
			AND album_id IS NOT NULL -- only tracks from albums! because view uses OUTER JOIN
	) LOOP
		CALL add_album_to_label(alb_id, 'MIET RECORDS');
	END LOOP;
END
$$;

SELECT * FROM v_composition_info


-- 5) Для самой успешной композиции каждого исполнителя (по рейтингу) Создать отдельный альбом 
-- с именем вида "_имя_композиции_, _имя_издателя_ special edition"
DO 
$$
DECLARE 
	perf_rec record;
	new_album_temp record;
BEGIN
	FOR perf_rec IN (
		SELECT DISTINCT ON (performer_id) performer_id, album_id, title, id_composition, publisher_name, 
			comp.release_year, comp.release_country
		FROM v_composition_info comp
			LEFT JOIN v_publishing USING(album_id)
		WHERE 
			id_composition = (SELECT id_composition 
							FROM v_composition_info 
							WHERE performer_id = comp.performer_id AND NOT mean_rating IS NULL
							ORDER BY mean_rating DESC
							LIMIT 1
							) AND NOT title IS NULL AND NOT publisher_name IS NULL
	) LOOP
		CALL add_album(perf_rec.title || ', ' || perf_rec.publisher_name || ' special edition', 
			perf_rec.release_year, perf_rec.release_country);

		SELECT * INTO new_album_temp
		FROM v_composition_info
		WHERE album_name = perf_rec.title || ', ' || perf_rec.publisher_name || ' special edition'
		ORDER BY album_id DESC
		LIMIT 1;
		
		CALL add_album_to_performer(new_album_temp.album_id, perf_rec.performer_id);
		CALL add_album_to_label(new_album_temp.album_id, perf_rec.publisher_name);
		CALL link_composition_album(perf_rec.id_composition, new_album_temp.album_id);
	END LOOP;
END
$$;

SELECT * FROM v_composition_info




-- insert values
DO
$$
DECLARE
    p_beatles int; p_daft int; p_m83 int; p_solo_artist int;
    m_john int; m_paul int; m_thomas int; m_guy int;
    a_abbey int; a_letitbe int; a_ram int; a_discovery int; a_hurry int; a_solo int;
    c_come int; c_hey int; c_getlucky int; c_around int; c_midnight int; c_orphan int;
BEGIN

    CALL add_role('Vocals');
    CALL add_role('Guitar');
    CALL add_role('Bass');
    CALL add_role('Synthesizer');
    CALL add_role('Leader');

    INSERT INTO publisher (publisher_name, country) VALUES
        ('Apple Records', 'UK'),
        ('Columbia Records', 'USA'),
        ('Mute Records', 'UK'),
        ('MIET RECORDS', 'Russia')
    ON CONFLICT (publisher_name) DO NOTHING;

    CALL add_performer('The Beatles', '1960-01-01', '1970-04-10', 'UK');
    SELECT performer_id INTO p_beatles FROM performer WHERE name = 'The Beatles' ORDER BY performer_id DESC LIMIT 1;

    CALL add_performer('Daft Punk', '1993-01-01', '2021-02-22', 'France');
    SELECT performer_id INTO p_daft FROM performer WHERE name = 'Daft Punk' ORDER BY performer_id DESC LIMIT 1;

    CALL add_performer('M83', '2001-01-01', NULL, 'France');
    SELECT performer_id INTO p_m83 FROM performer WHERE name = 'M83' ORDER BY performer_id DESC LIMIT 1;


    CALL add_performer('Indie Soloist', '2022-05-01', NULL, 'Russia');


    CALL add_musician('John', 'Lennon', 'UK');
    SELECT musician_id INTO m_john FROM musicians WHERE first_name = 'John' AND last_name = 'Lennon' ORDER BY musician_id DESC LIMIT 1;

    CALL add_musician('Paul', 'McCartney', 'UK');
    SELECT musician_id INTO m_paul FROM musicians WHERE first_name = 'Paul' AND last_name = 'McCartney' ORDER BY musician_id DESC LIMIT 1;

    CALL add_musician('Thomas', 'Bangalter', 'UK');
    SELECT musician_id INTO m_thomas FROM musicians WHERE first_name = 'Thomas' AND last_name = 'Bangalter' ORDER BY musician_id DESC LIMIT 1;

    CALL add_musician('Guy-Manuel', 'de Homem-Christo', 'UK');
    SELECT musician_id INTO m_guy FROM musicians WHERE first_name = 'Guy-Manuel' ORDER BY musician_id DESC LIMIT 1;


    CALL add_album('Abbey Road', 1969, 'UK');
    SELECT album_id INTO a_abbey FROM album WHERE name = 'Abbey Road' ORDER BY album_id DESC LIMIT 1;

    CALL add_album('Let It Be', 1970, 'UK');
    SELECT album_id INTO a_letitbe FROM album WHERE name = 'Let It Be' ORDER BY album_id DESC LIMIT 1;

    CALL add_album('Discovery', 2001, 'France');
    SELECT album_id INTO a_discovery FROM album WHERE name = 'Discovery' ORDER BY album_id DESC LIMIT 1;

    CALL add_album('Random Access Memories', 2013, 'France');
    SELECT album_id INTO a_ram FROM album WHERE name = 'Random Access Memories' ORDER BY album_id DESC LIMIT 1;

    CALL add_album('Hurry Up, Were Dreaming', 2011, 'France');
    SELECT album_id INTO a_hurry FROM album WHERE name = 'Hurry Up, Were Dreaming' ORDER BY album_id DESC LIMIT 1;


    CALL add_composition('Come Together', 'https://music.example', '00:04:19');
    SELECT id_composition INTO c_come FROM composition WHERE title = 'Come Together' ORDER BY id_composition DESC LIMIT 1;

    CALL add_composition('Let It Be', 'https://music.example', '00:04:03');
    SELECT id_composition INTO c_hey FROM composition WHERE title = 'Let It Be' ORDER BY id_composition DESC LIMIT 1;

    CALL add_composition('Get Lucky', 'https://music.example', '00:06:09');
    SELECT id_composition INTO c_getlucky FROM composition WHERE title = 'Get Lucky' ORDER BY id_composition DESC LIMIT 1;

    CALL add_composition('Harder Better Faster Stronger', 'https://music.example', '00:03:44');
    SELECT id_composition INTO c_around FROM composition WHERE title = 'Harder Better Faster Stronger' ORDER BY id_composition DESC LIMIT 1;

    CALL add_composition('Midnight City', 'https://music.example', '00:04:03');
    SELECT id_composition INTO c_midnight FROM composition WHERE title = 'Midnight City' ORDER BY id_composition DESC LIMIT 1;


    CALL add_composition('Unreleased Demo', 'https://music.example', '00:02:15');




    CALL add_band_members(p_beatles, m_john, 'Vocals');
    CALL add_band_members(p_beatles, m_john, 'Guitar');
    CALL add_band_members(p_beatles, m_paul, 'Bass');
    CALL add_band_members(p_daft, m_thomas, 'Synthesizer');
    CALL add_band_members(p_daft, m_guy, 'Synthesizer');


    CALL add_album_to_performer(a_abbey, p_beatles);
    CALL add_album_to_performer(a_letitbe, p_beatles);
    CALL add_album_to_performer(a_discovery, p_daft);
    CALL add_album_to_performer(a_ram, p_daft);
    CALL add_album_to_performer(a_hurry, p_m83);


    CALL link_composition_album(c_come, a_abbey);
    CALL link_composition_album(c_hey, a_letitbe);
    CALL link_composition_album(c_around, a_discovery);
    CALL link_composition_album(c_getlucky, a_ram);
    CALL link_composition_album(c_getlucky, a_discovery); 
    CALL link_composition_album(c_midnight, a_hurry);


    CALL apply_genre(c_come, 'Rock');
    CALL apply_genre(c_hey, 'Pop Rock');
    CALL apply_genre(c_getlucky, 'Electronic');
    CALL apply_genre(c_getlucky, 'EDM');
    CALL apply_genre(c_around, 'Electronic');
    CALL apply_genre(c_midnight, 'Synthpop');


    CALL add_album_to_label(a_abbey, 'Apple Records');
    CALL add_album_to_label(a_letitbe, 'Apple Records');
    CALL add_album_to_label(a_ram, 'Columbia Records');
    CALL add_album_to_label(a_discovery, 'Columbia Records');
    CALL add_album_to_label(a_hurry, 'Mute Records');


    INSERT INTO rating (composition_id, mark, author) VALUES
        (c_come, 2, 'AngryCritic'),
        (c_hey, 1, 'AngryCritic'),
        (c_around, 2, 'AngryCritic'),
        (c_getlucky, 4, 'AngryCritic'),
        (c_around, 1, 'StrictReviewer'),
        (c_midnight, 2, 'StrictReviewer'),
        (c_come, 4, 'StrictReviewer'),
        (c_come, 4, 'MusicFan'),
        (c_getlucky, 4, 'MusicFan'),
        (c_midnight, 4, 'MusicFan');

END
$$;
