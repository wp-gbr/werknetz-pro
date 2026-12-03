# werknetz-pro

Discourse-Plugin für **Werknetz Pro** (werknetz-handwerk.de) – ein Projekt der W&P GbR.

## Was es macht

1. **Speichern im Konto** – Pro-Daten (Firmenprofil, Logo, Kunden, Angebote, Rechnungen, Termine …) werden auf dem Server gespeichert und sind auf jedem Gerät da. Das Theme synchronisiert alle `wn-pro-*`-Daten automatisch.
2. **Pro-Sperre auf dem Server** – nur Admins, Moderatoren und Mitglieder der Gruppe `werknetz_pro` kommen an die gespeicherten Daten.
3. **Kündigungsbutton (§ 312k BGB) und Widerrufsbutton (§ 356a BGB)** – Formular auch ohne Anmeldung, sofortige Eingangsbestätigung per E-Mail (Inhalt, Datum, Uhrzeit) und Kopie an den Betreiber.

## Schnittstellen

| Methode | Pfad | Zweck |
| --- | --- | --- |
| GET | `/werknetz-pro/sync` | alle gespeicherten Pro-Daten des Nutzers (nur Pro) |
| PUT | `/werknetz-pro/sync` | Daten speichern/löschen: `{"entries": {"wn-pro-…": "…"}, "deleted": ["wn-pro-…"]}` |
| POST | `/werknetz-pro/vertrag` | Kündigung/Widerruf: `art` (`kuendigung`/`widerruf`), `name`, `email`, `vertrag`, `zeitpunkt`, `nachricht` |

## Einstellungen (Admin → Plugins → werknetz-pro)

- `werknetz_pro_enabled` – an/aus
- `werknetz_pro_group` – Pro-Gruppe(n), Standard `werknetz_pro`
- `werknetz_pro_benachrichtigung_email` – Kopie jeder Kündigung/jedes Widerrufs

## Installation

In `/var/discourse/containers/app.yml` unter `hooks: after_code: … cmd:` eine Zeile ergänzen:

```
          - git clone https://github.com/wp-gbr/werknetz-pro.git
```

Dann `cd /var/discourse && ./launcher rebuild app`.

## Zurück (falls etwas schiefgeht)

Die Zeile wieder aus `app.yml` löschen und erneut `./launcher rebuild app`. Die Tabellen `werknetz_pro_entries` und `werknetz_pro_vertragsanfragen` bleiben dabei erhalten.
