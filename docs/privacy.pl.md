# Polityka prywatności BirdNET Live

**Ostatnia aktualizacja:** 7 grudnia 2026 r.

Niniejsza Polityka prywatności dotyczy **BirdNET Live** (dalej **aplikacja**). Aplikacja jest rozwijana i oferowana przez **BirdNET-Team** (dalej **deweloper** lub **my**).

## Tożsamość aplikacji i dewelopera

| | |
|---|---|
| **Nazwa aplikacji** | BirdNET Live |
| **Nazwa dewelopera** | BirdNET-Team |
| **Kontakt w sprawach prywatności** | [ccb-birdnet@cornell.edu](mailto:ccb-birdnet@cornell.edu) |
| **Administrator danych** | Technische Universität Chemnitz, Straße der Nationen 62, 09111 Chemnitz, Niemcy |
| **Inspektor ochrony danych** | [datenschutzbeauftragter@tu-chemnitz.de](mailto:datenschutzbeauftragter@tu-chemnitz.de) · [tu-chemnitz.de/rektorat/dsb](https://www.tu-chemnitz.de/rektorat/dsb/) |

BirdNET-Team udostępnia tę politykę we własnym imieniu. Wyjaśnia ona, jak BirdNET Live chroni i przetwarza dane osobowe.

## Przetwarzanie na urządzeniu

Cała analiza dźwięku i identyfikacja gatunków ptaków odbywają się **w całości na Twoim urządzeniu**. Aplikacja korzysta z dwóch modeli sieci neuronowych działających lokalnie:

- **Klasyfikator dźwięku BirdNET+** — analizuje dźwięk z mikrofonu, aby identyfikować gatunki ptaków.
- **Geomodel BirdNET** — przewiduje, które gatunki są prawdopodobne w Twojej lokalizacji i porze roku.

Żadne dane dźwiękowe nigdy nie są przesyłane na zewnętrzne serwery.

## Przetwarzanie danych osobowych

BirdNET-Team nie prowadzi zaplecza serwerowego aplikacji i nie otrzymuje za pośrednictwem BirdNET Live Twoich nagrań, lokalizacji, danych Session ani innych danych osobowych. Aplikacja nie ma kont użytkowników, reklam, analityki, śledzenia ani telemetrii. Przetwarza jednak dźwięk i lokalizację na Twoim urządzeniu, a tylko po włączeniu opcjonalnej funkcji sieciowej wysyła informacje opisane w sekcji **Zasoby zewnętrzne** bezpośrednio do wskazanego dostawcy zewnętrznego lub, tylko gdy dodasz takie miejsce i zdecydujesz się przesłać dane, dane Session opisane w sekcji **Miejsca docelowe przesyłania** bezpośrednio na serwer organizatora projektu.

### Dane przechowywane lokalnie na Twoim urządzeniu:

| Rodzaj danych | Cel | Miejsce przechowywania |
|---------------|-----|------------------------|
| Nagrania audio | Identyfikacja ptaków, odtwarzanie, eksport | Pliki lokalne |
| Wyniki detekcji | Gatunki, pewność, znaczniki czasu | Lokalne pliki JSON sesji |
| Współrzędne GPS | Geotagowanie detekcji, trasy Survey, przewidywania geomodelu | Lokalne pliki JSON sesji |
| Metadane sesji | Historia sesji, przegląd, eksport | Lokalne pliki JSON sesji |
| Migawka pogody (opcjonalnie) | Jednorazowy zapis temperatury, opadów, wiatru, zachmurzenia i kodu pogody na sesję, gdy **Zezwalaj na pobieranie pogody** jest włączone | Lokalne pliki JSON sesji |
| Ustawienia aplikacji | Preferencje użytkownika | SharedPreferences |

Jeśli korzystasz z kopii zapasowej urządzenia (np. kopii zapasowej Androida na Dysku Google lub kopii w iCloud), system operacyjny może dołączyć te lokalne dane do kopii zapasowej na Twoim koncie u tego dostawcy. W Androidzie kopia zapasowa zawiera tylko plik ustawień BirdNET Live (Twoje preferencje i to, co jest z nimi zapisane: ostatnia nazwa obserwatora, Twój identyfikator przesyłania i identyfikator uczestnika, dotychczas wykryte gatunki oraz zapamiętane nazwy miejsc i pogoda), bez Session, nagrań i miejsc docelowych przesyłania; wyłącz opcję **Ustawienia → Eksport i synchronizacja → Kopia zapasowa urządzenia**, aby pominąć także ustawienia.

### Dołączone dane offline

Zdjęcia gatunków, opisy i dane taksonomiczne są **dołączone do aplikacji** i ładowane z lokalnych zasobów. Nie są wykonywane żadne żądania sieciowe w celu pobrania informacji o gatunkach.

## Zasoby zewnętrzne

Aplikacja może uzyskiwać dostęp do następujących zasobów zewnętrznych. Każdy zasób jest kontrolowany przez niezależny przełącznik w **Ustawienia → Prywatność**, a **wszystkie trzy są domyślnie wyłączone** przy nowej instalacji. Nic nie opuszcza Twojego urządzenia, dopóki nie wyrazisz zgody.

| Zasób | Cel | Kontrolowany przez | Wysyłane w każdym żądaniu |
|-------|-----|--------------------|---------------------------|
| Kafelki mapy (OpenStreetMap Foundation) | Mapa podkładowa dla wyboru lokalizacji, mapy na żywo Survey i mapy Session | **Ustawienia → Prywatność → Zezwalaj na kafelki mapy** | Współrzędne kafelka `(z, x, y)`, Twój adres IP jako część połączenia sieciowego i user-agent BirdNET Live |
| Odwrotne geokodowanie (Nominatim fundacji OpenStreetMap Foundation) | Zamiana współrzędnych GPS na czytelną nazwę miejsca (np. „Berlin, Niemcy”) do wyświetlenia Session | **Ustawienia → Prywatność → Zezwalaj na wyszukiwanie nazw miejsc** | Szerokość/długość geograficzna Session, Twój adres IP jako część połączenia sieciowego i user-agent BirdNET Live |
| Migawka pogody (OpenMeteo GmbH) | Jednorazowy zapis lokalnych warunków (temperatura, opady, wiatr, zachmurzenie, kod WMO) we współrzędnych nagrania i czasie zakończenia | **Ustawienia → Prywatność → Zezwalaj na pobieranie pogody** | Szerokość/długość geograficzna i czas zakończenia Session, Twój adres IP jako część połączenia sieciowego i user-agent BirdNET Live |

Żądania kafelków mapy to żądania HTTPS GET do `tile.openstreetmap.org`. Współrzędne kafelka określają oglądany obszar mapy. Jak każde bezpośrednie żądanie internetowe ujawniają też dostawcy Twój adres IP.

Żądania odwrotnego geokodowania wysyłają szerokość i długość geograficzną sesji do `nominatim.openstreetmap.org` przez HTTPS, wraz z user-agentem BirdNET Live zgodnie z [Zasadami korzystania z Nominatim](https://operations.osmfoundation.org/policies/nominatim/). Rozpoznana nazwa miejsca jest zapisywana lokalnie z sesją, więc każda sesja jest geokodowana tylko raz. Żadne żądanie nie jest wysyłane, jeśli sesja nie ma współrzędnych GPS lub urządzenie jest offline.

Żądania pogody wysyłają szerokość/długość geograficzną sesji i znacznik czasu zakończenia do `api.open-meteo.com` przez HTTPS, wraz z user-agentem BirdNET Live. [Open-Meteo](https://open-meteo.com/) to bezpłatna usługa, która nie wymaga konta ani klucza API. Zwrócona migawka pogody jest zapisywana lokalnie z sesją, a także zapisywana w eksporcie JSON, bloku `metadata.json` sesji oraz raporcie HTML.

Zapytania o nazwę miejsca i pogodę wysyłają współrzędne zaokrąglone do dwóch miejsc po przecinku (ok. 1 km); dokładna pozycja pozostaje na Twoim urządzeniu. Zapytania o nazwę miejsca wysyłają też język aplikacji, aby nazwa wróciła w tym języku. Pogoda dla Session starszych niż 90 dni pochodzi z `archive-api.open-meteo.com`.

**Przetwarzanie i przechowywanie przez strony trzecie:** BirdNET-Team nie obsługuje tych usług ani nie otrzymuje danych z ich żądań. OpenStreetMap Foundation może przetwarzać dane dostępu do sieci i szczegóły żądań zgodnie ze swoją [Polityką prywatności](https://osmfoundation.org/wiki/Privacy_Policy). Open-Meteo podaje, że logi bezpłatnego API mogą zawierać adresy IP i współrzędne geograficzne i są usuwane po 90 dniach; zobacz [Warunki i Prywatność](https://open-meteo.com/en/terms). Dostawcy mogą przetwarzać dane w innych krajach. Zwrócone wartości są zapisywane lokalnie w Session i trafiają do eksportu tylko wtedy, gdy go utworzysz.

**Wycofanie zgody:** każdą z trzech usług możesz wyłączyć w dowolnym momencie w **Ustawienia → Prywatność**. Zapisane już lokalnie nazwy miejsc i migawki pogody pozostają dołączone do sesji, w których zostały zarejestrowane; usuń te sesje z Biblioteki sesji lub użyj **Ustawienia → Strefa zagrożenia → Wyczyść wszystkie dane**, aby usunąć te dane historyczne.

**Nie są wykonywane żadne inne żądania sieciowe.** Aplikacja działa w pełni offline.

## Linki zewnętrzne

BirdNET Live zawiera linki do witryn stron trzecich, które możesz otworzyć — na przykład strony **eBird**, **iNaturalist** i **Wikipedia** danego gatunku oraz link audio *„Posłuchaj tego gatunku na eBird”* w widoku gatunku, a także linki do witryny projektu BirdNET, kodu źródłowego, przewodnika użytkownika i strony darowizn na ekranie **O aplikacji**. Linki, które opuszczają aplikację, są oznaczone ikoną linku zewnętrznego (↗), abyś rozpoznał je przed dotknięciem.

Dopóki link jest tylko wyświetlany, nic nie jest wysyłane, i żaden link zewnętrzny nigdy nie otwiera się automatycznie — przeglądarka otwiera się dopiero, gdy go dotkniesz. Link otwiera się wtedy w domyślnej przeglądarce Twojego urządzenia i opuszczasz BirdNET Live. Miejsce docelowe jest prowadzone przez stronę trzecią i podlega **jej własnej** polityce prywatności i regulaminowi, a nie niniejszym. Takie witryny mogą niezależnie zbierać informacje o Twojej wizycie — na przykład Twój adres IP, dane urządzenia lub przeglądarki oraz sposób, w jaki korzystasz z ich stron — i ustawiać własne pliki cookie. Nie kontrolujemy treści ani praktyk dotyczących danych witryn zewnętrznych i nie ponosimy za nie odpowiedzialności; zapoznaj się z polityką prywatności każdej witryny.

## GPS i lokalizacja

Aplikacja używa lokalizacji GPS do:

- **Filtrowania gatunków** — przewidywania, które gatunki są prawdopodobne w Twojej lokalizacji.
- **Trybu Survey** — rejestrowania tras GPS i geotagowania detekcji wzdłuż transektu.
- **Trybu Point Count** — oznaczania miejsca obserwacji.

Dane GPS są przechowywane lokalnie i dołączane do eksportów tylko wtedy, gdy jawnie udostępnisz lub wyeksportujesz sesję. Dostęp do lokalizacji wymaga Twojej zgody i można go cofnąć w dowolnym momencie w ustawieniach systemu.

Jeśli zezwolisz na dostęp do lokalizacji przez cały czas, aplikacja podczas trybu Survey rejestruje Twoją pozycję także przy wyłączonym ekranie lub w tle. Ta trasa jest przechowywana lokalnie, tak jak wszystkie inne dane lokalizacji.

## Eksport danych

Dane sesji możesz eksportować w wielu formatach (Raven Selection Tables, CSV, JSON, GPX) i w **Ustawienia → Eksport i synchronizacja → Formaty** zaznaczyć dowolną kombinację formatów naraz; wybrane formaty są pakowane razem do jednego pliku ZIP obok klipów audio i opcjonalnego samodzielnego raportu HTML. Eksporty są generowane lokalnie i udostępniane przez systemowy panel udostępniania. Aplikacja nie przesyła danych eksportu na żaden serwer, z wyjątkiem miejsc docelowych przesyłania, które dodasz samodzielnie (zobacz poniżej). Eksporty i przesyłane pliki podają też model urządzenia, wersję systemu operacyjnego i wersję aplikacji.

Raport HTML zawierający mapę po otwarciu w przeglądarce wczytuje bibliotekę map (Leaflet z `unpkg.com`) i kafelki mapy (z `tile.openstreetmap.org`), przez co te usługi poznają adres IP osoby, która go otwiera. Bez połączenia z internetem raport działa bez mapy. Zdjęcia gatunków w raporcie są wczytywane z `birdnet.cornell.edu`, serwera taksonomii BirdNET, który w ten sposób również poznaje ten adres IP oraz gatunki pokazane w raporcie.

## Miejsca docelowe przesyłania

W **Ustawienia → Eksport i synchronizacja → Miejsca docelowe przesyłania** możesz dodać folder WebDAV projektu, zazwyczaj Nextcloud File Drop, który organizator projektu udostępnił Ci jako link lub kod QR. Nic nie jest przesyłane, dopóki nie dodasz miejsca docelowego i nie zaznaczysz go w oknie dialogowym Udostępnij lub nie włączysz automatycznego przesyłania Sessions ARU. Przesłania trafiają prosto z Twojego urządzenia na serwer organizatora przez HTTPS. BirdNET-Team nie prowadzi żadnego serwera pośredniczącego i nic nie otrzymuje.

Przesłanie zawiera tę samą treść co Udostępnienie: rekord JSON Session (wykrycia, czasy, współrzędne oraz nazwy obserwatora i miejsca, jeśli je ustawiono), zaznaczone przez Ciebie dźwięk, tabele i raport, identyfikator przesyłania Twojego urządzenia oraz wprowadzony przez Ciebie identyfikator uczestnika, jeśli go podano. Dane logowania do miejsca docelowego są przechowywane w pęku kluczy urządzenia.

Miejsca docelowe są prowadzone przez organizatorów projektów, nie przez BirdNET-Team, według ich własnych zasad prywatności i bezpieczeństwa. Zapytaj organizatora, kto może odczytać dane i jak długo są przechowywane. Odpowiadasz za to, co przesyłasz: nie wysyłaj danych, które uważasz za prywatne lub poufne albo których nie możesz przekazywać dalej. Aplikacja nigdy niczego nie pobiera ani nie usuwa z miejsca docelowego, a usunięcie Session na Twoim urządzeniu nie usuwa przesłanych kopii.

## Usuwanie danych

Pojedyncze sesje i ich nagrania można usunąć z Biblioteki sesji. Aby z poziomu aplikacji wymazać lokalne sesje, nagrania, notatki głosowe, niestandardowe listy gatunków, preferencje i pamięci podręczne BirdNET Live, użyj **Ustawienia → Strefa zagrożenia → Wyczyść wszystkie dane**. Możesz też wyczyścić pamięć aplikacji BirdNET Live w ustawieniach systemu operacyjnego lub odinstalować aplikację.

## Podstawa prawna i Twoje prawa

BirdNET-Team nie otrzymuje za pośrednictwem aplikacji żadnych danych osobowych, nie przechowuje więc o Tobie niczego, co mógłby udostępnić, sprostować lub usunąć; dane pozostają na Twoim urządzeniu, pod Twoją kontrolą. Opcjonalne zapytania opisane w części **Zasoby zewnętrzne** oraz przesyłanie do miejsca docelowego odbywają się wyłącznie za Twoją zgodą (art. 6 ust. 1 lit. a RODO). Możesz ją wycofać w dowolnej chwili, wyłączając funkcję lub usuwając miejsce docelowe; nie wpływa to na wcześniejsze przetwarzanie.

Na podstawie RODO masz prawo dostępu do danych, ich sprostowania, usunięcia, ograniczenia przetwarzania, przenoszenia danych oraz sprzeciwu. W sprawie danych już wysłanych do usługi zewnętrznej lub miejsca docelowego skontaktuj się z tym dostawcą lub organizatorem projektu. Możesz też wnieść skargę do organu nadzorczego ds. ochrony danych, na przykład do [Saksońskiej Pełnomocniczki ds. Ochrony Danych i Przejrzystości](https://www.datenschutz.sachsen.de/).

## Kontakt

W sprawach dotyczących prywatności: [ccb-birdnet@cornell.edu](mailto:ccb-birdnet@cornell.edu)
