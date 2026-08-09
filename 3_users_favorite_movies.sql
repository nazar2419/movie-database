SELECT
    u.id,
    u.username,
    ARRAY_AGG(ufm.movie_id ORDER BY ufm.movie_id)
        FILTER (WHERE ufm.movie_id IS NOT NULL) AS favorite_movie_ids
FROM users u
LEFT JOIN user_favorite_movies ufm
    ON ufm.user_id = u.id
GROUP BY
    u.id,
    u.username
ORDER BY
    u.id;