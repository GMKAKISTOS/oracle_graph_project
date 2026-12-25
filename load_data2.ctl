LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'C:\Users\panos\Desktop\raptopoulos\movies.csv'
BADFILE 'C:\Users\panos\Desktop\raptopoulos\movies.bad'
DISCARDFILE 'C:\Users\panos\Desktop\raptopoulos\movies.dsc'
INTO TABLE movies
APPEND
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
  movie_id,
  title "TRIM(:title)",
  budget "TO_NUMBER(TRIM(:budget))",
  countries "TRIM(:countries)",
  movie_imdb_id,
  imdb_rating "TO_NUMBER(TRIM(:imdb_rating))",
  imdb_votes,
  languages "TRIM(:languages)",
  plot CHAR(100000),
  poster "TRIM(:poster)",
  released "TO_DATE(TRIM(:released), 'YYYY-MM-DD')",
  revenue "TO_NUMBER(TRIM(:revenue))",
  runtime,
  tmdb_id FILLER,
  url "TRIM(:url)",
  year FILLER,
  genres "TRIM(:genres)"
)
