-- =========================================================
-- ENUM TYPES
-- =========================================================

CREATE TYPE person_gender AS ENUM (
    'male',
    'female'
);

CREATE TYPE character_role AS ENUM (
    'leading',
    'supporting',
    'background'
);


-- =========================================================
-- FILES
-- =========================================================

CREATE TABLE files (
    id BIGSERIAL PRIMARY KEY,
    file_name VARCHAR(255) NOT NULL,
    mime_type VARCHAR(100) NOT NULL,
    key VARCHAR(1024) NOT NULL UNIQUE,
    url TEXT NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


-- =========================================================
-- COUNTRIES
-- =========================================================

CREATE TABLE countries (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


-- =========================================================
-- USERS
-- =========================================================

CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    avatar_file_id BIGINT UNIQUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_users_avatar
        FOREIGN KEY (avatar_file_id)
        REFERENCES files(id)
);


-- =========================================================
-- PERSONS
-- =========================================================

CREATE TABLE persons (
    id BIGSERIAL PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    biography TEXT,
    date_of_birth DATE,
    gender person_gender,
    country_id BIGINT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_persons_country
        FOREIGN KEY (country_id)
        REFERENCES countries(id)
);


-- =========================================================
-- MOVIES
-- =========================================================

CREATE TABLE movies (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    budget NUMERIC(15, 2) NOT NULL,
    release_date DATE NOT NULL,
    duration_minutes SMALLINT NOT NULL,
    director_id BIGINT NOT NULL,
    country_id BIGINT NOT NULL,
    poster_file_id BIGINT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_movies_director
        FOREIGN KEY (director_id)
        REFERENCES persons(id),

    CONSTRAINT fk_movies_country
        FOREIGN KEY (country_id)
        REFERENCES countries(id),

    CONSTRAINT fk_movies_poster
        FOREIGN KEY (poster_file_id)
        REFERENCES files(id),

    CONSTRAINT chk_movies_budget
        CHECK (budget >= 0),

    CONSTRAINT chk_movies_duration
        CHECK (duration_minutes > 0)
);


-- =========================================================
-- GENRES
-- =========================================================

CREATE TABLE genres (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


-- =========================================================
-- MOVIE_GENRES
-- =========================================================

CREATE TABLE movie_genres (
    movie_id BIGINT NOT NULL,
    genre_id BIGINT NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    PRIMARY KEY (movie_id, genre_id),

    CONSTRAINT fk_movie_genres_movie
        FOREIGN KEY (movie_id)
        REFERENCES movies(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_movie_genres_genre
        FOREIGN KEY (genre_id)
        REFERENCES genres(id)
        ON DELETE CASCADE
);


-- =========================================================
-- CHARACTERS
-- =========================================================

CREATE TABLE characters (
    id BIGSERIAL PRIMARY KEY,
    movie_id BIGINT NOT NULL,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    role character_role NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_characters_movie
        FOREIGN KEY (movie_id)
        REFERENCES movies(id)
        ON DELETE CASCADE,

    CONSTRAINT uq_characters_id_movie
        UNIQUE (id, movie_id)
);


-- =========================================================
-- PERSON_PHOTOS
-- =========================================================

CREATE TABLE person_photos (
    person_id BIGINT NOT NULL,
    file_id BIGINT NOT NULL,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    PRIMARY KEY (person_id, file_id),

    CONSTRAINT fk_person_photos_person
        FOREIGN KEY (person_id)
        REFERENCES persons(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_person_photos_file
        FOREIGN KEY (file_id)
        REFERENCES files(id)
        ON DELETE CASCADE
);


CREATE UNIQUE INDEX unique_primary_person_photo
ON person_photos (person_id)
WHERE is_primary = TRUE;


-- =========================================================
-- MOVIE_ACTORS
-- =========================================================

CREATE TABLE movie_actors (
    id BIGSERIAL PRIMARY KEY,
    movie_id BIGINT NOT NULL,
    person_id BIGINT,
    character_id BIGINT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_movie_actors_movie
        FOREIGN KEY (movie_id)
        REFERENCES movies(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_movie_actors_person
        FOREIGN KEY (person_id)
        REFERENCES persons(id)
        ON DELETE SET NULL,

    CONSTRAINT fk_movie_actors_character
        FOREIGN KEY (character_id, movie_id)
        REFERENCES characters(id, movie_id)
        ON DELETE CASCADE,

    CONSTRAINT chk_movie_actors_participant
        CHECK (
            person_id IS NOT NULL
            OR character_id IS NOT NULL
        )
);


-- =========================================================
-- USER_FAVORITE_MOVIES
-- =========================================================

CREATE TABLE user_favorite_movies (
    user_id BIGINT NOT NULL,
    movie_id BIGINT NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    PRIMARY KEY (user_id, movie_id),

    CONSTRAINT fk_user_favorite_movies_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_user_favorite_movies_movie
        FOREIGN KEY (movie_id)
        REFERENCES movies(id)
        ON DELETE CASCADE
);
