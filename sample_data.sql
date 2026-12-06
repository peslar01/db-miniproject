-- ==========================================
-- SQL DML Statements – Zimmerpflanzen-Pflege
-- ==========================================
-- Datumsangaben relativ zu CURRENT_DATE, damit die Ansicht
-- "überfällige Pflanzen" bei jedem Start sinnvolle Resultate zeigt.

-- Arten 
INSERT INTO art (name, lichtbedarf, giessintervall_tage) VALUES
('Monstera deliciosa',    'mittel', 7),
('Geigenfeige',           'viel',   7),
('Bogenhanf',             'wenig',  21),
('Glücksfeder',           'wenig',  14),
('Efeutute',              'mittel', 7),
('Korbmarante',           'mittel', 4),
('Aloe vera',             'viel',   21),
('Einblatt',              'wenig',  5),
('Gummibaum',             'mittel', 10),
('Säulenkaktus',          'viel',   28),
('Basilikum',             'viel',   2);

-- Räume 
INSERT INTO raum (name, lichtverhaeltnis) VALUES
('Wohnzimmer',     'viel'),
('Schlafzimmer',   'mittel'),
('Küche',          'viel'),
('Badezimmer',     'wenig'),
('Büro',           'mittel'),
('Flur',           'wenig'),
('Balkon',         'viel'),
('Gästezimmer',    'mittel'),
('Esszimmer',      'viel'),
('Arbeitszimmer',  'mittel');

-- Pflanzen (Entitätstyp, ohne FKs)
INSERT INTO pflanze (spitzname, kaufdatum) VALUES
('Monty',     '2024-03-15'),
('Fritz',     '2023-11-02'),
('Sansi',     '2022-06-20'),
('Zami',      '2025-01-10'),
('Rankie',    '2024-08-05'),
('Cala',      '2025-04-12'),
('Aloisia',   '2023-02-28'),
('Lilly',     '2024-12-01'),
('Gummi',     '2022-09-14'),
('Stachel',   '2021-05-30'),
('Basil',     '2026-05-03'),
('Monty Jr.', '2026-02-20');

-- Beziehungstyp ist_eine: Pflanze m – 1 Art (pflanze_id, art_id)
INSERT INTO ist_eine (pflanze_id, art_id) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4),
(5, 5),
(6, 6),
(7, 7),
(8, 8),
(9, 9),
(10, 10),
(11, 11),
(12, 1);

-- Beziehungstyp steht_in: Pflanze m – 1 Raum (pflanze_id, raum_id)
INSERT INTO steht_in (pflanze_id, raum_id) VALUES
(1, 1),
(2, 1),
(3, 2),
(4, 5),
(5, 10),
(6, 4),
(7, 3),
(8, 6),
(9, 9),
(10, 7),
(11, 3),
(12, 8);

-- Pflegeeinträge (ID-abhängig von Pflanze, PK = pflanze_id + datum + aktion)
INSERT INTO pflegeeintrag (datum, aktion, notiz, pflanze_id) VALUES
(CURRENT_DATE - 3,  'giessen',  NULL,                         1),
(CURRENT_DATE - 40, 'umtopfen', 'Grösserer Topf, neue Erde',  1),
(CURRENT_DATE - 12, 'giessen',  NULL,                         2),
(CURRENT_DATE - 30, 'düngen',   'Flüssigdünger halbe Dosis',  2),
(CURRENT_DATE - 10, 'giessen',  NULL,                         3),
(CURRENT_DATE - 20, 'giessen',  'Erde war sehr trocken',      4),
(CURRENT_DATE - 2,  'giessen',  NULL,                         5),
(CURRENT_DATE - 14, 'düngen',   NULL,                         5),
(CURRENT_DATE - 6,  'giessen',  'Blätter rollen sich ein',    6),
(CURRENT_DATE - 25, 'giessen',  NULL,                         7),
(CURRENT_DATE - 1,  'giessen',  NULL,                         8),
(CURRENT_DATE - 60, 'umtopfen', NULL,                         8),
(CURRENT_DATE - 8,  'giessen',  NULL,                         9),
(CURRENT_DATE - 15, 'giessen',  NULL,                         10),
(CURRENT_DATE - 1,  'giessen',  NULL,                         11),
(CURRENT_DATE - 3,  'giessen',  NULL,                         11),
(CURRENT_DATE - 9,  'giessen',  'Neben dem Fenster',          12),
(CURRENT_DATE - 9,  'düngen',   NULL,                         12),
(CURRENT_DATE - 90, 'umtopfen', 'Ableger in eigenen Topf',    12),
(CURRENT_DATE - 5,  'düngen',   NULL,                         6);
