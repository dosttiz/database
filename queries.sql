INSERT INTO composition (title)
VALUES 
	('New Dawn Fades');

SELECT * 
FROM composition;


SELECT * 
FROM rating

INSERT INTO rating (mark, composition_id, author)
SELECT 4, id_composition, 'john'
FROM composition
WHERE title = 'New Dawn Fades'

DELETE FROM composition *;

DELETE FROM rating *;

INSERT INTO composition (title)
VALUES
	('Prelude and Fugue in C Minor')

SELECT * 
FROM composition

SELECT * 
FROM rating




INSERT INTO rating (composition_id, mark, author)
SELECT id_composition, 1, 'Nikita'
FROM composition
WHERE title = 'Prelude and Fugue in C Minor'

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

SELECT * FROM find_tracks('s');

SELECT * FROM v_composition_info;

-- indexes 
CREATE INDEX composition_idx
	ON composition(title);


CREATE INDEX album_idx
	ON album(name);

CREATE INDEX performer_idx
	ON performer(name);






SELECT * FROM find_tracks('s');



SELECT * FROM v_composition_info;






CALL add_band_members(2, 1, 'Vocals');

SELECT * FROM bands;

CALL add_album_to_performer(2, 1);


SELECT * FROM discography;



SELECT * 
FROM discography
INNER JOIN album USING (album_id)
	INNER JOIN performer USING (performer_id);

	

SELECT * FROM performer;

SELECT * FROM album;

CALL add_album_to_label(2, 'MIET RECORDS');

SELECT * FROM label_collection;


SELECT * FROM album;
SELECT * FROM publisher;
SELECT * FROM roles;


CALL link_composition_album(15, 1);


CALL apply_genre(14, 'Rock');



SELECT * FROM genre_distributions




CALL add_role('Vocals');

SELECT * FROM composition;



CALL add_publisher('MIET RECORDS', 'Russia', TRUE, 'records@miet.ru');

SELECT * FROM publisher;



CALL add_musician('John', 'Lennon', 'UK');

SELECT * FROM musicians


CALL add_performer('Joy Division', '1967-01-01'::date, NULL, 'UK');

CALL add_album('On The Other Side Of The Moon', 1979, 'UK');

SELECT * 
FROM album

CALL add_composition('Hopes And Dreams', 'https://music.ru', '3:54');




SELECT * 
FROM composition
WHERE title = '123'

