# Informativa sulla Privacy di BirdNET Live

**Ultimo aggiornamento:** 7 dicembre 2026

Questa Informativa sulla Privacy si applica a **BirdNET Live** (l'**app**). L'app è sviluppata e offerta da **BirdNET-Team** (lo **sviluppatore**, **noi** o **nostro**).

## Identità dell'app e dello sviluppatore

| | |
|---|---|
| **Nome dell'app** | BirdNET Live |
| **Nome dello sviluppatore** | BirdNET-Team |
| **Contatto privacy** | [ccb-birdnet@cornell.edu](mailto:ccb-birdnet@cornell.edu) |
| **Titolare del trattamento** | Technische Universität Chemnitz, Straße der Nationen 62, 09111 Chemnitz, Germania |
| **Responsabile della protezione dei dati** | [datenschutzbeauftragter@tu-chemnitz.de](mailto:datenschutzbeauftragter@tu-chemnitz.de) · [tu-chemnitz.de/rektorat/dsb](https://www.tu-chemnitz.de/rektorat/dsb/) |

BirdNET-Team fornisce questa informativa a proprio nome. Essa spiega come BirdNET Live protegge e tratta le informazioni personali.

## Elaborazione sul Dispositivo

Tutta l'analisi audio e l'identificazione delle specie di uccelli avvengono **interamente sul tuo dispositivo**. L'app utilizza due modelli di reti neurali eseguiti localmente:

- **Classificatore audio BirdNET+** — analizza l'audio del microfono per identificare le specie di uccelli.
- **Geo-model BirdNET** — prevede quali specie sono probabili nella tua posizione e nel periodo dell'anno.

Nessun dato audio viene mai trasmesso a server esterni.

## Trattamento delle informazioni personali

BirdNET-Team non gestisce un backend dell'app e non riceve tramite BirdNET Live registrazioni, posizione, dati delle Session o altre informazioni personali. L'app non include account utente, pubblicità, analisi, tracciamento o telemetria. Elabora tuttavia audio e posizione sul dispositivo e, solo quando attivi una funzione di rete facoltativa, invia le informazioni descritte in **Servizi di Terze Parti** direttamente al fornitore indicato, oppure, solo quando ne aggiungi una e scegli di caricare, i dati delle Session descritti in **Destinazioni di caricamento** direttamente al server di chi organizza un progetto.

### Dati archiviati localmente sul tuo dispositivo:

| Tipo di dato | Scopo | Archiviazione |
|--------------|-------|---------------|
| Registrazioni audio | Identificazione degli uccelli, riproduzione, esportazione | File locali |
| Risultati di rilevamento | Specie, confidenza, timestamp | File JSON di sessione locali |
| Coordinate GPS | Geotagging dei rilevamenti, tracce Survey, previsioni del geo-model | File JSON di sessione locali |
| Metadati di sessione | Cronologia sessioni, revisione, esportazione | File JSON di sessione locali |
| Snapshot meteo (opzionale) | Cattura una tantum di temperatura, precipitazioni, vento, nuvolosità e codice meteo per sessione quando **Consenti ricerca meteo** è attivo | File JSON di sessione locali |
| Impostazioni dell'app | Preferenze utente | SharedPreferences |

Se attivi il backup del dispositivo (ad esempio il backup Android su Google Drive o il backup iCloud), il sistema operativo può includere questi dati locali nel backup, con il tuo account presso quel fornitore. Su Android il backup contiene solo il file delle impostazioni di BirdNET Live (le tue preferenze e ciò che è salvato con esse: l'ultimo nome dell'osservatore, il tuo ID di caricamento e l'identificativo del partecipante, le specie rilevate finora e i nomi dei luoghi e il meteo in cache), non Session, registrazioni o destinazioni di caricamento; disattiva **Impostazioni → Esportazione e sincronizzazione → Backup del dispositivo** per escludere anche le impostazioni.

### Dati offline integrati

Immagini, descrizioni e dati tassonomici delle specie sono **integrati nell'app** e caricati da risorse locali. Non viene effettuata alcuna richiesta di rete per le informazioni sulle specie.

## Servizi di Terze Parti

L'app può accedere alle seguenti risorse esterne. Ciascuna è controllata da un interruttore indipendente in **Impostazioni → Privacy**, e **tutti e tre sono disattivati per impostazione predefinita** su una nuova installazione. Nulla esce dal tuo dispositivo finché non lo autorizzi.

| Risorsa | Scopo | Controllato da | Inviato per ogni richiesta |
|---------|-------|----------------|----------------------------|
| Tile della mappa (OpenStreetMap Foundation) | Mappa di base per selettore di posizione, mappa live di Survey e mappa della Session | **Impostazioni → Privacy → Consenti riquadri della mappa** | Coordinate del tile `(z, x, y)`, il tuo indirizzo IP come parte della connessione di rete e lo user-agent BirdNET Live |
| Geocoding inverso (Nominatim di OpenStreetMap Foundation) | Risolvere coordinate GPS in un nome di luogo leggibile (es. “Roma, Italia”) per la visualizzazione della Session | **Impostazioni → Privacy → Consenti ricerca nome luogo** | Latitudine/longitudine della Session, il tuo indirizzo IP come parte della connessione di rete e lo user-agent BirdNET Live |
| Snapshot meteo (OpenMeteo GmbH) | Cattura una tantum delle condizioni locali (temperatura, precipitazioni, vento, nuvolosità, codice WMO) alle coordinate di registrazione e all'orario di fine | **Impostazioni → Privacy → Consenti ricerca meteo** | Latitudine/longitudine e ora di fine della Session, il tuo indirizzo IP come parte della connessione di rete e lo user-agent BirdNET Live |

Le richieste dei tile sono richieste HTTPS GET a `tile.openstreetmap.org`. Le coordinate identificano l'area della mappa visualizzata. Come ogni richiesta Internet diretta, espongono anche il tuo indirizzo IP al fornitore.

Le richieste di geocoding inverso inviano la latitudine e la longitudine della sessione a `nominatim.openstreetmap.org` via HTTPS, insieme allo user-agent BirdNET Live come richiesto dalla [Nominatim Usage Policy](https://operations.osmfoundation.org/policies/nominatim/). Il nome di luogo risolto è archiviato localmente con la sessione, così una sessione viene geocodificata una sola volta. Nessuna richiesta viene effettuata se la sessione non ha coordinate GPS o il dispositivo è offline.

Le richieste meteo inviano la latitudine/longitudine della sessione e il timestamp di fine a `api.open-meteo.com` via HTTPS, insieme allo user-agent BirdNET Live. [Open-Meteo](https://open-meteo.com/) è un servizio gratuito e non richiede né account né chiave API. Lo snapshot meteo restituito è archiviato localmente con la sessione ed è anche scritto nell'esportazione JSON, nel blocco `metadata.json` della sessione e nel report HTML.

Le richieste di nome del luogo e meteo inviano le coordinate arrotondate a due decimali (circa 1 km); la posizione esatta resta sul tuo dispositivo. Le richieste del nome del luogo inviano anche la lingua dell'app, così il nome viene restituito in quella lingua. Il meteo delle Session più vecchie di 90 giorni proviene da `archive-api.open-meteo.com`.

**Trattamento e conservazione da parte di terzi:** BirdNET-Team non gestisce questi servizi e non riceve i dati delle richieste. OpenStreetMap Foundation può trattare dati di accesso alla rete e dettagli delle richieste secondo la propria [Informativa sulla Privacy](https://osmfoundation.org/wiki/Privacy_Policy). Open-Meteo dichiara che i log della sua API gratuita possono contenere indirizzi IP e coordinate geografiche e vengono eliminati dopo 90 giorni; consulta i suoi [Termini e Privacy](https://open-meteo.com/en/terms). I fornitori possono trattare i dati in altri Paesi. I valori restituiti vengono salvati localmente nella Session e inclusi in un'esportazione solo quando la crei.

**Revoca:** puoi disattivare ciascuno dei tre servizi in qualsiasi momento da **Impostazioni → Privacy**. I nomi di luogo e gli snapshot meteo già archiviati localmente restano associati alle sessioni in cui sono stati acquisiti; elimina quelle sessioni dalla Libreria delle sessioni oppure usa **Impostazioni → Zona di pericolo → Elimina tutti i dati** per rimuovere quei dati storici.

**Nessun'altra richiesta di rete viene effettuata.** L'app funziona completamente offline.

## Collegamenti esterni

BirdNET Live include collegamenti a siti web di terze parti che puoi scegliere di aprire — per esempio le pagine **eBird**, **iNaturalist** e **Wikipedia** di una specie e il collegamento audio *«Ascolta questa specie su eBird»* nella vista della specie, oltre a collegamenti al sito del progetto BirdNET, al codice sorgente, alla guida utente e alla pagina per le donazioni nella schermata **Informazioni**. I collegamenti che escono dall'app sono contrassegnati da un'icona di collegamento esterno (↗) così da riconoscerli prima di toccarli.

Finché un collegamento è solo visualizzato non viene inviato nulla, e nessun collegamento esterno viene mai aperto automaticamente: il browser si apre solo quando lo tocchi. Il collegamento si apre allora nel browser predefinito del tuo dispositivo e lasci BirdNET Live. La destinazione è gestita da terzi ed è soggetta alla **propria** informativa sulla privacy e ai propri termini, non a questa. Tali siti possono raccogliere in modo indipendente informazioni sulla tua visita — per esempio il tuo indirizzo IP, i dettagli del dispositivo o del browser e il modo in cui interagisci con le loro pagine — e impostare i propri cookie. Non controlliamo né siamo responsabili dei contenuti o delle pratiche sui dati dei siti esterni; ti invitiamo a consultare l'informativa sulla privacy di ciascun sito.

## GPS e Posizione

L'app usa la posizione GPS per:

- **Filtro delle specie** — prevedere quali specie sono probabili nella tua posizione.
- **Modalità Survey** — registrare tracce GPS e geotaggare i rilevamenti lungo un transetto.
- **Modalità Point Count** — etichettare il luogo dell'osservazione.

I dati GPS sono archiviati localmente e inclusi nelle esportazioni solo quando condividi o esporti esplicitamente una sessione. L'accesso alla posizione richiede il tuo permesso e può essere revocato in qualsiasi momento dalle impostazioni di sistema.

Se consenti sempre l'accesso alla posizione, durante un Survey l'app registra la tua posizione anche a schermo spento o in background. Questa traccia viene archiviata localmente come tutti gli altri dati di posizione.

## Esportazione Dati

Puoi esportare i dati di sessione in più formati (Raven Selection Tables, CSV, JSON, GPX) e spuntare qualsiasi combinazione di formati contemporaneamente sotto **Impostazioni → Esportazione e sincronizzazione → Formati**; i formati selezionati vengono raggruppati in un unico ZIP insieme alle clip audio e al report HTML autonomo opzionale. Le esportazioni sono generate localmente e condivise tramite il pannello di condivisione del sistema. L'app non carica alcun dato di esportazione su server, tranne verso le destinazioni di caricamento che hai aggiunto tu stesso (vedi sotto). Le esportazioni e i caricamenti indicano anche il modello del dispositivo, la versione del sistema operativo e la versione dell'app.

Un report HTML che contiene una mappa, quando viene aperto in un browser, carica la libreria della mappa (Leaflet, da `unpkg.com`) e le tessere della mappa (da `tile.openstreetmap.org`), rivelando a questi servizi l'indirizzo IP di chi lo apre. Senza connessione a Internet il report funziona senza la mappa. Le immagini delle specie nel report vengono caricate da `birdnet.cornell.edu`, il server della tassonomia BirdNET, che in questo modo viene a conoscere anche quell'indirizzo IP e quali specie mostra il report.

## Destinazioni di caricamento

In **Impostazioni → Esportazione e sincronizzazione → Destinazioni di caricamento** puoi aggiungere la cartella WebDAV di un progetto, di solito un File Drop di Nextcloud che chi organizza il progetto ha condiviso con te come link o codice QR. Nulla viene caricato finché non aggiungi una destinazione e poi la spunti nella finestra Condividi, oppure attivi i caricamenti automatici per le Sessions ARU. I caricamenti vanno direttamente dal tuo dispositivo al server dell'organizzatore via HTTPS. BirdNET-Team non gestisce alcun server intermedio e non riceve nulla.

Un caricamento contiene lo stesso contenuto di una condivisione: il record JSON della Session (rilevazioni, orari, coordinate e, se impostati, nome dell'osservatore e del luogo), l'audio, le tabelle e il report che hai eventualmente spuntato, l'ID di caricamento del tuo dispositivo e l'identificativo del partecipante che hai inserito, se presente. La credenziale della destinazione è conservata nel portachiavi del dispositivo.

Le destinazioni sono gestite da chi organizza i progetti, non da BirdNET-Team, secondo le proprie regole di privacy e sicurezza. Chiedi all'organizzatore chi può leggere i dati e per quanto tempo vengono conservati. Sei responsabile di ciò che carichi: non inviare dati che consideri privati o confidenziali o che non puoi trasmettere. L'app non scarica né elimina mai nulla da una destinazione, ed eliminare una Session sul tuo dispositivo non rimuove le copie caricate.

## Cancellazione Dati

Le singole sessioni e le loro registrazioni possono essere eliminate dalla Libreria delle sessioni. Per cancellare dall'app le sessioni locali, le registrazioni, le note vocali, le liste di specie personalizzate, le preferenze e le cache di BirdNET Live, usa **Impostazioni → Zona di pericolo → Elimina tutti i dati**. Puoi anche cancellare lo spazio di archiviazione dell'app BirdNET Live nelle impostazioni del tuo sistema operativo o disinstallare l'app.

## Base giuridica e i tuoi diritti

BirdNET-Team non riceve dati personali tramite l'app e quindi non conserva nulla su di te che possa comunicare, rettificare o cancellare; i dati restano sul tuo dispositivo, sotto il tuo controllo. Le ricerche facoltative descritte in **Servizi di Terze Parti** e i caricamenti verso una destinazione di caricamento avvengono solo con il tuo consenso (art. 6, par. 1, lett. a) del GDPR). Puoi revocarlo in qualsiasi momento disattivando la funzione o rimuovendo la destinazione; ciò non incide sul trattamento precedente.

In base al GDPR hai il diritto di accesso, rettifica, cancellazione, limitazione del trattamento, portabilità dei dati e opposizione. Per i dati già inviati a un servizio di terze parti o a una destinazione di caricamento, rivolgiti a quel fornitore o all'organizzatore del progetto. Puoi inoltre presentare reclamo a un'autorità di controllo per la protezione dei dati, ad esempio alla [Commissaria per la protezione dei dati e la trasparenza della Sassonia](https://www.datenschutz.sachsen.de/).

## Contatti

Per domande sulla privacy: [ccb-birdnet@cornell.edu](mailto:ccb-birdnet@cornell.edu)
