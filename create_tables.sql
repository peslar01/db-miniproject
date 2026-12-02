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
DROP TABLE IF EXISTS students;  -- Beispieltabelle aus dem Template

-- ==========================================
-- CREATE Tables (in order of dependency)
-- ==========================================

-- Pflanzenart (z. B. Monstera deliciosa)
CREATE TABLE art (
    art_id              SERIAL PRIMARY KEY,
    name                VARCHAR(100) NOT NULL UNIQUE,
    lichtbedarf         VARCHAR(10)  NOT NULL
                        CHECK (lichtbedarf IN ('wenig', 'mittel', 'viel')),
    giessintervall_tage INTEGER      NOT NULL
                        CHECK (giessintervall_tage > 0)
);

-- Raum, in dem eine Pflanze steht
CREATE TABLE raum (
    raum_id          SERIAL PRIMARY KEY,
    name             VARCHAR(100) NOT NULL UNIQUE,
    lichtverhaeltnis VARCHAR(10)  NOT NULL
                     CHECK (lichtverhaeltnis IN ('wenig', 'mittel', 'viel'))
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
    pflanze_id INTEGER NOT NULL REFERENCES pflanze(pflanze_id) ON DELETE CASCADE
);
