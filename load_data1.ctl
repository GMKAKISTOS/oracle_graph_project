LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'C:\Users\panos\Desktop\raptopoulos\persons.csv'
BADFILE 'C:\Users\panos\Desktop\raptopoulos\persons.bad'
DISCARDFILE 'C:\Users\panos\Desktop\raptopoulos\persons.dsc'
INTO TABLE persons
APPEND
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
  person_tmdb_id,
  bio CHAR(100000),
  born "TO_DATE(TRIM(:born), 'YYYY-MM-DD')",
  born_in "TRIM(BOTH CHR(9) FROM TRIM(:born_in))",
  died "TO_DATE(TRIM(:died), 'YYYY-MM-DD')",
  person_imdb_id,
  name "TRIM(:name)",
  person_poster "TRIM(:person_poster)",
  person_url "TRIM(:person_url)"
)
