-- ==========================================
-- SQL DDL Statements – Zimmerpflanzen-Pflege
-- ==========================================

-- ==========================================
-- RESET (Drop tables in reverse order of dependency)
-- ==========================================
DROP TABLE IF EXISTS pflegeeintrag;
DROP TABLE IF EXISTS pflanze;
DROP TABLE IF EXISTS raum;
DROP TABLE IF EXISTS art;
DROP TYPE  IF EXISTS licht;
DROP TABLE IF EXISTS students;  -- Beispieltabelle aus dem Template

-- ==========================================
-- CREATE Types
-- ==========================================

-- Lichtstufe für Art (Bedarf) und Raum (Verhältnis). Als ENUM nur einmal definiert
-- statt zweimal als CHECK. Die Reihenfolge gilt auch beim Vergleich: wenig < mittel < viel.
CREATE TYPE licht AS ENUM ('wenig', 'mittel', 'viel');

-- ==========================================
-- CREATE Tables (in order of dependency)
-- ==========================================

-- Pflanzenart (z. B. Monstera deliciosa)
CREATE TABLE art (
    art_id              SERIAL PRIMARY KEY,
    name                VARCHAR(100) NOT NULL UNIQUE,
    lichtbedarf         licht        NOT NULL,
    giessintervall_tage INTEGER      NOT NULL
                        CHECK (giessintervall_tage > 0)
);

-- Raum, in dem eine Pflanze steht
CREATE TABLE raum (
    raum_id          SERIAL PRIMARY KEY,
    name             VARCHAR(100) NOT NULL UNIQUE,
    lichtverhaeltnis licht        NOT NULL
);

-- Konkrete Pflanze: Pflanze m – ist eine – 1 Art, Pflanze m – steht in – 1 Raum
CREATE TABLE pflanze (
    pflanze_id SERIAL PRIMARY KEY,
    spitzname  VARCHAR(100) NOT NULL UNIQUE,
    kaufdatum  DATE,
    art_id     INTEGER NOT NULL REFERENCES art(art_id),
    raum_id    INTEGER NOT NULL REFERENCES raum(raum_id)
);

-- Pflegeeintrag: Pflegeeintrag m – betrifft – 1 Pflanze
CREATE TABLE pflegeeintrag (
    eintrag_id SERIAL PRIMARY KEY,
    datum      DATE        NOT NULL DEFAULT CURRENT_DATE,
    aktion     VARCHAR(20) NOT NULL
               CHECK (aktion IN ('giessen', 'düngen', 'umtopfen')),
    notiz      TEXT,
    pflanze_id INTEGER NOT NULL REFERENCES pflanze(pflanze_id) ON DELETE CASCADE,
    -- Dieselbe Aktion für dieselbe Pflanze am selben Tag nur einmal (z. B. kein Doppelklick-Eintrag)
    CONSTRAINT pflegeeintrag_einmalig UNIQUE (pflanze_id, datum, aktion)
);
