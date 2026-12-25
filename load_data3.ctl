LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'C:\Users\panos\Desktop\raptopoulos\acted_in.csv'
BADFILE 'C:\Users\panos\Desktop\raptopoulos\acted_in.bad'
DISCARDFILE 'C:\Users\panos\Desktop\raptopoulos\acted_in.dsc'
INTO TABLE acted_in
APPEND
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
movie_id,
person_tmdb_id,
role
)
