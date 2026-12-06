import datetime

import streamlit as st
from sqlalchemy import text
from sqlalchemy.exc import IntegrityError

AKTIONEN = ["giessen", "düngen", "umtopfen"]


def show_flash_message():
    """Zeigt die Erfolgsmeldung vom vorherigen Durchlauf (st.rerun() würde sie sonst verwerfen)."""
    if "success_message" in st.session_state:
        st.success(st.session_state.pop("success_message"))


def section_ueberfaellig(conn):
    st.header("Welche Pflanzen müssen gegossen werden?")

    raeume = conn.query("SELECT raum_id, name FROM raum ORDER BY name;", ttl=0)
    raum_optionen = {"Alle Räume": None}
    raum_optionen.update({row.name: int(row.raum_id) for row in raeume.itertuples()})

    col1, col2 = st.columns([2, 1])
    raum_name = col1.selectbox("Raum", list(raum_optionen.keys()))
    nur_ueberfaellig = col2.checkbox("Nur überfällige", value=True)

    # Pro Pflanze das letzte Giessdatum (MAX + GROUP BY), verglichen mit dem Giessintervall der Art.
    query = """
        SELECT p.spitzname                      AS pflanze,
               a.name                           AS art,
               r.name                           AS raum,
               a.giessintervall_tage            AS intervall_tage,
               MAX(e.datum)                     AS zuletzt_gegossen,
               CURRENT_DATE - MAX(e.datum)      AS tage_seit_giessen
        FROM pflanze p
        JOIN ist_eine ie ON ie.pflanze_id = p.pflanze_id
        JOIN art      a  ON a.art_id      = ie.art_id
        JOIN steht_in si ON si.pflanze_id = p.pflanze_id
        JOIN raum     r  ON r.raum_id     = si.raum_id
        LEFT JOIN pflegeeintrag e
               ON e.pflanze_id = p.pflanze_id AND e.aktion = 'giessen'
        WHERE (CAST(:raum_id AS INTEGER) IS NULL OR r.raum_id = CAST(:raum_id AS INTEGER))
        GROUP BY p.pflanze_id, p.spitzname, a.name, r.name, a.giessintervall_tage
        ORDER BY tage_seit_giessen DESC NULLS FIRST;
    """
    df = conn.query(query, params={"raum_id": raum_optionen[raum_name]}, ttl=0)

    # "Überfällig" = noch nie gegossen oder Intervall überschritten
    df["tage_ueberfaellig"] = df["tage_seit_giessen"] - df["intervall_tage"]
    ueberfaellig = df["tage_seit_giessen"].isna() | (df["tage_ueberfaellig"] > 0)

    st.metric("Überfällige Pflanzen", int(ueberfaellig.sum()), help=f"von {len(df)} Pflanzen im Filter")
    st.dataframe(df[ueberfaellig] if nur_ueberfaellig else df, hide_index=True, width="stretch")


def section_standort(conn):
    st.header("Steht jede Pflanze am richtigen Ort?")

    # Lichtbedarf der Art (über Beziehungstabelle ist_eine) mit dem Lichtverhältnis des Raums (über steht_in) vergleichen.
    # licht ist ein ENUM (wenig < mittel < viel), deshalb funktionieren < und <> direkt.
    df = conn.query(
        """
        SELECT p.spitzname        AS pflanze,
               a.name             AS art,
               a.lichtbedarf,
               r.name             AS raum,
               r.lichtverhaeltnis,
               CASE WHEN r.lichtverhaeltnis < a.lichtbedarf
                    THEN 'zu dunkel' ELSE 'heller als nötig' END AS bewertung
        FROM pflanze p
        JOIN ist_eine ie ON ie.pflanze_id = p.pflanze_id
        JOIN art      a  ON a.art_id      = ie.art_id
        JOIN steht_in si ON si.pflanze_id = p.pflanze_id
        JOIN raum     r  ON r.raum_id     = si.raum_id
        WHERE r.lichtverhaeltnis <> a.lichtbedarf
        ORDER BY r.lichtverhaeltnis < a.lichtbedarf DESC, p.spitzname;
        """,
        ttl=0,
    )

    if df.empty:
        st.success("Alle Pflanzen stehen in einem Raum, dessen Licht zu ihrer Art passt.")
        return

    zu_dunkel = int((df["bewertung"] == "zu dunkel").sum())
    st.metric("Pflanzen mit zu wenig Licht", zu_dunkel, help=f"{len(df)} Pflanzen mit abweichendem Licht")
    st.dataframe(df, hide_index=True, width="stretch")


