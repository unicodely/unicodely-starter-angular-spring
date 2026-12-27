-- First migration. Every schema change goes into a new file: V2__<what>.sql, V3__..., never edit an applied one.
CREATE TABLE app_info (
    key   VARCHAR(50) PRIMARY KEY,
    value TEXT NOT NULL
);
