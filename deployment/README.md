# Geschützter Pilot auf Hetzner (noch nicht eingerichtet)

Dieses Verzeichnis enthält einen **Vorschlag für eine geschützte statische Pilotinstallation**. Die öffentliche GitHub-Pages-App ist ausschließlich eine Testversion. Die Konfiguration wurde nicht auf einem echten Server validiert; kein Server wurde bestellt, kein Konto eingerichtet und keine Freigabe erteilt.

## Architektur
- Nupian-Exporte und Word-Dateien werden im Browser verarbeitet, nicht an den Webserver geschickt.
- Die interne Variante hält auch Team- und Planungsdaten nur im Arbeitsspeicher. Beim Neuladen gehen Eingaben verloren. Lokale Word-Downloads bleiben auf dem Gerät und unterliegen dem Löschkonzept des Vereins.
- Keine API zu Nupian, kein KI-Dienst, keine zentrale Teilnehmerdatenbank, keine Synchronisierung. Caddy liefert ausschließlich die statische App aus; eine Content-Security-Policy blockiert Netzwerkverbindungen aus der Seite.
- Separate Benutzername/Passwort-Kombinationen schützen den Zugang über HTTPS; es gibt keine Rollenverwaltung, keine Mehrfaktor-Authentifizierung und keinen zuverlässigen Logout für HTTP Basic Auth. **Nicht als freigegebene Mehrbenutzer-Produktionslösung verstehen.** Zugriff nur für einen kleinen, gleichberechtigten berechtigten Kreis. Für breiteren Betrieb SSO/MFA mit feineren Rollen und dokumentiertem Offboarding ergänzen.

## Pilot starten (nur anonymisierte Daten)
1. Verantwortliche des Vereins benennen und die Freigabe abstimmen. Hetzner-Vertrag/AVV, Datenstandort, Rechtsgrundlage, Art. 9 DSGVO, Zugriff, Löschfristen, Geräte- und Dateischutz, technische und organisatorische Maßnahmen sowie gegebenenfalls DSFA prüfen. Siehe https://docs.hetzner.com/de/general/company-and-policy/data-protection-at-hetzner/
2. Server im deutschen Rechenzentrum und eine eigene Subdomain einrichten. Nicht die bestehende Stall-App verändern. SSH nur mit Schlüssel und von freigegebenen Adressen, Firewall auf notwendige Ports (80/443 und eingeschränkt SSH), regelmäßige Sicherheitsupdates. Docker und Compose aus vertrauenswürdiger Quelle installieren. Vor Freigabe Caddy-Image auf überprüften Digest pinnen.
3. Repository klonen und in `deployment/` wechseln. Datei `.env` lokal erstellen, mit `APP_DOMAIN=ferien.example.org` (tatsächliche Domain einsetzen). Datei nicht committen.
4. Je Benutzer ein individuelles starkes Passwort vereinbaren und Hash interaktiv erzeugen: `docker run --rm -it caddy:2-alpine caddy hash-password`. Keine Passwörter in Shell-Argumenten, GitHub oder Chat ablegen. In `users.caddy` jeweils eine Zeile `benutzer HASH` (keine Klartext-Passwörter) hinterlegen, Datei lokal mit eingeschränkten Berechtigungen speichern. Caddy-Dokumentation: https://caddyserver.com/docs/caddyfile/directives/basic_auth
5. `sh prepare.sh demo`. Konfiguration prüfen: `docker compose run --rm app caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile`. Danach `docker compose up -d`. DNS und TLS prüfen. Ohne Zugangsdaten muss die App 401 liefern, mit gültigem Testzugang 200; falsche Zugangsdaten müssen abgewiesen werden. Caddy stellt Zertifikate automatisch aus, wenn die Voraussetzungen erfüllt sind.
6. Mit synthetischen Nupian-/Word-Dateien testen: Spaltenzuordnung, Tageszählung, offene Werte, Doppelbuchungen, Assistenzbedarf, Word-Export, Authentifizierung, Browser-Netzwerk, keine persistierten Importe, keine Daten in Serverlogs. Mobilgeräte und tatsächliche Word-Vorlage prüfen. Allergie- und Essenszuordnung zwingend mit den Originalangaben abgleichen.
7. Erst nach dokumentierter Prüfung durch Verein/IT/Datenschutz, erfolgreich getesteter Authentifizierung und für den Pilot geeigneten Berechtigungen: `KAH_INTERNAL_APPROVED=yes sh prepare.sh internal`. Eine Änderung der Kennzeichnung allein schützt nichts; HTTPS und vorgelagerte Authentifizierung müssen funktionieren. Bis dahin nur anonymisierte/fiktive Testdaten.

## Betrieb und Grenzen
- Einzeln freigegebene Nutzerzugänge, sofortige Sperrung bei Ausscheiden, regelmäßige Passwort- und Zugriffsprüfung.
- Für gemeinsam gespeicherte Pläne, unterschiedliche Rollen und verlässlichen Logout einen gesonderten Authentifizierungsdienst und geprüfte Speicherarchitektur planen.
- Kein Versand von Excel- oder Word-Dateien an externe Dienste. Keine echten Testdaten in Issues, Commits, Chat oder Logfiles. Dokumente nur im vom Verein freigegebenen Speicher ablegen.
- Keine Upload-Endpunkte vorhanden. Lokale Dateien nach Vereinsfristen löschen; Browser-Tab nach Planung schließen, keine geteilten Browserprofile nutzen.
- Vor jedem Update Code prüfen, Änderungen in Demo testen, private Installation bewusst aktualisieren. Keine automatische Produktion aus dem öffentlichen GitHub-Pages-Branch.
