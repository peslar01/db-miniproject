-- ==========================================
-- SQL DML Statements – Zimmerpflanzen-Pflege
-- ==========================================
-- Datumsangaben relativ zu CURRENT_DATE, damit die Ansicht
-- "überfällige Pflanzen" bei jedem Start sinnvolle Resultate zeigt.

-- Arten (11)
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

-- Räume (10)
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

-- Pflanzen (12) – je mit Art (ist eine) und Raum (steht in)
INSERT INTO pflanze (spitzname, kaufdatum, art_id, raum_id) VALUES
('Monty',     '2024-03-15', 1, 1),
('Fritz',     '2023-11-02', 2, 1),
('Sansi',     '2022-06-20', 3, 2),
('Zami',      '2025-01-10', 4, 5),
('Rankie',    '2024-08-05', 5, 10),
('Cala',      '2025-04-12', 6, 4),
('Aloisia',   '2023-02-28', 7, 3),
('Lilly',     '2024-12-01', 8, 6),
('Gummi',     '2022-09-14', 9, 9),
('Stachel',   '2021-05-30', 10, 7),
('Basil',     '2026-05-03', 11, 3),
('Monty Jr.', '2026-02-20', 1, 8);

-- Pflegeeinträge (20) – je betrifft eine Pflanze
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
