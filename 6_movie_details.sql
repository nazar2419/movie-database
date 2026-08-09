SELECT
    m.id,
    m.title,
    m.release_date,
    m.duration_minutes AS duration,
    m.description,

    -- Poster
    (
        SELECT json_build_object(
            'id', f.id,
            'file_name', f.file_name,
            'mime_type', f.mime_type,
            'key', f.key,
            'url', f.url
        )
        FROM files f
        WHERE f.id = m.poster_file_id
    ) AS poster,

    -- Director
    json_build_object(
        'id', director.id,
        'first_name', director.first_name,
        'last_name', director.last_name,
        'photo',
        (
            SELECT json_build_object(
                'id', f.id,
                'file_name', f.file_name,
                'mime_type', f.mime_type,
                'key', f.key,
                'url', f.url
            )
            FROM person_photos pp
            JOIN files f
                ON f.id = pp.file_id
            WHERE pp.person_id = director.id
              AND pp.is_primary = TRUE
            LIMIT 1
        )
    ) AS director,

    -- Actors
    COALESCE(
        (
            SELECT json_agg(
                json_build_object(
                    'id', actor.id,
                    'first_name', actor.first_name,
                    'last_name', actor.last_name,
                    'photo',
                    (
                        SELECT json_build_object(
                            'id', f.id,
                            'file_name', f.file_name,
                            'mime_type', f.mime_type,
                            'key', f.key,
                            'url', f.url
                        )
                        FROM person_photos pp
                        JOIN files f
                            ON f.id = pp.file_id
                        WHERE pp.person_id = actor.id
                          AND pp.is_primary = TRUE
                        LIMIT 1
                    )
                )
            )
            FROM movie_actors ma
            JOIN persons actor
                ON actor.id = ma.person_id
            WHERE ma.movie_id = m.id
        ),
        '[]'::json
    ) AS actors,

    -- Genres
    COALESCE(
        (
            SELECT json_agg(
                json_build_object(
                    'id', g.id,
                    'name', g.name
                )
                ORDER BY g.id
            )
            FROM movie_genres mg
            JOIN genres g
                ON g.id = mg.genre_id
            WHERE mg.movie_id = m.id
        ),
        '[]'::json
    ) AS genres

FROM movies m

JOIN persons director
    ON director.id = m.director_id

WHERE m.id = 1;