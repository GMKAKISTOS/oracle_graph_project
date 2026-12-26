# Oracle Graph Project

Two examples of Oracle **SQL property graphs**: data is loaded into relational tables with SQL\*Loader, a graph is defined over the tables, queried with `GRAPH_TABLE` and visualized in Jupyter.

| Example | Graph | Notebook |
|---------|-------|----------|
| Movies and actors | `movie_graph` | `oracle_graphs/oracle_graphs.ipynb` |
| Facebook friendships | `facebook_graph` | `oracle_graphs/ego_facebook.ipynb` |

Both use the same database user. The sections up to "Key update cascades" cover setup and the movie example.

## Movie graph model

```mermaid
graph LR
    P((person)) -- "acted_in (role)" --> M((movie))
```

| Table      | Graph element   | Key              | Rows loaded |
|------------|-----------------|------------------|-------------|
| `persons`  | vertex `person` | `person_tmdb_id` | 444 |
| `movies`   | vertex `movie`  | `movie_id`       | 93  |
| `acted_in` | edge `acted_in` | `acted_in_id`    | 372 |

The data comes from the Neo4j sample import files ([persons](https://data.neo4j.com/importing-cypher/persons.csv), [movies](https://data.neo4j.com/importing-cypher/movies.csv), [acted_in](https://data.neo4j.com/importing-cypher/acted_in.csv)).

## Repository layout

| Path | Contents |
|------|----------|
| `oracle_graphs/oracle_graphs.ipynb` | Main workflow: download, schema, load, query, visualize |
| `oracle_graphs/load_data*.log` | SQL\*Loader logs for the movie data |
| `oracle_graphs/ego_facebook.ipynb` | Facebook workflow: schema, load, visualize, explain plan |
| `oracle_graphs/schema.sql`, `queries.sql` | Facebook schema, example queries and execution plans |
| `oracle_graphs/fb_users.csv`, `friendships.csv` | Facebook source data |
| `oracle_graphs/load_users.*`, `load_friendships.*` | Facebook control files and load logs |
| `pictures/` | Screenshots |
| `persons.csv`, `movies.csv`, `acted_in.csv` | Source data |
| `load_data1.ctl` to `load_data3.ctl` | Control files for persons, movies and acted_in |
| `sys.sql` | Grant and revoke of `CREATE PROPERTY GRAPH` for `hr2` |
| `hr2.sql` | Cleanup, key update cascade tests and graph definition |

## Requirements

- Oracle Database 23ai or later, with a pluggable database named `FREEPDB1`
- SQL\*Loader (`sqlldr`) on your `PATH`
- Python 3 and Jupyter
- A JDK, needed by the graph client's Java bridge

```bash
pip install jupyterlab oracledb pandas oracle-graph-client
```

`oracle-graph-client` includes the `oraclegraph` visualization widget. Choose a version compatible with your database.

## Setup

### 1. Create the database user

Run as a privileged user. This step is not included in the repository's scripts.

```sql
ALTER SESSION SET CONTAINER = freepdb1;

CREATE USER hr2 IDENTIFIED BY hr2 DEFAULT TABLESPACE users QUOTA UNLIMITED ON users;

GRANT CREATE SESSION, CREATE TABLE, CREATE SEQUENCE, CREATE TRIGGER,
      CREATE PROPERTY GRAPH TO hr2;
```

The `hr2`/`hr2` credentials are for local testing only. Don't run all of `sys.sql` here because its second half revokes the graph privilege.

### 2. Set your data folder

The notebook and control files use the local path `C:\Users\panos\Desktop\raptopoulos`. Replace it with your own folder. The notebook rewrites the control files so edit the paths in the notebook cells.

### 3. Run the notebook

```bash
jupyter lab oracle_graphs/oracle_graphs.ipynb
```

Run the cells in order. They:

1. Download the three CSV files.
2. **Drop** and recreate the tables, the property graph and two update triggers.
3. Write the control files and load the data with `sqlldr`.
4. Query and visualize the graph.

The notebook connects to `localhost:1521/freepdb1`. Change this if your database differs.

### 4. Re-enable the foreign keys

The direct path load (`direct=true`) disables the two foreign keys on `acted_in` and does **not** re-enable them. Run this as `hr2` after loading:

```sql
ALTER TABLE acted_in ENABLE VALIDATE CONSTRAINT fk_acted_movie;
ALTER TABLE acted_in ENABLE VALIDATE CONSTRAINT fk_acted_person;
```

Until then referential integrity and `ON DELETE CASCADE` are not enforced.

## Example query

List the cast of *Toy Story*:

```sql
SELECT *
FROM GRAPH_TABLE (
  movie_graph
  MATCH (p IS person) -[e IS acted_in]-> (m IS movie)
  COLUMNS (p.name AS actor, e.role AS role, m.title AS movie)
)
WHERE movie = 'Toy Story';
```

## Key update cascades

Oracle has no `ON UPDATE CASCADE` clause so `AFTER UPDATE` triggers copy changes of `movie_id` and `person_tmdb_id` into `acted_in`.

`hr2.sql` tests this. **Run it in sections, not as one script** since it starts by dropping the tables that later statements need. To test the cascades load the data with the notebook and then run only the `SELECT`, `UPDATE` and `COMMIT` statements. The updates permanently change key values so rerun the notebook to reset them.

## Facebook friendship graph

```mermaid
graph LR
    A((fb_user)) -- friend --- B((fb_user))
```

| Table         | Graph element    | Key             | Rows   |
|---------------|------------------|-----------------|--------|
| `fb_users`    | vertex `fb_user` | `user_id`       | 4,039  |
| `friendships` | edge `friend`    | `friendship_id` | 88,234 |

`is_ego = 1` marks the 10 ego users. The node and edge counts match the SNAP [ego-Facebook](https://snap.stanford.edu/data/ego-Facebook.html) dataset.

Each friendship is stored once. Friendship is mutual, so match it without a direction (`-[IS friend]-`).

### Run it

1. Complete steps 1 and 2 above. The paths in this notebook point to the `oracle_graphs` folder inside your data folder.
2. Start Jupyter and run `ego_facebook.ipynb` in order. It **drops** and recreates the Facebook tables and graph, loads both CSV files and draws up to 100 edges from user 0.
3. Re-enable the foreign keys, which the direct path load leaves disabled:

```sql
ALTER TABLE friendships ENABLE VALIDATE CONSTRAINT fk_friend_1;
ALTER TABLE friendships ENABLE VALIDATE CONSTRAINT fk_friend_2;
```

`schema.sql` creates the same schema without the notebook (it does not load data).

### Queries

`queries.sql` lists a user's friends, the ten users with the most friends and the mutual friends of two users. For example:

```sql
SELECT mutual_id
FROM GRAPH_TABLE (facebook_graph
  MATCH (a IS fb_user WHERE a.user_id = 0) -[IS friend]- (c IS fb_user)
        -[IS friend]- (b IS fb_user WHERE b.user_id = 1)
  COLUMNS (c.user_id AS mutual_id));
```

### Known issue

The update trigger on `fb_users` does not cascade `user_id` changes. It only matches rows where `user1_id` **and** `user2_id` both equal the old ID, and no such rows exist in this data.
