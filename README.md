# Zimmerpflanzen-Pflege

- Lara Pestrin
- Kenan Smaili
- Livia Wülser

## Projektidee

Mit der App behalten wir den Überblick über unsere Zimmerpflanzen und ihre Pflege. Jede Pflanze hat eine Art (mit Lichtbedarf und Giessintervall) und steht in einem Raum. Pflegeaktionen wie Giessen, Düngen oder Umtopfen werden als Einträge erfasst. Die App zeigt auf einen Blick, welche Pflanzen gegossen werden müssen, weil ihr letztes Giessen länger her ist als das Giessintervall ihrer Art.

## ER Modell

Das Modell hat vier Entitätstypen und drei Beziehungstypen:

**Entitätstypen**

- **Art** (`art_id`, name, lichtbedarf, giessintervall_tage): Pflanzenart, zum Beispiel Monstera. Der Name ist UNIQUE, das Giessintervall muss grösser als 0 sein, der Lichtbedarf ist wenig, mittel oder viel.
- **Raum** (`raum_id`, name, lichtverhaeltnis): Raum, in dem Pflanzen stehen. Der Name ist UNIQUE, das Lichtverhältnis ist wenig, mittel oder viel.
- **Pflanze** (`pflanze_id`, spitzname, kaufdatum): eine konkrete Pflanze. Der Spitzname ist UNIQUE, das Kaufdatum ist optional.
- **Pflegeeintrag** (`eintrag_id`, datum, aktion, notiz): eine einzelne Pflegeaktion. Die Aktion ist giessen, düngen oder umtopfen, das Datum ist standardmässig das heutige.

**Beziehungstypen und Kardinalitäten**

- **Pflanze m – ist eine – 1 Art**: Jede Pflanze gehört zu genau einer Art, eine Art kann viele Pflanzen haben. Umsetzung: Fremdschlüssel `art_id` in `pflanze` (NOT NULL).
- **Pflanze m – steht in – 1 Raum**: Jede Pflanze steht in genau einem Raum, in einem Raum können mehrere Pflanzen stehen. Umsetzung: Fremdschlüssel `raum_id` in `pflanze` (NOT NULL).
- **Pflegeeintrag m – betrifft – 1 Pflanze**: Jeder Eintrag betrifft genau eine Pflanze, eine Pflanze kann viele Einträge haben. Umsetzung: Fremdschlüssel `pflanze_id` in `pflegeeintrag` (NOT NULL, `ON DELETE CASCADE`: wird eine Pflanze gelöscht, verschwinden auch ihre Einträge).

![ER-Design Mini Projekt](er-design.png "ER-Design Mini Projekt")

## Beschreibung der Streamlit-App

Die App besteht aus einer Seite mit drei Abschnitten. Sie nutzt die Streamlit-SQL-Verbindung `postgresql` aus `.streamlit/secrets.toml`.

### 1. Eingabeformular (was wird erfasst?)

- **Pflegeeintrag erfassen**: Auswahl der Pflanze, der Aktion (giessen, düngen, umtopfen), des Datums und einer optionalen Notiz. Der Eintrag wird in `pflegeeintrag` gespeichert.
- **Neue Pflanze anlegen**: Spitzname, Art, Raum und optionales Kaufdatum. Die Pflanze wird in `pflanze` gespeichert. Ein leerer oder schon vergebener Spitzname wird mit einer Fehlermeldung abgelehnt (UNIQUE-Constraint).

### 2. Datenanzeige (welche Abfrage wird angezeigt?)

- **Welche Pflanzen müssen gegossen werden?** Pro Pflanze wird mit `MAX(datum)` und `GROUP BY` das letzte Giessdatum ermittelt (JOIN über `pflanze`, `art`, `raum` und `pflegeeintrag`). Die Tage seit dem letzten Giessen werden mit dem Giessintervall der Art verglichen. Eine Pflanze gilt als überfällig, wenn sie noch nie gegossen wurde oder das Intervall überschritten ist.
- Mit einem Filter nach Raum und der Option «Nur überfällige» lässt sich die Tabelle eingrenzen. Eine Kennzahl zeigt die Anzahl überfälliger Pflanzen.
- Zusätzlich zeigt ein aufklappbarer Bereich die letzten 10 Pflegeeinträge.

## Ausführen der App

Voraussetzung: Ein PostgreSQL-Server läuft, und die Datenbank `miniproject` existiert. Die Zugangsdaten stehen in `.streamlit/secrets.toml`.

1. `pip install -r requirements.txt`
2. `python setup_db.py` (legt die Tabellen an und lädt die Beispieldaten aus `sample_data.sql`)
3. `streamlit run streamlit_app.py`

Hinweis: `python setup_db.py` löscht die vorhandenen Tabellen und baut sie neu auf. Alle Daten werden dabei auf den Stand von `sample_data.sql` zurückgesetzt.
