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
CREATE PROCEDURE add_composition(title varchar, listen_link varchar, length varchar)
LANGUAGE SQL
AS
$$
	INSERT INTO composition (title, listen_link, length)
	VALUES 
		(title, listen_link, length)
$$;

CREATE PROCEDURE add_album(name varchar, release_year integer, release_country varchar)
LANGUAGE SQL
AS 
$$
	INSERT INTO album (name, release_year, release_country)
	VALUES 
		(name, release_year, release_country);
$$;

CREATE PROCEDURE add_performer(name varchar, start_date date, end_date date, country varchar)
LANGUAGE SQL
AS
$$
	INSERT INTO performer (name, start_date, end_date, country)
	VALUES 
		(name, start_date, end_date, country);
$$;

CREATE PROCEDURE add_musician(first_name varchar, last_name varchar, country varchar)
LANGUAGE SQL
AS
$$
	INSERT INTO musicians (first_name, last_name, country)
	VALUES 
		(first_name, last_name, country);
$$;

CREATE PROCEDURE add_publisher(publisher_name varchar, country varchar, independent bool, email varchar)
LANGUAGE SQL
AS
$$
	INSERT INTO publisher (publisher_name, country, independent, email)
	VALUES
		(publisher_name, country, independent, email);
$$;

CREATE PROCEDURE add_role(role varchar)
LANGUAGE SQL
AS
$$
	INSERT INTO roles (role)
	VALUES
		(role);	
$$;

-- slave tables insert procedures 
CREATE PROCEDURE apply_genre(comp_id integer, genre_name varchar)
LANGUAGE SQL
AS
$$
	INSERT INTO genre_distributions (composition_id, name_genre)
	VALUES 
		(comp_id, genre_name);
$$;

CREATE PROCEDURE link_composition_album(comp_id integer, album_id integer)
LANGUAGE SQL
AS
$$
	INSERT INTO contents (composition_id, album_id)
	VALUES 
		(comp_id, album_id);
$$;

SELECT * FROM album;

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

