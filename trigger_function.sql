-- trigger on mean_rating

CREATE OR REPLACE FUNCTION update_mean_rating()
RETURNS TRIGGER 
LANGUAGE PLPGSQL
AS
$$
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
$$

CREATE TRIGGER rating_changes
AFTER INSERT OR UPDATE OR DELETE 
ON rating 
FOR EACH ROW 
EXECUTE PROCEDURE update_mean_rating();
