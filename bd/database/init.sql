-- Table Emotion
CREATE TABLE emotion (
    id_emotion  SERIAL PRIMARY KEY,
    nom         VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    valence     NUMERIC(4,3) NOT NULL CHECK (valence    BETWEEN -1 AND 1),
    activation  NUMERIC(4,3) NOT NULL CHECK (activation BETWEEN -1 AND 1)
);
 
-- =========================================================
-- Table Contenu (supertype)
-- Spécialisation exclusive (X) : un contenu est soit une
-- musique, soit une citation, soit une image.
-- La colonne type_contenu + les clés étrangères composites
-- des sous-tables garantissent cette exclusivité.
-- =========================================================
CREATE TABLE contenu (
    id_contenu       SERIAL PRIMARY KEY,
    type_contenu     VARCHAR(10) NOT NULL
                     CHECK (type_contenu IN ('musique', 'citation', 'image')),
    titre            VARCHAR(255) NOT NULL,
    description      TEXT,
    valence_cible    NUMERIC(4,3) NOT NULL CHECK (valence_cible    BETWEEN -1 AND 1),
    activation_cible NUMERIC(4,3) NOT NULL CHECK (activation_cible BETWEEN -1 AND 1),
    UNIQUE (id_contenu, type_contenu)
);
 
-- =========================================================
-- Sous-types
-- =========================================================
CREATE TABLE musiques (
    id_contenu   INTEGER PRIMARY KEY,
    type_contenu VARCHAR(10) NOT NULL DEFAULT 'musique' CHECK (type_contenu = 'musique'),
    url_audio    TEXT NOT NULL,
    artiste      VARCHAR(255),
    FOREIGN KEY (id_contenu, type_contenu)
        REFERENCES contenu (id_contenu, type_contenu) ON DELETE CASCADE
);
 
CREATE TABLE citations (
    id_contenu   INTEGER PRIMARY KEY,
    type_contenu VARCHAR(10) NOT NULL DEFAULT 'citation' CHECK (type_contenu = 'citation'),
    texte        TEXT NOT NULL,
    auteur       VARCHAR(255),
    FOREIGN KEY (id_contenu, type_contenu)
        REFERENCES contenu (id_contenu, type_contenu) ON DELETE CASCADE
);
 
CREATE TABLE images (
    id_contenu   INTEGER PRIMARY KEY,
    type_contenu VARCHAR(10) NOT NULL DEFAULT 'image' CHECK (type_contenu = 'image'),
    url_image    TEXT NOT NULL,
    FOREIGN KEY (id_contenu, type_contenu)
        REFERENCES contenu (id_contenu, type_contenu) ON DELETE CASCADE
);

CREATE TABLE feedback (
    id_feedback   SERIAL PRIMARY KEY,
    id_contenu    INTEGER NOT NULL REFERENCES contenu(id_contenu) ON DELETE CASCADE,
    id_emotion    INTEGER REFERENCES emotion(id_emotion) ON DELETE SET NULL,
    est_utile     BOOLEAN NOT NULL,
    date_creation TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE preferences (
    id_preference      SERIAL PRIMARY KEY,
    code_utilisateur   VARCHAR(100) NOT NULL UNIQUE DEFAULT 'default',
    types_favoris      TEXT[] NOT NULL DEFAULT ARRAY['musique', 'citation', 'image'],
    types_exclus       TEXT[] NOT NULL DEFAULT ARRAY[]::TEXT[],
    eviter_repetitions BOOLEAN NOT NULL DEFAULT TRUE,
    date_maj           TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO preferences (code_utilisateur)
VALUES ('default')
ON CONFLICT (code_utilisateur) DO NOTHING;
 
