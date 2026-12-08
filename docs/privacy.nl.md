# Privacybeleid voor BirdNET Live

**Laatst bijgewerkt:** 7 december 2026

Dit Privacybeleid is van toepassing op **BirdNET Live** (de **app**). De app wordt ontwikkeld en aangeboden door **BirdNET-Team** (de **ontwikkelaar**, **wij** of **ons**).

## Identiteit van app en ontwikkelaar

| | |
|---|---|
| **Appnaam** | BirdNET Live |
| **Naam ontwikkelaar** | BirdNET-Team |
| **Privacycontact** | [ccb-birdnet@cornell.edu](mailto:ccb-birdnet@cornell.edu) |
| **Verwerkingsverantwoordelijke** | Technische Universität Chemnitz, Straße der Nationen 62, 09111 Chemnitz, Duitsland |
| **Functionaris voor gegevensbescherming** | [datenschutzbeauftragter@tu-chemnitz.de](mailto:datenschutzbeauftragter@tu-chemnitz.de) · [tu-chemnitz.de/rektorat/dsb](https://www.tu-chemnitz.de/rektorat/dsb/) |

BirdNET-Team verstrekt dit beleid in eigen naam. Het legt uit hoe BirdNET Live persoonlijke informatie beschermt en verwerkt.

## Verwerking op het apparaat

Alle audioanalyse en identificatie van vogelsoorten gebeuren **volledig op je apparaat**. De app gebruikt twee neurale netwerkmodellen die lokaal draaien:

- **BirdNET+ audioclassificatie** — analyseert de microfoonaudio om vogelsoorten te identificeren.
- **BirdNET geo-model** — voorspelt welke soorten waarschijnlijk zijn op jouw locatie en tijd van het jaar.

Er worden nooit audiogegevens naar externe servers verzonden.

## Verwerking van persoonlijke informatie

BirdNET-Team beheert geen app-backend en ontvangt via BirdNET Live geen opnamen, locatiegegevens, Session-gegevens of andere persoonlijke informatie van je. De app heeft geen gebruikersaccounts, advertenties, analyses, tracking of telemetrie. De app verwerkt wel audio en locatie op je apparaat en stuurt alleen wanneer je een optionele netwerkfunctie inschakelt de onder **Externe bronnen** beschreven informatie rechtstreeks naar de genoemde externe aanbieder, of, alleen wanneer je er een toevoegt en ervoor kiest te uploaden, de onder **Uploadbestemmingen** beschreven Session-gegevens rechtstreeks naar de server van een projectorganisator.

### Gegevens die lokaal op je apparaat worden opgeslagen:

| Soort gegevens | Doel | Opslag |
|----------------|------|--------|
| Audio-opnamen | Vogelidentificatie, afspelen, exporteren | Lokale bestanden |
| Detectieresultaten | Soorten, betrouwbaarheid, tijdstempels | Lokale JSON-sessiebestanden |
| GPS-coördinaten | Geotaggen van detecties, Survey-tracks, geo-modelvoorspellingen | Lokale JSON-sessiebestanden |
| Sessiemetadata | Sessiegeschiedenis, controle, export | Lokale JSON-sessiebestanden |
| Weersnapshot (optioneel) | Eenmalige opname van temperatuur, neerslag, wind, bewolking en weercode per sessie wanneer **Weer opzoeken toestaan** aanstaat | Lokale JSON-sessiebestanden |
| App-instellingen | Gebruikersvoorkeuren | SharedPreferences |

Als je de back-up van je apparaat gebruikt (bijvoorbeeld de Android-back-up naar Google Drive of de iCloud-reservekopie), kan het besturingssysteem deze lokale gegevens in de back-up opnemen, onder je account bij die aanbieder. Op Android bevat de back-up alleen het instellingenbestand van BirdNET Live (je voorkeuren en wat daarbij is opgeslagen: de laatste waarnemersnaam, je upload-ID en deelnemers-ID, de tot nu toe gedetecteerde soorten en plaatsnamen en weer in de cache), geen Sessions, opnamen of uploadbestemmingen; zet **Instellingen → Exporteren en synchroniseren → Apparaatback-up** uit om ook de instellingen erbuiten te houden.

### Meegeleverde offline gegevens

Soortafbeeldingen, beschrijvingen en taxonomische gegevens zijn **in de app meegeleverd** en worden uit lokale bestanden geladen. Er worden geen netwerkverzoeken gedaan voor soortinformatie.

## Externe bronnen

De app kan de volgende externe bronnen benaderen. Elke bron wordt geregeld door een onafhankelijke schakelaar onder **Instellingen → Privacy**, en **alle drie staan standaard uit** bij een nieuwe installatie. Er verlaat niets je apparaat totdat je ermee instemt.

| Bron | Doel | Geregeld door | Verzonden per verzoek |
|------|------|---------------|-----------------------|
| Kaarttegels (OpenStreetMap Foundation) | Basiskaart voor de locatiekiezer, de live Survey-kaart en de Session-kaart | **Instellingen → Privacy → Kaarttegels toestaan** | Tegelcoördinaten `(z, x, y)`, je IP-adres als onderdeel van de netwerkverbinding en de BirdNET Live user-agent |
| Reverse-geocoding (Nominatim van OpenStreetMap Foundation) | GPS-coördinaten omzetten naar een leesbare plaatsnaam (bijv. “Berlijn, Duitsland”) voor weergave bij de Session | **Instellingen → Privacy → Plaatsnamen opzoeken toestaan** | Breedte-/lengtegraad van de Session, je IP-adres als onderdeel van de netwerkverbinding en de BirdNET Live user-agent |
| Weersnapshot (OpenMeteo GmbH) | Eenmalige opname van lokale omstandigheden (temperatuur, neerslag, wind, bewolking, WMO-weercode) op de opnamecoördinaten en eindtijd | **Instellingen → Privacy → Weer opzoeken toestaan** | Breedte-/lengtegraad en eindtijd van de Session, je IP-adres als onderdeel van de netwerkverbinding en de BirdNET Live user-agent |

Verzoeken om kaarttegels zijn HTTPS GET-verzoeken naar `tile.openstreetmap.org`. De tegelcoördinaten identificeren het bekeken kaartgebied. Zoals bij elk rechtstreeks internetverzoek wordt ook je IP-adres aan de aanbieder bekendgemaakt.

Reverse-geocodingverzoeken sturen de breedte- en lengtegraad van de sessie via HTTPS naar `nominatim.openstreetmap.org`, samen met de BirdNET Live user-agent zoals vereist door het [Nominatim-gebruiksbeleid](https://operations.osmfoundation.org/policies/nominatim/). De opgeloste plaatsnaam wordt lokaal bij de sessie opgeslagen, zodat een sessie maar één keer wordt gegeocodeerd. Er wordt geen verzoek gedaan als de sessie geen GPS-coördinaten heeft of het apparaat offline is.

Weerverzoeken sturen de breedte-/lengtegraad van de sessie en de eindtijdstempel via HTTPS naar `api.open-meteo.com`, samen met de BirdNET Live user-agent. [Open-Meteo](https://open-meteo.com/) is een gratis dienst en vereist geen account of API-sleutel. De teruggegeven weersnapshot wordt lokaal bij de sessie opgeslagen en ook weggeschreven naar de JSON-export, het `metadata.json`-blok per sessie en het HTML-rapport.

Verzoeken voor plaatsnamen en weer sturen de coördinaten afgerond op twee decimalen (ongeveer 1 km); de exacte positie blijft op je apparaat. Verzoeken voor plaatsnamen sturen ook de app-taal mee, zodat de naam in die taal terugkomt. Het weer voor Sessions ouder dan 90 dagen komt van `archive-api.open-meteo.com`.

**Verwerking en bewaring door derden:** BirdNET-Team beheert deze diensten niet en ontvangt hun aanvraaggegevens niet. OpenStreetMap Foundation kan netwerktoegangsgegevens en aanvraagdetails verwerken volgens haar [Privacybeleid](https://osmfoundation.org/wiki/Privacy_Policy). Open-Meteo stelt dat serverlogs van de gratis API IP-adressen en geografische coördinaten kunnen bevatten en na 90 dagen worden verwijderd; zie de [Voorwaarden en Privacy](https://open-meteo.com/en/terms). Deze aanbieders kunnen gegevens in andere landen verwerken. Teruggegeven waarden worden lokaal in de Session opgeslagen en komen alleen in een export terecht wanneer je die maakt.

**Intrekken:** je kunt elk van de drie diensten op elk moment uitschakelen onder **Instellingen → Privacy**. Reeds lokaal opgeslagen plaatsnamen en weersnapshots blijven gekoppeld aan de sessies waarin ze zijn vastgelegd; verwijder die sessies uit de Sessiebibliotheek of gebruik **Instellingen → Gevarenzone → Alle gegevens wissen** om die historische gegevens te verwijderen.

**Er worden geen andere netwerkverzoeken gedaan.** De app werkt volledig offline.

## Externe links

BirdNET Live bevat links naar websites van derden die je kunt openen — bijvoorbeeld de **eBird**-, **iNaturalist**- en **Wikipedia**-pagina's van een soort en de audiolink *„Luister naar deze soort op eBird”* in de soortweergave, plus links naar de BirdNET-projectwebsite, de broncode, de gebruikershandleiding en de donatiepagina in het scherm **Over**. Links die de app verlaten zijn gemarkeerd met een pictogram voor externe links (↗), zodat je ze vóór het tikken herkent.

Zolang een link alleen wordt weergegeven, wordt er niets verzonden, en geen enkele externe link wordt ooit automatisch geopend — een browser opent alleen wanneer je erop tikt. De link opent dan in de standaardbrowser van je apparaat en je verlaat BirdNET Live. De bestemming wordt beheerd door een derde partij en valt onder **hun eigen** privacybeleid en voorwaarden, niet onder dit beleid. Zulke sites kunnen onafhankelijk informatie over je bezoek verzamelen — bijvoorbeeld je IP-adres, apparaat- of browsergegevens en hoe je met hun pagina's omgaat — en hun eigen cookies plaatsen. We hebben geen controle over en zijn niet verantwoordelijk voor de inhoud of gegevenspraktijken van externe websites; lees het privacybeleid van elke site zelf door.

## GPS en locatie

De app gebruikt GPS-locatie voor:

- **Soortfiltering** — voorspellen welke soorten waarschijnlijk zijn op jouw locatie.
- **Survey-modus** — GPS-tracks opnemen en detecties geotaggen langs een transect.
- **Point Count-modus** — de waarnemingslocatie taggen.

GPS-gegevens worden lokaal opgeslagen en alleen in exports opgenomen wanneer je een sessie expliciet deelt of exporteert. Locatietoegang vereist je toestemming en kan op elk moment worden ingetrokken via de systeeminstellingen.

Als je locatietoegang altijd toestaat, legt de app tijdens een Survey je positie ook vast als het scherm uit staat of de app op de achtergrond draait. Deze track wordt lokaal opgeslagen, net als alle andere locatiegegevens.

## Gegevens exporteren

Je kunt sessiegegevens exporteren in meerdere formaten (Raven Selection Tables, CSV, JSON, GPX) en onder **Instellingen → Exporteren en synchroniseren → Formaten** elke combinatie van formaten tegelijk aanvinken; de geselecteerde formaten worden samen in één ZIP gebundeld, naast de audioclips en het optionele zelfstandige HTML-rapport. Exports worden lokaal gegenereerd en gedeeld via het deelvenster van het systeem. De app uploadt geen exportgegevens naar een server, behalve naar uploadbestemmingen die je zelf hebt toegevoegd (zie hieronder). Exports en uploads vermelden ook het apparaatmodel, de versie van het besturingssysteem en de app-versie.

Een HTML-rapport met een kaart laadt bij het openen in een browser de kaartbibliotheek (Leaflet, van `unpkg.com`) en kaarttegels (van `tile.openstreetmap.org`). Daardoor zien die diensten het IP-adres van wie het rapport opent. Zonder internetverbinding werkt het rapport zonder kaart. De soortafbeeldingen in het rapport worden geladen van `birdnet.cornell.edu`, de taxonomieserver van BirdNET, die daardoor ook dat IP-adres te zien krijgt en welke soorten het rapport toont.

## Uploadbestemmingen

Onder **Instellingen → Exporteren en synchroniseren → Uploadbestemmingen** kun je de WebDAV-map van een project toevoegen, doorgaans een Nextcloud File Drop die een projectorganisator als link of QR-code met je heeft gedeeld. Er wordt niets geüpload totdat je een bestemming toevoegt en die vervolgens in het venster Delen aanvinkt, of automatische uploads voor ARU Sessions inschakelt. Uploads gaan rechtstreeks van je apparaat naar de server van de organisator via HTTPS. BirdNET-Team beheert geen tussenliggende server en ontvangt niets.

Een upload bevat dezelfde inhoud als een share: het JSON-record van de Session (detecties, tijden, coördinaten, en de namen van waarnemer en locatie als die zijn ingesteld), de audio, tabellen en het rapport die je eventueel hebt aangevinkt, de upload-id van je apparaat en de deelnemer-id die je hebt ingevuld, als je die hebt opgegeven. De inloggegevens van de bestemming worden opgeslagen in de sleutelhanger van het apparaat.

Bestemmingen worden beheerd door projectorganisatoren, niet door BirdNET-Team, onder hun eigen privacy- en beveiligingsregels. Vraag de organisator wie de gegevens kan lezen en hoe lang ze worden bewaard. Je bent zelf verantwoordelijk voor wat je uploadt: stuur geen gegevens die je als privé of vertrouwelijk beschouwt of die je niet mag doorgeven. De app downloadt of verwijdert nooit iets van een bestemming, en een Session op je apparaat verwijderen haalt geüploade kopieën niet weg.

## Gegevens verwijderen

Afzonderlijke sessies en hun opnamen kunnen worden verwijderd uit de Sessiebibliotheek. Om de lokale sessies, opnamen, spraakmemo's, aangepaste soortenlijsten, voorkeuren en caches van BirdNET Live vanuit de app te wissen, gebruik je **Instellingen → Gevarenzone → Alle gegevens wissen**. Je kunt de opslag van de BirdNET Live-app ook wissen via de instellingen van je besturingssysteem of de app verwijderen.

## Rechtsgrond en je rechten

BirdNET-Team ontvangt via de app geen persoonsgegevens en heeft dus niets over jou dat het kan verstrekken, corrigeren of wissen; de gegevens blijven op je apparaat, onder jouw beheer. De optionele opvragingen onder **Externe bronnen** en uploads naar een uploadbestemming vinden alleen plaats met jouw toestemming (art. 6 lid 1 onder a AVG). Je kunt die altijd intrekken door de functie uit te zetten of de bestemming te verwijderen; dat heeft geen gevolgen voor eerdere verwerking.

Op grond van de AVG heb je recht op inzage, rectificatie, wissing, beperking van de verwerking, gegevensoverdraagbaarheid en bezwaar. Voor gegevens die al naar een dienst van derden of een uploadbestemming zijn gestuurd, neem je contact op met die aanbieder of de projectorganisator. Je kunt ook een klacht indienen bij een toezichthoudende autoriteit voor gegevensbescherming, bijvoorbeeld de [Saksische functionaris voor gegevensbescherming en transparantie](https://www.datenschutz.sachsen.de/).

## Contact

Voor privacyvragen: [ccb-birdnet@cornell.edu](mailto:ccb-birdnet@cornell.edu)
