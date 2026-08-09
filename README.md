# Movie Database

## Description

Database for storing information about movies, persons, characters,
genres, actors, files, photos and users' favorite movies.

## Project Structure

- `schema.sql` — DDL instructions for creating the database structure.
- `1_actors_total_movies_budget.sql` — actors and total movie budgets.
- `2_movies_last_5_years_actors_count.sql` — movies from the last 5 years and actor counts.
- `3_users_favorite_movies.sql` — users and their favorite movie IDs.
- `4_directors_average_budget.sql` — directors and average movie budgets.
- `5_movies_filtered_with_json.sql` — filtered movies with poster and director JSON data.
- `6_movie_details.sql` — detailed information about movie with ID 1.

## ER Diagram

```mermaid
erDiagram

    USERS {
        BIGSERIAL id PK
        VARCHAR username UK
        VARCHAR first_name
        VARCHAR last_name
        VARCHAR email UK
        VARCHAR password
        BIGINT avatar_file_id FK
        TIMESTAMPTZ created_at
        TIMESTAMPTZ updated_at
    }

    FILES {
        BIGSERIAL id PK
        VARCHAR file_name
        VARCHAR mime_type
        VARCHAR key UK
        TEXT url
        TIMESTAMPTZ created_at
        TIMESTAMPTZ updated_at
    }

    COUNTRIES {
        BIGSERIAL id PK
        VARCHAR name UK
        TIMESTAMPTZ created_at
        TIMESTAMPTZ updated_at
    }

    PERSONS {
        BIGSERIAL id PK
        VARCHAR first_name
        VARCHAR last_name
        TEXT biography
        DATE date_of_birth
        person_gender gender
        BIGINT country_id FK
        TIMESTAMPTZ created_at
        TIMESTAMPTZ updated_at
    }

    MOVIES {
        BIGSERIAL id PK
        VARCHAR title
        TEXT description
        NUMERIC budget
        DATE release_date
        SMALLINT duration_minutes
        BIGINT director_id FK
        BIGINT country_id FK
        BIGINT poster_file_id FK
        TIMESTAMPTZ created_at
        TIMESTAMPTZ updated_at
    }

    GENRES {
        BIGSERIAL id PK
        VARCHAR name UK
        TIMESTAMPTZ created_at
        TIMESTAMPTZ updated_at
    }

    MOVIE_GENRES {
        BIGINT movie_id PK,FK
        BIGINT genre_id PK,FK
        TIMESTAMPTZ created_at
        TIMESTAMPTZ updated_at
    }

    CHARACTERS {
        BIGSERIAL id PK
        BIGINT movie_id FK
        VARCHAR name
        TEXT description
        character_role role
        TIMESTAMPTZ created_at
        TIMESTAMPTZ updated_at
    }

    PERSON_PHOTOS {
        BIGINT person_id PK,FK
        BIGINT file_id PK,FK
        BOOLEAN is_primary
        TIMESTAMPTZ created_at
        TIMESTAMPTZ updated_at
    }

    MOVIE_ACTORS {
        BIGSERIAL id PK
        BIGINT movie_id FK
        BIGINT person_id FK
        BIGINT character_id FK
        TIMESTAMPTZ created_at
        TIMESTAMPTZ updated_at
    }

    USER_FAVORITE_MOVIES {
        BIGINT user_id PK,FK
        BIGINT movie_id PK,FK
        TIMESTAMPTZ created_at
        TIMESTAMPTZ updated_at
    }

    FILES o|--o| USERS : avatar
    COUNTRIES o|--o{ PERSONS : origin
    COUNTRIES ||--o{ MOVIES : country
    PERSONS ||--o{ MOVIES : director
    FILES o|--o{ MOVIES : poster

    MOVIES ||--o{ CHARACTERS : contains
    MOVIES ||--o{ MOVIE_GENRES : has
    GENRES ||--o{ MOVIE_GENRES : includes

    PERSONS ||--o{ PERSON_PHOTOS : has
    FILES ||--o{ PERSON_PHOTOS : stores

    MOVIES ||--o{ MOVIE_ACTORS : cast
    PERSONS o|--o{ MOVIE_ACTORS : acts
    CHARACTERS o|--o{ MOVIE_ACTORS : plays

    USERS ||--o{ USER_FAVORITE_MOVIES : favorites
    MOVIES ||--o{ USER_FAVORITE_MOVIES : selected

```
