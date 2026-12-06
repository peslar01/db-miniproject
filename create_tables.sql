-- ==========================================
-- SQL DDL Statements – Zimmerpflanzen-Pflege
-- ==========================================
-- ==========================================
-- RESET (Drop tables in reverse order of dependency)
-- ==========================================
DROP TABLE IF EXISTS pflegeeintrag;
DROP TABLE IF EXISTS steht_in;
DROP TABLE IF EXISTS ist_eine;
DROP TABLE IF EXISTS pflanze;
DROP TABLE IF EXISTS raum;
DROP TABLE IF EXISTS art;
DROP TYPE  IF EXISTS licht;
DROP TABLE IF EXISTS students;  -- Beispieltabelle aus dem Template

-- ==========================================
-- CREATE Types
-- ==========================================

-- Lichtstufe für Art (Bedarf) und Raum (Verhältnis). Reihenfolge gilt beim Vergleich: wenig < mittel < viel.
CREATE TYPE licht AS ENUM ('wenig', 'mittel', 'viel');

-- ==========================================
-- CREATE Tables
-- ==========================================

-- Entitätstyp Art (unabhängig)
CREATE TABLE art (
    art_id              SERIAL,
    name                VARCHAR(100) NOT NULL,
    lichtbedarf         licht        NOT NULL,
    giessintervall_tage INTEGER      NOT NULL,
    CONSTRAINT PK_art PRIMARY KEY (art_id),
    CONSTRAINT UK_art_name UNIQUE (name),
    CONSTRAINT CK_art_intervall CHECK (giessintervall_tage > 0)
);

-- Entitätstyp Raum (unabhängig)
CREATE TABLE raum (
    raum_id          SERIAL,
    name             VARCHAR(100) NOT NULL,
    lichtverhaeltnis licht        NOT NULL,
    CONSTRAINT PK_raum PRIMARY KEY (raum_id),
    CONSTRAINT UK_raum_name UNIQUE (name)
);

-- Entitätstyp Pflanze (unabhängig): enthält keine FKs mehr
CREATE TABLE pflanze (
    pflanze_id SERIAL,
    spitzname  VARCHAR(100) NOT NULL,
    kaufdatum  DATE,
    CONSTRAINT PK_pflanze PRIMARY KEY (pflanze_id),
    CONSTRAINT UK_pflanze_spitzname UNIQUE (spitzname)
);

-- Beziehungstyp ist_eine: Pflanze m – 1 Art
-- Eine Pflanze ist höchstens 1 Art -> PK auf pflanze_id (FK der m-Seite, Lektion 4 Folie 38).
-- Wäre der PK (pflanze_id, art_id), könnte eine Pflanze mehrere Arten haben (m:m).
CREATE TABLE ist_eine (
    pflanze_id INTEGER NOT NULL,
    art_id     INTEGER NOT NULL,
    CONSTRAINT PK_ist_eine PRIMARY KEY (pflanze_id),
    CONSTRAINT FK_ist_eine_pflanze FOREIGN KEY (pflanze_id)
        REFERENCES pflanze (pflanze_id) ON DELETE CASCADE,
    CONSTRAINT FK_ist_eine_art FOREIGN KEY (art_id)
        REFERENCES art (art_id)
);

-- Beziehungstyp steht_in: Pflanze m – 1 Raum
-- Eine Pflanze steht in höchstens 1 Raum -> PK auf pflanze_id.
CREATE TABLE steht_in (
    pflanze_id INTEGER NOT NULL,
    raum_id    INTEGER NOT NULL,
    CONSTRAINT PK_steht_in PRIMARY KEY (pflanze_id),
    CONSTRAINT FK_steht_in_pflanze FOREIGN KEY (pflanze_id)
        REFERENCES pflanze (pflanze_id) ON DELETE CASCADE,
    CONSTRAINT FK_steht_in_raum FOREIGN KEY (raum_id)
        REFERENCES raum (raum_id)
);

-- Entitätstyp Pflegeeintrag (ID-abhängig von Pflanze)
-- PK = geerbter FK pflanze_id + identifizierende Attribute datum, aktion.
-- Der PK verhindert zugleich doppelte Einträge (vorher UNIQUE pflegeeintrag_einmalig).
CREATE TABLE pflegeeintrag (
    pflanze_id INTEGER     NOT NULL,
    datum      DATE        NOT NULL DEFAULT CURRENT_DATE,
    aktion     VARCHAR(20) NOT NULL,
    notiz      TEXT,
    CONSTRAINT PK_pflegeeintrag PRIMARY KEY (pflanze_id, datum, aktion),
    CONSTRAINT FK_pflegeeintrag_pflanze FOREIGN KEY (pflanze_id)
        REFERENCES pflanze (pflanze_id) ON DELETE CASCADE,
    CONSTRAINT CK_pflegeeintrag_aktion CHECK (aktion IN ('giessen', 'düngen', 'umtopfen'))
);
