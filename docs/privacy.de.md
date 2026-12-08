# Datenschutzerklärung für BirdNET Live

**Zuletzt aktualisiert:** 7. Dezember 2026

Diese Datenschutzerklärung gilt für **BirdNET Live** (die **App**). Die App wird von **BirdNET-Team** (dem **Entwickler**, **wir** oder **uns**) entwickelt und angeboten.

## Identität von App und Entwickler

| | |
|---|---|
| **App-Name** | BirdNET Live |
| **Entwicklername** | BirdNET-Team |
| **Datenschutzkontakt** | [ccb-birdnet@cornell.edu](mailto:ccb-birdnet@cornell.edu) |
| **Verantwortlicher** | Technische Universität Chemnitz, Straße der Nationen 62, 09111 Chemnitz, Deutschland |
| **Datenschutzbeauftragter** | [datenschutzbeauftragter@tu-chemnitz.de](mailto:datenschutzbeauftragter@tu-chemnitz.de) · [tu-chemnitz.de/rektorat/dsb](https://www.tu-chemnitz.de/rektorat/dsb/) |

BirdNET-Team stellt diese Erklärung im eigenen Namen bereit. Sie erläutert, wie BirdNET Live personenbezogene Daten schützt und verarbeitet.

## Lokale Verarbeitung auf dem Gerät

Die gesamte Audioanalyse und Vogelartenbestimmung findet **vollständig auf Ihrem Gerät** statt. Die App verwendet zwei neuronale Netzwerkmodelle, die lokal ausgeführt werden:

- **BirdNET+ Audio-Klassifikator** — analysiert das Mikrofon-Audio, um Vogelarten zu identifizieren.
- **BirdNET Geo-Modell** — sagt vorher, welche Arten an Ihrem Standort und zu dieser Jahreszeit wahrscheinlich sind.

Es werden niemals Audiodaten an externe Server übertragen.

## Verarbeitung personenbezogener Daten

BirdNET-Team betreibt kein App-Backend und erhält über BirdNET Live weder Ihre Aufnahmen noch Standort-, Session- oder andere personenbezogene Daten. Die App hat keine Benutzerkonten, Werbung, Analysen, Tracking oder Telemetrie. Sie verarbeitet Audio- und Standortdaten auf Ihrem Gerät und sendet nur dann Daten direkt an den unter **Externe Ressourcen** genannten Drittanbieter, wenn Sie die entsprechende optionale Netzwerkfunktion aktivieren, oder, nur wenn Sie ein Upload-Ziel hinzufügen und sich zum Hochladen entscheiden, die unter **Upload-Ziele** beschriebenen Session-Daten direkt an den Server einer Projektleitung.

### Lokal auf Ihrem Gerät gespeicherte Daten:

| Datentyp | Zweck | Speicherort |
|-----------|---------|---------|
| Audioaufnahmen | Vogelbestimmung, Wiedergabe, Export | Lokale Dateien |
| Detektionsergebnisse | Arten, Konfidenz, Zeitstempel | Lokale JSON-Sitzungsdateien |
| GPS-Koordinaten | Geotagging von Detektionen, Survey-Tracks, Geo-Modell-Vorhersagen | Lokale JSON-Sitzungsdateien |
| Sitzungs-Metadaten | Sitzungsverlauf, Überprüfung, Export | Lokale JSON-Sitzungsdateien |
| Wetter-Snapshot (optional) | Einmalige Aufnahme von Temperatur, Niederschlag, Wind, Bewölkung und Wettercode pro Sitzung, wenn **Wetterabfrage erlauben** aktiv ist | Lokale JSON-Sitzungsdateien |
| App-Einstellungen | Einstellungen der App | SharedPreferences |

Wenn Sie die Gerätesicherung nutzen (zum Beispiel die Android-Sicherung in Google Drive oder iCloud-Backup), kann das Betriebssystem diese lokalen Daten in die Sicherung aufnehmen, unter Ihrem Konto bei diesem Anbieter. Unter Android enthält das Backup nur die Einstellungsdatei von BirdNET Live (Ihre Einstellungen und was mit ihnen gespeichert ist: der zuletzt verwendete Beobachtername, Ihre Upload-ID und Teilnehmerkennung, die bisher erkannten Arten sowie zwischengespeicherte Ortsnamen und Wetterdaten), keine Sessions, Aufnahmen oder Upload-Ziele; schalten Sie **Einstellungen → Export & Sync → Geräte-Backup** aus, um auch die Einstellungen herauszuhalten.

### Gebündelte Offline-Daten

Artenbilder, Beschreibungen und Taxonomie-Daten sind **in die App integriert** und werden aus lokalen Assets geladen. Es werden keine Netzwerkanfragen für Arteninformationen gestellt.

## Externe Ressourcen

Die App kann auf die folgenden externen Ressourcen zugreifen. Jede Ressource ist durch einen unabhängigen Schalter unter **Einstellungen → Datenschutz** gegated, und **alle drei sind bei einer Neuinstallation standardmäßig deaktiviert**. Nichts verlässt Ihr Gerät, bevor Sie zustimmen.

| Ressource | Zweck | Schalter | Pro Anfrage gesendet |
|----------|-------|----------|----------------------|
| Kartenkacheln (OpenStreetMap Foundation) | Basiskarte für Standortauswahl, Survey-Live-Karte und Session-Karte | **Einstellungen → Datenschutz → Kartenkacheln erlauben** | Kachelkoordinaten `(z, x, y)`, Ihre IP-Adresse als Teil der Netzwerkverbindung und der BirdNET-Live-User-Agent |
| Reverse Geocoding (Nominatim der OpenStreetMap Foundation) | Auflösung von GPS-Koordinaten in einen lesbaren Ortsnamen (z. B. „Berlin, Deutschland“) | **Einstellungen → Datenschutz → Ortsnamensuche erlauben** | Breiten-/Längengrad der Session, Ihre IP-Adresse als Teil der Netzwerkverbindung und der BirdNET-Live-User-Agent |
| Wetter-Snapshot (OpenMeteo GmbH) | Einmalige Aufnahme der lokalen Bedingungen (Temperatur, Niederschlag, Wind, Bewölkung, WMO-Wettercode) an Aufnahmekoordinaten und Endzeit | **Einstellungen → Datenschutz → Wetterabfrage erlauben** | Breiten-/Längengrad und Endzeit der Session, Ihre IP-Adresse als Teil der Netzwerkverbindung und der BirdNET-Live-User-Agent |

Kartenkachel-Anfragen sind HTTPS-GET-Anfragen an `tile.openstreetmap.org`. Die Kachelkoordinaten identifizieren den betrachteten Kartenbereich. Wie jede direkte Internetanfrage legt die Anfrage dem Anbieter auch Ihre IP-Adresse offen.

Reverse-Geocoding-Anfragen senden Breiten- und Längengrad der Sitzung über HTTPS an `nominatim.openstreetmap.org`, zusammen mit dem BirdNET-Live-User-Agent gemäß den [Nominatim-Nutzungsbedingungen](https://operations.osmfoundation.org/policies/nominatim/). Der ermittelte Ortsname wird lokal mit der Sitzung gespeichert, sodass eine Sitzung nur einmal geokodiert wird. Es erfolgt keine Anfrage, wenn die Sitzung keine GPS-Koordinaten enthält oder das Gerät offline ist.

Wetteranfragen senden Lat/Lon der Sitzung und den Endzeitstempel über HTTPS an `api.open-meteo.com`, zusammen mit dem BirdNET-Live-User-Agent. [Open-Meteo](https://open-meteo.com/) ist ein kostenloser Dienst und benötigt weder Konto noch API-Schlüssel. Der zurückgegebene Wetter-Snapshot wird lokal mit der Sitzung gespeichert und in den JSON-Export, den `metadata.json`-Block der Sitzung sowie den HTML-Bericht geschrieben.

Anfragen für Ortsnamen und Wetter senden die Koordinaten auf zwei Nachkommastellen gerundet (etwa 1 km); die genaue Position bleibt auf Ihrem Gerät. Ortsnamen-Anfragen senden außerdem die App-Sprache, damit der Name in dieser Sprache zurückkommt. Das Wetter für Sessions, die älter als 90 Tage sind, kommt von `archive-api.open-meteo.com`.

**Verarbeitung und Aufbewahrung durch Dritte:** BirdNET-Team betreibt diese Dienste nicht und erhält deren Anfragedaten nicht. Die OpenStreetMap Foundation kann Netzwerkzugriffsdaten und Anfragedetails gemäß ihrer [Datenschutzrichtlinie](https://osmfoundation.org/wiki/Privacy_Policy) verarbeiten. Laut [Nutzungsbedingungen und Datenschutzangaben](https://open-meteo.com/en/terms) von Open-Meteo können Serverprotokolle der kostenlosen API IP-Adressen und geografische Koordinaten enthalten und werden nach 90 Tagen gelöscht. Diese Anbieter können Daten in anderen Ländern als Ihrem verarbeiten. Rückgabewerte werden lokal in der Session gespeichert und gelangen nur dann in einen Export, wenn Sie ihn erstellen.

**Widerruf:** Sie können jeden der drei Dienste jederzeit unter **Einstellungen → Datenschutz** deaktivieren. Bereits lokal gespeicherte Ortsnamen und Wetter-Snapshots bleiben an den Sitzungen, in denen sie erfasst wurden. Um diese historischen Daten zu entfernen, löschen Sie die betroffenen Sitzungen in der Session Library oder verwenden Sie **Einstellungen → Gefahrenzone → Alle Daten löschen**.

**Es werden keine weiteren Netzwerkanfragen gestellt.** Die App funktioniert vollständig offline.

## Externe Links

BirdNET Live enthält Links zu Websites Dritter, die Sie bei Bedarf öffnen können — zum Beispiel die **eBird**-, **iNaturalist**- und **Wikipedia**-Seiten einer Art sowie den Audio-Link *„Diese Art auf eBird anhören“* in der Artenansicht, außerdem Links zur BirdNET-Projektwebsite, zum Quellcode, zum Benutzerhandbuch und zur Spendenseite im **Über**-Bildschirm. Links, die die App verlassen, sind mit einem Symbol für externe Links (↗) gekennzeichnet, sodass Sie sie vor dem Antippen erkennen können.

Solange ein Link nur angezeigt wird, werden keine Daten gesendet, und kein externer Link wird jemals automatisch geöffnet — ein Browser öffnet sich nur, wenn Sie ihn antippen. Dann öffnet sich der Link im Standardbrowser Ihres Geräts und Sie verlassen BirdNET Live. Das Ziel wird von einem Dritten betrieben und unterliegt **dessen eigener** Datenschutzrichtlinie und Nutzungsbedingungen, nicht dieser. Solche Websites können unabhängig Informationen über Ihren Besuch erfassen — etwa Ihre IP-Adresse, Geräte- oder Browserdaten und Ihr Nutzungsverhalten — und eigene Cookies setzen. Wir kontrollieren die Inhalte und Datenpraktiken externer Websites nicht und übernehmen dafür keine Verantwortung; bitte lesen Sie die jeweilige Datenschutzrichtlinie.

## GPS & Standort

Die App verwendet den GPS-Standort für:

- **Artenfilterung** — Vorhersage, welche Arten an Ihrem Standort wahrscheinlich sind.
- **Survey** — Aufzeichnung von GPS-Tracks und Geotagging von Detektionen entlang eines Transekts.
- **Point-Count-Modus** — Markierung des Beobachtungsorts.

GPS-Daten werden lokal gespeichert und nur dann in Exporte einbezogen, wenn Sie eine Sitzung ausdrücklich teilen oder exportieren. Der Standortzugriff erfordert Ihre Erlaubnis und kann jederzeit über die Systemeinstellungen widerrufen werden.

Wenn Sie den Standortzugriff „immer“ erlauben, zeichnet die App während eines Survey Ihre Position auch bei ausgeschaltetem Bildschirm oder im Hintergrund auf. Dieser Track wird wie alle anderen Standortdaten lokal gespeichert.

## Datenexport

Sie können Sitzungsdaten in verschiedenen Formaten exportieren (Raven Selection Tables, CSV, JSON, GPX) und unter **Einstellungen → Export & Sync → Formate** beliebig viele Formate gleichzeitig anhaken; ausgewählte Formate werden in einem einzigen ZIP zusammen mit Audioclips und dem optionalen, eigenständigen HTML-Bericht gebündelt. Exporte werden lokal generiert und über das Teilen-Menü des Systems geteilt. Die App lädt keine Exportdaten auf Server hoch, außer auf Upload-Ziele, die Sie selbst hinzugefügt haben (siehe unten). Exporte und Uploads nennen außerdem das Gerätemodell, die Betriebssystemversion und die App-Version.

Ein HTML-Bericht mit Karte lädt beim Öffnen im Browser die Kartenbibliothek (Leaflet, von `unpkg.com`) und Kartenkacheln (von `tile.openstreetmap.org`). Dabei erfahren diese Dienste die IP-Adresse der Person, die den Bericht öffnet. Ohne Internetverbindung funktioniert der Bericht ohne Karte. Die Artenbilder im Bericht werden von `birdnet.cornell.edu` geladen, dem BirdNET-Taxonomie-Server, der dabei ebenfalls diese IP-Adresse erfährt und welche Arten der Bericht zeigt.

## Upload-Ziele

Unter **Einstellungen → Export & Sync → Upload-Ziele** können Sie den WebDAV-Ordner eines Projekts hinzufügen, in der Regel einen Nextcloud File Drop, den eine Projektleitung als Link oder QR-Code mit Ihnen geteilt hat. Es wird nichts hochgeladen, bis Sie ein Ziel hinzufügen und es dann im Dialog „Teilen“ anhaken oder automatische Uploads für ARU-Sessions einschalten. Uploads gehen über HTTPS direkt von Ihrem Gerät an den Server der Projektleitung. BirdNET-Team betreibt keinen Server dazwischen und erhält nichts.

Ein Upload enthält denselben Inhalt wie ein Teilen: den JSON-Datensatz der Session (Detektionen, Zeiten, Koordinaten sowie Beobachter- und Ortsnamen, falls gesetzt), das Audio, die Tabellen und den Bericht, die Sie angehakt haben, die Upload-ID Ihres Geräts und die Teilnehmerkennung, die Sie eingegeben haben, falls vorhanden. Die Zugangsdaten des Ziels werden im Schlüsselbund des Geräts gespeichert.

Ziele werden von Projektleitungen betrieben, nicht von BirdNET-Team, nach deren eigenen Datenschutz- und Sicherheitsregeln. Fragen Sie die Projektleitung, wer die Daten lesen kann und wie lange sie aufbewahrt werden. Sie sind für das verantwortlich, was Sie hochladen: Senden Sie keine Daten, die Sie als privat oder vertraulich betrachten oder die Sie nicht weitergeben dürfen. Die App lädt nie etwas von einem Ziel herunter und löscht dort nie etwas, und das Löschen einer Session auf Ihrem Gerät entfernt hochgeladene Kopien nicht.

## Datenlöschung

Einzelne Sitzungen und ihre Aufnahmen können in der Session Library gelöscht werden. Um lokale BirdNET-Live-Sessions, Aufnahmen, Sprachnotizen, eigene Artenlisten, Einstellungen und Caches direkt in der App zu löschen, verwenden Sie **Einstellungen → Gefahrenzone → Alle Daten löschen**. Alternativ können Sie den BirdNET-Live-App-Speicher in den Systemeinstellungen löschen oder die App deinstallieren.

## Rechtsgrundlage und Ihre Rechte

BirdNET-Team erhält über die App keine personenbezogenen Daten und hat daher nichts über Sie gespeichert, das es beauskunften, berichtigen oder löschen könnte; die Daten bleiben auf Ihrem Gerät und unter Ihrer Kontrolle. Die optionalen Abfragen unter **Externe Ressourcen** und Uploads an ein Upload-Ziel erfolgen nur mit Ihrer Einwilligung (Art. 6 Abs. 1 lit. a DSGVO). Sie können sie jederzeit widerrufen, indem Sie die Funktion ausschalten oder das Ziel entfernen; die frühere Verarbeitung bleibt davon unberührt.

Nach der DSGVO haben Sie das Recht auf Auskunft, Berichtigung, Löschung, Einschränkung der Verarbeitung, Datenübertragbarkeit und Widerspruch. Für Daten, die bereits an einen Drittanbieter oder ein Upload-Ziel gesendet wurden, wenden Sie sich an diesen Anbieter oder die Projektorganisation. Sie können sich außerdem bei einer Datenschutz-Aufsichtsbehörde beschweren, zum Beispiel bei der [Sächsischen Datenschutz- und Transparenzbeauftragten](https://www.datenschutz.sachsen.de/).

## Kontakt

Für Fragen zum Datenschutz: [ccb-birdnet@cornell.edu](mailto:ccb-birdnet@cornell.edu)