def section_pflegeeintrag(conn):
    st.header("Pflegeeintrag erfassen")

    pflanzen = conn.query(
        """
        SELECT p.pflanze_id, p.spitzname, a.name AS art
        FROM pflanze p
        JOIN ist_eine ie ON ie.pflanze_id = p.pflanze_id
        JOIN art      a  ON a.art_id      = ie.art_id
        ORDER BY p.spitzname;
        """,
        ttl=0,
    )
    if pflanzen.empty:
        st.info("Es gibt noch keine Pflanzen. Lege zuerst unten eine Pflanze an.")
        return

    optionen = {int(r.pflanze_id): f"{r.spitzname} ({r.art})" for r in pflanzen.itertuples()}

    with st.form("pflegeeintrag_form", clear_on_submit=True):
        pflanze_id = st.selectbox("Pflanze", list(optionen.keys()), format_func=optionen.get)
        aktion = st.selectbox("Aktion", AKTIONEN)
        datum = st.date_input("Datum", value=datetime.date.today(), max_value=datetime.date.today())
        notiz = st.text_area("Notiz (optional)")

        if st.form_submit_button("Eintrag speichern"):
            try:
                with conn.session as s:
                    s.execute(
                        text("""
                            INSERT INTO pflegeeintrag (datum, aktion, notiz, pflanze_id)
                            VALUES (:datum, :aktion, :notiz, :pflanze_id)
                        """),
                        {"datum": datum, "aktion": aktion, "notiz": notiz.strip() or None, "pflanze_id": pflanze_id},
                    )
                    s.commit()
            except IntegrityError:
                # Primärschlüssel (pflanze_id, datum, aktion) verletzt
                st.error(f"Für {optionen[pflanze_id]} ist «{aktion}» am {datum:%d.%m.%Y} schon erfasst.")
            except Exception as e:
                st.error(f"Fehler beim Speichern: {e}")
            else:
                st.session_state["success_message"] = f"{aktion.capitalize()} für {optionen[pflanze_id]} am {datum:%d.%m.%Y} gespeichert."
                st.rerun()

    with st.expander("Letzte Pflegeeinträge"):
        letzte = conn.query(
            """
            SELECT e.datum, p.spitzname AS pflanze, e.aktion, e.notiz
            FROM pflegeeintrag e JOIN pflanze p ON p.pflanze_id = e.pflanze_id
            ORDER BY e.datum DESC, p.spitzname, e.aktion
            LIMIT 10;
            """,
            ttl=0,
        )
        st.dataframe(letzte, hide_index=True, width="stretch")


def section_neue_pflanze(conn):
    st.header("Neue Pflanze anlegen")

    arten = conn.query("SELECT art_id, name FROM art ORDER BY name;", ttl=0)
    raeume = conn.query("SELECT raum_id, name FROM raum ORDER BY name;", ttl=0)
    if arten.empty or raeume.empty:
        st.info("Für eine neue Pflanze braucht es mindestens eine Art und einen Raum.")
        return

    art_optionen = {int(r.art_id): r.name for r in arten.itertuples()}
    raum_optionen = {int(r.raum_id): r.name for r in raeume.itertuples()}

    with st.form("pflanze_form", clear_on_submit=True):
        spitzname = st.text_input("Spitzname")
        art_id = st.selectbox("Art", list(art_optionen.keys()), format_func=art_optionen.get)
        raum_id = st.selectbox("Raum", list(raum_optionen.keys()), format_func=raum_optionen.get)
        kaufdatum = st.date_input("Kaufdatum (optional)", value=None, max_value=datetime.date.today())

        if st.form_submit_button("Pflanze anlegen"):
            spitzname = spitzname.strip()
            if not spitzname:
                st.error("Bitte einen Spitznamen eingeben.")
                return
            try:
                # Pflanze + ihre Beziehungen zu Art und Raum in einer Transaktion:
                # schlägt ein INSERT fehl, wird nichts gespeichert.
                with conn.session as s:
                    pflanze_id = s.execute(
                        text("""
                            INSERT INTO pflanze (spitzname, kaufdatum)
                            VALUES (:spitzname, :kaufdatum)
                            RETURNING pflanze_id
                        """),
                        {"spitzname": spitzname, "kaufdatum": kaufdatum},
                    ).scalar_one()
                    s.execute(
                        text("INSERT INTO ist_eine (pflanze_id, art_id) VALUES (:pflanze_id, :art_id)"),
                        {"pflanze_id": pflanze_id, "art_id": art_id},
                    )
                    s.execute(
                        text("INSERT INTO steht_in (pflanze_id, raum_id) VALUES (:pflanze_id, :raum_id)"),
                        {"pflanze_id": pflanze_id, "raum_id": raum_id},
                    )
                    s.commit()
            except IntegrityError:
                # UNIQUE auf spitzname verletzt
                st.error(f"Eine Pflanze mit dem Spitznamen «{spitzname}» gibt es schon.")
            except Exception as e:
                st.error(f"Fehler beim Speichern: {e}")
            else:
                st.session_state["success_message"] = f"Pflanze «{spitzname}» angelegt."
                st.rerun()


def main():
    st.set_page_config(page_title="Zimmerpflanzen-Pflege", page_icon="🪴")
    st.title("🪴 Zimmerpflanzen-Pflege")

    conn = st.connection("postgresql", type="sql")

    show_flash_message()
    section_ueberfaellig(conn)
    section_standort(conn)
    section_pflegeeintrag(conn)
    section_neue_pflanze(conn)


if __name__ == "__main__":
    main()
