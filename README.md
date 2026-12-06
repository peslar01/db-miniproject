# Zimmerpflanzen-Pflege

- Lara Pestrin
- Kenan Smaili
- Livia Wülser

## Projektidee

Mit der App behalten wir den Überblick über unsere Zimmerpflanzen und ihre Pflege. Jede Pflanze hat eine Art (mit Lichtbedarf und Giessintervall) und steht in einem Raum. Pflegeaktionen wie Giessen, Düngen oder Umtopfen werden als Einträge erfasst. Die App zeigt auf einen Blick, welche Pflanzen gegossen werden müssen, weil ihr letztes Giessen länger her ist als das Giessintervall ihrer Art.

## ER Modell

Das Modell hat vier Entitätstypen und zwei Beziehungstypen. Pflegeeintrag ist ID-abhängig von Pflanze. Die Notation folgt der Vorlesung (Rechteck = Entitätstyp, Rhombus = Beziehungstyp, Oval = Attribut, ID-Pfeil = ID-abhängiger Entitätstyp).

**Entitätstypen**

- **Art** (`art_id`, name, lichtbedarf, giessintervall_tage): Pflanzenart, zum Beispiel Monstera. Der Name ist UNIQUE, das Giessintervall muss grösser als 0 sein (CHECK). Der Lichtbedarf ist wenig, mittel oder viel (ENUM-Typ `licht`).
- **Raum** (`raum_id`, name, lichtverhaeltnis): Raum, in dem Pflanzen stehen. Der Name ist UNIQUE, das Lichtverhältnis ist ebenfalls vom ENUM-Typ `licht`.
- **Pflanze** (`pflanze_id`, spitzname, kaufdatum): eine konkrete Pflanze. Der Spitzname ist UNIQUE, das Kaufdatum ist optional.
- **Pflegeeintrag** (`pflanze_id`, `datum`, `aktion`, notiz): eine einzelne Pflegeaktion. Der Entitätstyp ist ID-abhängig von Pflanze: Ein Eintrag ohne Pflanze ist nicht bestimmt. Der Primärschlüssel besteht aus dem geerbten Fremdschlüssel `pflanze_id` und den Attributen `datum` und `aktion`. Damit kann dieselbe Aktion für dieselbe Pflanze am selben Tag nur einmal erfasst werden. Die Aktion ist giessen, düngen oder umtopfen (CHECK), das Datum ist standardmässig das heutige.

**Beziehungstypen und Kardinalitäten**

Jeder Beziehungstyp ergibt eine eigene Tabelle. Der Primärschlüssel ist jeweils `pflanze_id` (die m-Seite), damit eine Pflanze höchstens eine Art und höchstens einen Raum hat.

- **Pflanze m – ist eine – 1 Art**: Tabelle `ist_eine` (`pflanze_id`, art_id). Eine Pflanze gehört zu einer Art, eine Art kann viele Pflanzen haben.
- **Pflanze m – steht in – 1 Raum**: Tabelle `steht_in` (`pflanze_id`, raum_id). Eine Pflanze steht in einem Raum, in einem Raum können mehrere Pflanzen stehen.
- **ID-Abhängigkeit Pflegeeintrag – Pflanze**: Eine Pflanze kann viele Pflegeeinträge haben. Beim Löschen einer Pflanze werden auch ihre Einträge, Art- und Raumzuordnung gelöscht (`ON DELETE CASCADE`).

Alle Constraints sind benannt (`PK_…`, `FK_…`, `UK_…`, `CK_…`).

![ER-Design Mini Projekt](er-design.png "ER-Design Mini Projekt")

## Beschreibung der Streamlit-App

Die App besteht aus einer Seite mit vier Abschnitten. Sie nutzt die Streamlit-SQL-Verbindung `postgresql` aus `.streamlit/secrets.toml`.

### 1. Eingabeformular (was wird erfasst?)

- **Pflegeeintrag erfassen**: Auswahl der Pflanze, der Aktion (giessen, düngen, umtopfen), des Datums und einer optionalen Notiz. Der Eintrag wird in `pflegeeintrag` gespeichert. Ein Datum in der Zukunft ist nicht wählbar, ein schon vorhandener Eintrag (gleiche Pflanze, Aktion und Datum) wird mit einer Fehlermeldung abgelehnt.
- **Neue Pflanze anlegen**: Spitzname, Art, Raum und optionales Kaufdatum. Die Pflanze wird zusammen mit ihrer Art- und Raumzuordnung in einer Transaktion in `pflanze`, `ist_eine` und `steht_in` gespeichert. Ein leerer oder schon vergebener Spitzname wird mit einer Fehlermeldung abgelehnt (UNIQUE-Constraint).

### 2. Datenanzeige (welche Abfrage wird angezeigt?)

- **Welche Pflanzen müssen gegossen werden?** Pro Pflanze wird mit `MAX(datum)` und `GROUP BY` das letzte Giessdatum ermittelt (JOIN über `pflanze`, `ist_eine`, `art`, `steht_in`, `raum` und `pflegeeintrag`). Die Tage seit dem letzten Giessen werden mit dem Giessintervall der Art verglichen. Eine Pflanze gilt als überfällig, wenn sie noch nie gegossen wurde oder das Intervall überschritten ist.
- Mit einem Filter nach Raum und der Option «Nur überfällige» lässt sich die Tabelle eingrenzen. Eine Kennzahl zeigt die Anzahl überfälliger Pflanzen.
- **Steht jede Pflanze am richtigen Ort?** Über beide Beziehungen (Pflanze → Art und Pflanze → Raum) wird der Lichtbedarf der Art mit dem Lichtverhältnis des Raums verglichen. Angezeigt werden alle Pflanzen mit abweichendem Licht, bewertet als «zu dunkel» oder «heller als nötig». Weil `licht` ein ENUM ist, lassen sich die Stufen direkt mit `<` vergleichen. Eine Kennzahl zeigt die Anzahl Pflanzen mit zu wenig Licht.
- Zusätzlich zeigt ein aufklappbarer Bereich die letzten 10 Pflegeeinträge.

## Ausführen der App

Voraussetzung: Ein PostgreSQL-Server läuft, und die Datenbank `miniproject` existiert. Die Zugangsdaten stehen in `.streamlit/secrets.toml`.

1. `pip install -r requirements.txt`
2. `python setup_db.py` (legt die Tabellen an und lädt die Beispieldaten aus `sample_data.sql`)
3. `streamlit run streamlit_app.py`

Hinweis: `python setup_db.py` löscht die vorhandenen Tabellen und baut sie neu auf. Alle Daten werden dabei auf den Stand von `sample_data.sql` zurückgesetzt.
