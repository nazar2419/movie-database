SELECT
    p.id,
    p.first_name,
    p.last_name,
    COALESCE(SUM(m.budget), 0) AS total_movies_budget
FROM persons p
JOIN movie_actors ma
    ON ma.person_id = p.id
JOIN movies m
    ON m.id = ma.movie_id
GROUP BY
    p.id,
    p.first_name,
    p.last_name
ORDER BY
    p.id;