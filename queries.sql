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

CALL add_performer('Joy Division', '1967-01-01'::date, NULL, 'UK');

CALL add_album('On The Other Side Of The Moon', 1979, 'UK');

SELECT * 
FROM album

CALL add_composition('st Matthew Passion, Erbarme Dich');

SELECT * 
FROM composition
WHERE title = '123'

