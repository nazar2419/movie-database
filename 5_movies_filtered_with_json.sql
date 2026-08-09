SELECT
    m.id,
    m.title,
    m.release_date,
    m.duration_minutes AS duration,
    m.description,

    json_build_object(
        'id', poster.id,
        'file_name', poster.file_name,
        'mime_type', poster.mime_type,
        'key', poster.key,
        'url', poster.url
    ) AS poster,

    json_build_object(
        'id', director.id,
        'first_name', director.first_name,
        'last_name', director.last_name
    ) AS director

FROM movies m

JOIN persons director
    ON director.id = m.director_id

LEFT JOIN files poster
    ON poster.id = m.poster_file_id

WHERE m.country_id = 1
  AND m.release_date >= '2022-01-01'
  AND m.duration_minutes > 135
  AND EXISTS (
      SELECT 1
      FROM movie_genres mg
      JOIN genres g
          ON g.id = mg.genre_id
      WHERE mg.movie_id = m.id
        AND g.name IN ('Action', 'Drama')
  )

ORDER BY m.release_date;