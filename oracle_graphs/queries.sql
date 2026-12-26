-- Row counts: expect 4039 and 88234
SELECT COUNT(*) FROM fb_users;
SELECT COUNT(*) FROM friendships;
-- Friends of user 0 (friendship is mutual, so match either direction)
SELECT friend_id
FROM GRAPH_TABLE (facebook_graph
  MATCH (a IS fb_user WHERE a.user_id = 0) -[IS friend]- (b IS fb_user)
  COLUMNS (b.user_id AS friend_id))
ORDER BY friend_id;
-- Ten users with the most friends
SELECT user_id, COUNT(*) AS friends
FROM GRAPH_TABLE (facebook_graph
  MATCH (a IS fb_user) -[IS friend]- (b IS fb_user)
  COLUMNS (a.user_id AS user_id))
GROUP BY user_id
ORDER BY friends DESC
FETCH FIRST 10 ROWS ONLY;
-- Mutual friends of users 0 and 1
SELECT mutual_id
FROM GRAPH_TABLE (facebook_graph
  MATCH (a IS fb_user WHERE a.user_id = 0) -[IS friend]- (c IS fb_user)
        -[IS friend]- (b IS fb_user WHERE b.user_id = 1)
  COLUMNS (c.user_id AS mutual_id));
--
-- Row counts: expect 4039 and 88234
EXPLAIN PLAN FOR SELECT COUNT(*) FROM fb_users WHERE user_id = 4038;
EXPLAIN PLAN FOR SELECT COUNT(*) FROM friendships WHERE friendship_id = 88234;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(format => 'ALLSTATS LAST'));
-- Friends of user 0 (friendship is mutual, so match either direction)
EXPLAIN PLAN FOR SELECT friend_id
FROM GRAPH_TABLE (facebook_graph
  MATCH (a IS fb_user WHERE a.user_id = 0) -[IS friend]- (b IS fb_user)
  COLUMNS (b.user_id AS friend_id))
ORDER BY friend_id;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(format => 'ALLSTATS LAST'));
-- Ten users with the most friends
EXPLAIN PLAN FOR SELECT user_id, COUNT(*) AS friends
FROM GRAPH_TABLE (facebook_graph
  MATCH (a IS fb_user) -[IS friend]- (b IS fb_user)
  COLUMNS (a.user_id AS user_id))
GROUP BY user_id
ORDER BY friends DESC
FETCH FIRST 10 ROWS ONLY;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(format => 'ALLSTATS LAST'));
-- Mutual friends of users 0 and 1
EXPLAIN PLAN FOR SELECT mutual_id
FROM GRAPH_TABLE (facebook_graph
  MATCH (a IS fb_user WHERE a.user_id = 0) -[IS friend]- (c IS fb_user)
        -[IS friend]- (b IS fb_user WHERE b.user_id = 1)
  COLUMNS (c.user_id AS mutual_id));
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(format => 'ALLSTATS LAST'));
--
EXPLAIN PLAN FOR SELECT * FROM fb_users;
EXPLAIN PLAN FOR SELECT COUNT(*) FROM friendships;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(format => 'ALLSTATS LAST'));
