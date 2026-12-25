DROP PROPERTY GRAPH IF EXISTS movie_graph;
DROP TRIGGER IF EXISTS trigger_movies_pk_on_update_cascade;
DROP TRIGGER IF EXISTS trigger_persons_pk_on_update_cascade;
DROP TABLE IF EXISTS acted_in CASCADE CONSTRAINTS PURGE;
DROP TABLE IF EXISTS movies CASCADE CONSTRAINTS PURGE;
DROP TABLE IF EXISTS persons CASCADE CONSTRAINTS PURGE;
--
SELECT * FROM persons;
SELECT * FROM movies;
SELECT * FROM acted_in;
--
SELECT * FROM acted_in WHERE movie_id = 1;
SELECT * FROM acted_in WHERE movie_id = 9999;
--
UPDATE movies SET movie_id = 9999 WHERE movie_id = 1;
COMMIT;
--
SELECT * FROM acted_in WHERE movie_id = 1;
SELECT * FROM acted_in WHERE movie_id = 9999;
--
SELECT * FROM acted_in WHERE person_tmdb_id  = 3;
SELECT * FROM acted_in WHERE person_tmdb_id  = 9999;
--
UPDATE persons SET person_tmdb_id  = 9999 WHERE person_tmdb_id  = 3;
COMMIT;
--
SELECT * FROM acted_in WHERE person_tmdb_id  = 3;
SELECT * FROM acted_in WHERE person_tmdb_id  = 9999;
--
CREATE OR REPLACE PROPERTY GRAPH movie_graph
  VERTEX TABLES (
    persons
      KEY (person_tmdb_id)
      LABEL person
      PROPERTIES ARE ALL COLUMNS,
    movies
      KEY (movie_id)
      LABEL movie
      PROPERTIES ARE ALL COLUMNS
  )
  EDGE TABLES (
    acted_in
      KEY (acted_in_id)
      SOURCE KEY (person_tmdb_id) REFERENCES persons (person_tmdb_id)
      DESTINATION KEY (movie_id) REFERENCES movies (movie_id)
      LABEL acted_in
      PROPERTIES (role)
  );
