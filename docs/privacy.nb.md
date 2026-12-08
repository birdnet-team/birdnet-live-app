# Personvernerklæring for BirdNET Live

**Sist oppdatert:** 7. desember 2026

Denne personvernerklæringen gjelder for **BirdNET Live** (**appen**). Appen utvikles og tilbys av **BirdNET-Team** (**utvikleren**, **vi** eller **oss**).

## Identiteten til appen og utvikleren

| | |
|---|---|
| **Appnavn** | BirdNET Live |
| **Utviklernavn** | BirdNET-Team |
| **Personvernkontakt** | [ccb-birdnet@cornell.edu](mailto:ccb-birdnet@cornell.edu) |
| **Behandlingsansvarlig** | Technische Universität Chemnitz, Straße der Nationen 62, 09111 Chemnitz, Tyskland |
| **Personvernombud** | [datenschutzbeauftragter@tu-chemnitz.de](mailto:datenschutzbeauftragter@tu-chemnitz.de) · [tu-chemnitz.de/rektorat/dsb](https://www.tu-chemnitz.de/rektorat/dsb/) |

BirdNET-Team gir denne erklæringen i eget navn. Den forklarer hvordan BirdNET Live beskytter og behandler personopplysninger.

## Behandling på enheten

All lydanalyse og artsidentifisering skjer **utelukkende på enheten din**. Appen bruker to nevrale nettverksmodeller som kjører lokalt:

- **BirdNET+ lydklassifikator** — analyserer mikrofonlyd for å identifisere arter.
- **BirdNET geomodell** — forutsier hvilke arter som sannsynligvis finnes på stedet og årstiden.

Lyddata overføres aldri til eksterne servere.

## Behandling av personopplysninger

BirdNET-Team driver ingen serverløsning for appen og mottar ikke opptakene dine, posisjonen din, Session-data eller andre personopplysninger gjennom BirdNET Live. Appen har ingen brukerkontoer, reklame, analyse, sporing eller telemetri. Appen behandler lyd og posisjon på enheten din og sender bare opplysningene som er beskrevet under **Eksterne ressurser**, direkte til den navngitte tredjepartsleverandøren når du aktiverer en valgfri nettverksfunksjon, eller bare Session-dataene som er beskrevet under **Opplastingsmål**, direkte til en prosjektleders server når du har lagt til et opplastingsmål og velger å laste opp.

### Data som lagres lokalt på enheten din

| Datatype | Formål | Lagring |
|----------|--------|---------|
| Lydopptak | Artsidentifisering, avspilling, eksport | Lokale filer |
| Deteksjonsresultater | Art, sikkerhet, tidspunkter | Lokale JSON-filer for Session |
| GPS-koordinater | Geotagging av deteksjoner, Survey-spor, geomodellprediksjoner | Lokale JSON-filer for Session |
| Session-metadata | Session-historikk, gjennomgang, eksport | Lokale JSON-filer for Session |
| Værøyeblikksbilde (valgfritt) | Engangsregistrering av temperatur, nedbør, vind, skydekke og værkode per Session når **Tillat væroppslag** er på | Lokale JSON-filer for Session |
| Appinnstillinger | Brukerinnstillinger | SharedPreferences |

Hvis du bruker sikkerhetskopiering av enheten (for eksempel Android-sikkerhetskopi til Google Disk eller iCloud-sikkerhetskopi), kan operativsystemet ta med disse lokale dataene i sikkerhetskopien, under kontoen din hos den leverandøren. På Android inneholder sikkerhetskopien bare innstillingsfilen til BirdNET Live (innstillingene dine og det som er lagret sammen med dem: siste observatørnavn, opplastings-ID-en og deltaker-ID-en din, artene som er registrert så langt, og bufrede stedsnavn og værdata), ikke Session, opptak eller opplastingsmål; slå av **Innstillinger → Eksport og synk → Sikkerhetskopi av enheten** for å holde også innstillingene utenfor.

### Data som følger med appen

Artsbilder, beskrivelser og taksonomidata er **inkludert i appen** og lastes fra lokale ressurser. Det gjøres ingen nettverksforespørsler for artsinformasjon.

## Eksterne ressurser

Appen kan bruke følgende eksterne ressurser. Hver ressurs styres av en egen bryter under **Innstillinger → Personvern**, og **alle tre er av som standard** ved en ny installasjon. Ingenting forlater enheten før du aktivt velger det.

| Ressurs | Formål | Styres av | Sendes ved hver forespørsel |
|---------|--------|-----------|-----------------------------|
| Kartfliser (OpenStreetMap Foundation) | Grunnkart for posisjonsvelgeren, Survey-kartet i sanntid og Session-kartet | **Innstillinger → Personvern → Tillat kart** | Fliskoordinater `(z, x, y)`, IP-adressen din som del av nettverkstilkoblingen og BirdNET Live-user-agent-strengen |
| Omvendt geokoding (OpenStreetMap Foundations Nominatim) | Gjør GPS-koordinater om til et lesbart stedsnavn for visning i en Session | **Innstillinger → Personvern → Tillat oppslag av stedsnavn** | Session-ens bredde- og lengdegrad, IP-adressen din som del av nettverkstilkoblingen og BirdNET Live-user-agent-strengen |
| Værøyeblikksbilde (OpenMeteo GmbH) | Engangsregistrering av lokale forhold ved opptakskoordinatene og sluttidspunktet | **Innstillinger → Personvern → Tillat væroppslag** | Session-ens bredde- og lengdegrad og sluttidspunkt, IP-adressen din som del av nettverkstilkoblingen og BirdNET Live-user-agent-strengen |

Kartflisforespørsler er HTTPS GET-forespørsler til `tile.openstreetmap.org`. Fliskoordinatene identifiserer kartområdet som vises. Som alle direkte Internett-forespørsler gjør forespørselen også IP-adressen din synlig for tjenesteleverandøren.

Forespørsler om omvendt geokoding sender Session-ens bredde- og lengdegrad til `nominatim.openstreetmap.org` over HTTPS, sammen med BirdNET Live-user-agent-strengen som kreves av [retningslinjene for bruk av Nominatim](https://operations.osmfoundation.org/policies/nominatim/). Det returnerte stedsnavnet lagres lokalt i Session-en, slik at hver Session bare geokodes én gang. Ingen forespørsel gjøres hvis Session-en mangler GPS-koordinater eller enheten er uten nett.

Værforespørsler sender Session-ens bredde- og lengdegrad og sluttidspunkt til `api.open-meteo.com` over HTTPS, sammen med BirdNET Live-user-agent-strengen. [Open-Meteo](https://open-meteo.com/) er en gratis tjeneste og krever verken konto eller API-nøkkel. Det returnerte værøyeblikksbildet lagres lokalt i Session-en og skrives også til JSON-eksporten, Session-ens `metadata.json`-blokk og HTML-rapporten.

Forespørsler om stedsnavn og vær sender koordinatene avrundet til to desimaler (omtrent 1 km); den nøyaktige posisjonen blir på enheten din. Forespørsler om stedsnavn sender også appspråket, slik at navnet kommer tilbake på det språket. Vær for Session som er eldre enn 90 dager, hentes fra `archive-api.open-meteo.com`.

**Tredjepartsbehandling og lagring:** BirdNET-Team driver ikke disse tjenestene og mottar ikke forespørselsdataene deres. OpenStreetMap Foundation kan behandle nettverkstilgangsdata og forespørselsdetaljer i henhold til sin [personvernerklæring](https://osmfoundation.org/wiki/Privacy_Policy). Open-Meteo opplyser at webserverlogger for det gratis API-et kan inneholde IP-adresser og geografiske koordinater, og at loggene slettes etter 90 dager. Se deres [vilkår og personverninformasjon](https://open-meteo.com/en/terms). Leverandørene kan behandle data i andre land enn ditt. Returnerte stedsnavn og værdata lagres lokalt i Session-en og blir bare med i en eksport når du oppretter den.

**Tilbaketrekking:** Du kan deaktivere hver av de tre tjenestene når som helst under **Innstillinger → Personvern**. Stedsnavn og værdata som allerede er lagret lokalt, forblir knyttet til Session-ene der de ble hentet. Slett disse Session-ene fra Session-biblioteket, eller bruk **Innstillinger → Faresone → Slett alle data** for å fjerne historiske data.

**Appen starter ingen andre nettverksforespørsler selv.** Appen fungerer fullt ut uten nett. Innhold du bevisst åpner i nettleseren, blant annet eksterne lenker og eksporterte HTML-rapporter, kan gjøre nettleserforespørsler som beskrevet nedenfor.

## Eksterne lenker

BirdNET Live inneholder lenker til tredjepartsnettsteder som du kan velge å åpne. Dette omfatter for eksempel en arts sider hos **eBird**, **iNaturalist** og **Wikipedia**, lydlenken *«Lytt til denne arten på eBird»* i artsvisningen og lenker til BirdNET-prosjektets nettsted, kildekoden, brukerveiledningen og donasjonssiden på **Om**-skjermen. Lenker som forlater appen, er merket med et ikon for ekstern lenke (↗), slik at du kan gjenkjenne dem før du trykker.

Ingenting sendes mens en lenke bare vises, og ingen ekstern lenke åpnes automatisk. Nettleseren åpnes bare når du trykker på en lenke. Da åpnes den i enhetens standardnettleser, og du forlater BirdNET Live. Målet drives av en tredjepart og styres av **deres egen** personvernerklæring og vilkår, ikke denne erklæringen. Slike nettsteder kan selv samle inn opplysninger om besøket ditt, for eksempel IP-adressen din, enhets- eller nettleseropplysninger og hvordan du bruker sidene, og de kan bruke egne informasjonskapsler. Vi kontrollerer ikke og er ikke ansvarlige for innholdet eller datapraksisen på eksterne nettsteder. Les personvernerklæringen til det enkelte nettstedet.

## GPS og posisjon

Appen bruker GPS-posisjon til:

- **Artsfiltrering** — å forutsi hvilke arter som sannsynligvis finnes på stedet.
- **Survey** — å registrere GPS-spor og geotagge deteksjoner langs en transekt.
- **Point Count** — å merke observasjonsstedet.

GPS-data lagres lokalt og tas bare med i eksporter når du uttrykkelig deler eller eksporterer en Session. Posisjonstilgang krever tillatelse fra deg og kan når som helst trekkes tilbake i systeminnstillingene.

Hvis du tillater posisjonstilgang hele tiden, registrerer appen også posisjonen din under en Survey når skjermen er av eller appen er i bakgrunnen. Dette sporet lagres lokalt som alle andre posisjonsdata.

## Dataeksport

Du kan eksportere Session-data i flere formater (Raven Selection Tables, CSV, JSON, GPX) og velge en hvilken som helst kombinasjon under **Innstillinger → Eksport og synk → Formater**. De valgte formatene samles i én ZIP-fil sammen med eventuelle lydklipp og den valgfrie HTML-rapporten. Eksporter opprettes lokalt og deles via systemets delingsmeny. Appen laster ikke opp eksportdata til noen server, bortsett fra til opplastingsmål du selv har lagt til (se nedenfor). Eksporter og opplastinger oppgir også enhetsmodell, operativsystemversjon og appversjon.

En HTML-rapport med kart laster inn kartbiblioteket (Leaflet, fra `unpkg.com`) og kartfliser (fra `tile.openstreetmap.org`) når den åpnes i en nettleser, slik at disse tjenestene ser IP-adressen til den som åpner rapporten. Uten internettforbindelse fungerer rapporten uten kart. Artsbildene i rapporten lastes fra `birdnet.cornell.edu`, BirdNETs taksonomiserver, som dermed også får vite denne IP-adressen og hvilke arter rapporten viser.

## Opplastingsmål

Under **Innstillinger → Eksport og synk → Opplastingsmål** kan du legge til et prosjekts WebDAV-mappe, vanligvis en Nextcloud File Drop som en prosjektleder har delt med deg som lenke eller QR-kode. Ingenting lastes opp før du legger til et opplastingsmål og deretter huker av for det i delingsdialogen, eller slår på automatisk opplasting for ARU Sessions. Opplastinger går direkte fra enheten din til prosjektlederens server over HTTPS. BirdNET-Team driver ingen server imellom og mottar ingenting.

En opplasting inneholder det samme som en deling via **Del**: Session-ens JSON-oppføring (deteksjoner, tidspunkter, koordinater samt observatør- og stedsnavn hvis de er angitt), eventuell lyd, tabeller og rapport du har huket av, enhetens opplastings-ID og deltakeridentifikatoren du har oppgitt, hvis noen. Påloggingsinformasjonen for opplastingsmålet lagres i enhetens nøkkelring.

Opplastingsmål drives av prosjektledere, ikke av BirdNET-Team, etter deres egne regler for personvern og sikkerhet. Spør prosjektlederen om hvem som kan lese dataene og hvor lenge de oppbevares. Du er ansvarlig for det du laster opp: ikke send data du anser som private eller fortrolige, eller som du ikke har lov til å gi videre. Appen laster aldri ned eller sletter noe fra et opplastingsmål, og sletting av en Session på enheten din fjerner ikke opplastede kopier.

## Sletting av data

Enkeltstående Sessions og tilhørende opptak kan slettes fra Session-biblioteket. For å slette BirdNET Lives lokale Sessions, opptak, talenotater, egendefinerte artslister, innstillinger og hurtigbuffere fra appen bruker du **Innstillinger → Faresone → Slett alle data**. Du kan også tømme BirdNET Lives applagring i operativsystemets innstillinger eller avinstallere appen.

## Rettslig grunnlag og rettighetene dine

BirdNET-Team mottar ingen personopplysninger gjennom appen, og har derfor ingenting om deg som kan utleveres, rettes eller slettes; dataene blir på enheten din, under din kontroll. De valgfrie oppslagene under **Eksterne ressurser** og opplastinger til et opplastingsmål skjer bare med ditt samtykke (GDPR art. 6 nr. 1 bokstav a). Du kan når som helst trekke det tilbake ved å slå av funksjonen eller fjerne målet; tidligere behandling påvirkes ikke.

Etter GDPR har du rett til innsyn, retting, sletting, begrensning av behandlingen, dataportabilitet og til å protestere. For data som allerede er sendt til en tredjepartstjeneste eller et opplastingsmål, kontakter du den leverandøren eller prosjektarrangøren. Du kan også klage til en tilsynsmyndighet for personvern, for eksempel [Sachsens personvern- og åpenhetsombud](https://www.datenschutz.sachsen.de/).

## Kontakt

For spørsmål om personvern: [ccb-birdnet@cornell.edu](mailto:ccb-birdnet@cornell.edu)
