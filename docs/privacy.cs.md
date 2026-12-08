# Zásady ochrany osobních údajů pro BirdNET Live

**Poslední aktualizace:** 7. prosince 2026

Tyto zásady ochrany osobních údajů se vztahují na **BirdNET Live** (dále jen **aplikace**). Aplikaci vyvíjí a nabízí **BirdNET-Team** (dále jen **vývojář** nebo **my**).

## Identita aplikace a vývojáře

| | |
|---|---|
| **Název aplikace** | BirdNET Live |
| **Název vývojáře** | BirdNET-Team |
| **Kontakt pro ochranu soukromí** | [ccb-birdnet@cornell.edu](mailto:ccb-birdnet@cornell.edu) |
| **Správce** | Technische Universität Chemnitz, Straße der Nationen 62, 09111 Chemnitz, Německo |
| **Pověřenec pro ochranu osobních údajů** | [datenschutzbeauftragter@tu-chemnitz.de](mailto:datenschutzbeauftragter@tu-chemnitz.de) · [tu-chemnitz.de/rektorat/dsb](https://www.tu-chemnitz.de/rektorat/dsb/) |

BirdNET-Team poskytuje tyto zásady vlastním jménem. Vysvětlují, jak BirdNET Live chrání osobní údaje a nakládá s nimi.

## Zpracování na zařízení

Veškerá analýza zvuku a identifikace ptačích druhů probíhá **zcela ve vašem zařízení**. Aplikace využívá dva modely neuronových sítí spouštěné lokálně:

- **Zvukový klasifikátor BirdNET+** — analyzuje zvuk z mikrofonu a identifikuje ptačí druhy.
- **Geomodel BirdNET** — předpovídá, jaké druhy se s největší pravděpodobností vyskytují ve vaší lokalitě a v daném ročním období.

Žádná zvuková data nejsou nikdy přenášena na externí servery.

## Nakládání s osobními údaji

BirdNET-Team neprovozuje backend aplikace a prostřednictvím BirdNET Live nepřijímá vaše nahrávky, polohu, data Session ani jiné osobní údaje. Aplikace nemá uživatelské účty, reklamu, analytiku, sledování ani telemetrii. Zvuk a polohu zpracovává ve vašem zařízení a pouze po zapnutí volitelné síťové funkce odešle údaje popsané v části **Externí zdroje** přímo uvedenému poskytovateli třetí strany, nebo – pouze pokud nějaký cíl přidáte a rozhodnete se nahrávat – data Session popsaná v části **Cíle odesílání** přímo na server organizátora projektu.

### Data uložená lokálně ve vašem zařízení:

| Typ dat | Účel | Úložiště |
|-----------|---------|---------|
| Zvukové nahrávky | Identifikace ptáků, přehrávání, export | Lokální soubory |
| Výsledky detekce | Druhy, spolehlivost, časové značky | Lokální JSON soubory Sessions |
| GPS souřadnice | Geotagging detekcí, trasy Survey, geomodel | Lokální JSON soubory Sessions |
| Metadata Session | Historie, kontrola, export | Lokální JSON soubory Sessions |
| Snapshot počasí (volitelný) | Jednorázový záznam teploty, srážek, větru, oblačnosti a kódu počasí na Session, když je **Povolit načítání počasí** zapnuto | Lokální JSON soubory Sessions |
| Nastavení | Uživatelské předvolby | SharedPreferences |

Pokud používáte zálohování zařízení (například zálohu Androidu na Disk Google nebo zálohu na iCloud), může operační systém tato lokální data zahrnout do zálohy pod vaším účtem u daného poskytovatele. V Androidu záloha obsahuje pouze soubor s nastavením BirdNET Live (vaše nastavení a to, co je uloženo s nimi: poslední jméno pozorovatele, vaše ID pro nahrávání a identifikátor účastníka, dosud zjištěné druhy a uložené názvy míst a počasí), nikoli Session, nahrávky ani cíle nahrávání; vypnutím volby **Nastavení → Export a synchronizace → Záloha zařízení** z ní vyloučíte i nastavení.

### Přibalená offline data

Obrázky druhů, popisy a taxonomická data jsou **přibalena v aplikaci** a načítají se z lokálních souborů. Pro informace o druzích nejsou prováděny žádné síťové požadavky.

## Externí zdroje

Aplikace může přistupovat k následujícím externím zdrojům. Každý zdroj je gatovaný nezávislým přepínačem v **Nastavení → Soukromí**, a **všechny tři jsou při čisté instalaci standardně vypnuté**. Nic neopustí vaše zařízení, dokud to neschválíte.

| Zdroj | Účel | Přepínač | Odesíláno v každé žádosti |
|-------|------|----------|---------------------------|
| Mapové dlaždice (OpenStreetMap Foundation) | Základní mapa pro výběr polohy, živou mapu Survey a mapu Session | **Nastavení → Soukromí → Povolit mapové dlaždice** | Souřadnice dlaždice `(z, x, y)`, vaše IP adresa jako součást síťového spojení a user-agent BirdNET Live |
| Reverzní geokódování (Nominatim nadace OpenStreetMap Foundation) | Převod GPS souřadnic na název místa (např. „Berlín, Německo“) | **Nastavení → Soukromí → Povolit vyhledávání názvů míst** | Zeměpisná šířka/délka Session, vaše IP adresa jako součást síťového spojení a user-agent BirdNET Live |
| Snapshot počasí (OpenMeteo GmbH) | Jednorázové zachycení lokálních podmínek (teplota, srážky, vítr, oblačnost, kód počasí WMO) na souřadnicích a koncovém čase | **Nastavení → Soukromí → Povolit načítání počasí** | Zeměpisná šířka/délka a koncový čas Session, vaše IP adresa jako součást síťového spojení a user-agent BirdNET Live |

Požadavky na mapové dlaždice jsou HTTPS GET na `tile.openstreetmap.org`. Souřadnice dlaždic určují zobrazenou oblast mapy. Jako každý přímý internetový požadavek také zpřístupní poskytovateli vaši IP adresu.

Reverzní geokódování odesílá lat/lon Session na `nominatim.openstreetmap.org` přes HTTPS spolu s user-agentem BirdNET Live dle [Pravidel užívání Nominatim](https://operations.osmfoundation.org/policies/nominatim/). Výsledný název místa je uložen lokálně se Session, takže se každá Session geokóduje pouze jednou.

Požadavky na počasí odesílají lat/lon Session a koncový čas na `api.open-meteo.com` přes HTTPS s user-agentem BirdNET Live. [Open-Meteo](https://open-meteo.com/) je bezplatná služba a nevyžaduje účet ani API klíč. Výsledný snapshot počasí je uložen lokálně se Session a také zapsán do JSON exportu, bloku `metadata.json` dané Session a HTML reportu.

Požadavky na název místa a počasí odesílají souřadnice zaokrouhlené na dvě desetinná místa (asi 1 km); přesná poloha zůstává ve vašem zařízení. Požadavky na název místa odesílají také jazyk aplikace, aby se název vrátil v tomto jazyce. Počasí pro Session starší než 90 dní pochází z `archive-api.open-meteo.com`.

**Zpracování a uchovávání třetími stranami:** BirdNET-Team tyto služby neprovozuje a nepřijímá data z jejich požadavků. OpenStreetMap Foundation může zpracovávat údaje o přístupu k síti a podrobnosti požadavků podle svých [zásad ochrany osobních údajů](https://osmfoundation.org/wiki/Privacy_Policy). Open-Meteo uvádí, že protokoly bezplatného API mohou obsahovat IP adresy a zeměpisné souřadnice a jsou po 90 dnech smazány; viz [Podmínky a soukromí](https://open-meteo.com/en/terms). Poskytovatelé mohou údaje zpracovávat v jiných zemích. Vrácené hodnoty se uloží lokálně do Session a do exportu se dostanou pouze tehdy, když jej vytvoříte.

**Odvolání:** kteroukoli ze tří služeb můžete kdykoliv vypnout v **Nastavení → Soukromí**. Již uložené názvy míst a snapshoty počasí zůstávají u Sessions, kde byly zachyceny. Tato historická data odstraníte smazáním dotčených Sessions v Knihovně Sessions nebo pomocí **Nastavení → Nebezpečná zóna → Smazat všechna data**.

**Žádné další síťové požadavky se neprovádějí.** Aplikace funguje plně offline.

## Externí odkazy

BirdNET Live obsahuje odkazy na webové stránky třetích stran, které můžete otevřít — například stránky druhu na **eBird**, **iNaturalist** a **Wikipedii** a zvukový odkaz *„Poslechněte si tento druh na eBird“* v zobrazení druhu, dále odkazy na web projektu BirdNET, zdrojový kód, uživatelskou příručku a stránku pro dary v obrazovce **O aplikaci**. Odkazy, které opouštějí aplikaci, jsou označeny ikonou externího odkazu (↗), abyste je před klepnutím poznali.

Dokud je odkaz pouze zobrazen, nic se neodesílá a žádný externí odkaz se nikdy neotevře automaticky — prohlížeč se otevře, až když na něj klepnete. Odkaz se poté otevře ve výchozím prohlížeči vašeho zařízení a opustíte BirdNET Live. Cílový web provozuje třetí strana a řídí se **jejími vlastními** zásadami ochrany soukromí a podmínkami, nikoli těmito. Takové weby mohou nezávisle shromažďovat informace o vaší návštěvě — například vaši IP adresu, údaje o zařízení či prohlížeči a způsob, jakým jejich stránky používáte — a mohou nastavovat vlastní soubory cookie. Obsah ani nakládání s daty externích webů nemáme pod kontrolou a neneseme za ně odpovědnost; přečtěte si prosím zásady ochrany soukromí každého webu.

## GPS a Poloha

Aplikace používá polohu GPS pro:

- **Filtrování druhů** — předpověď, které druhy se pravděpodobně vyskytují ve vaší lokalitě.
- **Režim Survey** — záznam GPS tras a geotagging detekcí podél transektu.
- **Režim Point Count** — označení místa pozorování.

Data GPS jsou uložena lokálně a do exportů jsou zahrnuta pouze tehdy, když Session výslovně sdílíte nebo exportujete. Přístup k poloze vyžaduje vaše povolení a lze jej kdykoliv odvolat v nastavení systému.

Pokud povolíte přístup k poloze vždy, aplikace během režimu Survey zaznamenává vaši polohu i při vypnuté obrazovce nebo na pozadí. Tato trasa se ukládá lokálně jako všechna ostatní data o poloze.

## Export dat

Data Session lze exportovat ve více formátech (Raven Selection Tables, CSV, JSON, GPX); pod **Nastavení → Export a synchronizace → Formáty** můžete zaškrtnout libovolnou kombinaci formátů naráz. Vybrané formáty jsou sbaleny do jediného ZIPu spolu s audio klipy a volitelným samostatným HTML reportem. Exporty se generují lokálně a sdílejí přes systémový panel sdílení. Aplikace nenahrává žádná exportovaná data na server, s výjimkou cílů nahrávání, které jste si sami přidali (viz níže). Exporty a nahrání uvádějí také model zařízení, verzi operačního systému a verzi aplikace.

HTML report s mapou při otevření v prohlížeči načte mapovou knihovnu (Leaflet z `unpkg.com`) a mapové dlaždice (z `tile.openstreetmap.org`), čímž se těmto službám odhalí IP adresa toho, kdo report otevře. Bez připojení k internetu report funguje bez mapy. Obrázky druhů v reportu se načítají z `birdnet.cornell.edu`, taxonomického serveru BirdNET, který se tak rovněž dozví tuto IP adresu a to, které druhy report zobrazuje.

## Cíle nahrávání

V **Nastavení → Export a synchronizace → Cíle odesílání** můžete přidat složku WebDAV projektu, obvykle Nextcloud File Drop, který s vámi organizátor projektu sdílel jako odkaz nebo QR kód. Nic se nenahraje, dokud cíl nepřidáte a poté ho nezaškrtnete v dialogu Sdílet nebo nezapnete automatické nahrávání pro ARU Sessions. Nahrání jdou přímo z vašeho zařízení na server organizátora přes HTTPS. BirdNET-Team mezi nimi neprovozuje žádný server a nic nepřijímá.

Nahrání obsahuje stejný obsah jako Sdílení: záznam JSON dané Session (detekce, časy, souřadnice a jméno pozorovatele a název místa, jsou-li nastaveny), zvuk, tabulky a zprávu, které jste zaškrtli, ID pro nahrávání vašeho zařízení a identifikátor účastníka, pokud jste nějaký zadali. Přihlašovací údaje k cíli jsou uloženy v klíčence zařízení.

Cíle provozují organizátoři projektů, nikoli BirdNET-Team, podle vlastních pravidel ochrany soukromí a zabezpečení. Zeptejte se organizátora, kdo může data číst a jak dlouho jsou uchovávána. Za to, co nahráváte, odpovídáte vy: neodesílejte data, která považujete za soukromá nebo důvěrná nebo která nesmíte předávat dál. Aplikace z cíle nikdy nic nestahuje ani nemaže a smazání Session ve vašem zařízení neodstraní nahrané kopie.

## Smazání dat

Jednotlivé Sessions a jejich nahrávky lze odstranit v Knihovně Sessions. Pro místní vymazání Sessions, nahrávek, hlasových poznámek, vlastních seznamů druhů, nastavení a mezipamětí BirdNET Live přímo v aplikaci použijte **Nastavení → Nebezpečná zóna → Smazat všechna data**. Úložiště aplikace BirdNET Live můžete také vymazat v nastavení operačního systému nebo aplikaci odinstalovat.

## Právní základ a vaše práva

BirdNET-Team prostřednictvím aplikace nezískává žádné osobní údaje, a proto o vás neuchovává nic, co by mohl zpřístupnit, opravit nebo vymazat; data zůstávají ve vašem zařízení pod vaší kontrolou. Volitelné dotazy uvedené v části **Externí zdroje** a nahrávání do cíle nahrávání probíhají pouze s vaším souhlasem (čl. 6 odst. 1 písm. a) GDPR). Souhlas můžete kdykoli odvolat vypnutím funkce nebo odebráním cíle; dřívější zpracování tím není dotčeno.

Podle GDPR máte právo na přístup, opravu, výmaz, omezení zpracování, přenositelnost údajů a právo vznést námitku. Ohledně dat, která již byla odeslána službě třetí strany nebo do cíle nahrávání, se obraťte na příslušného poskytovatele nebo organizátora projektu. Můžete také podat stížnost u dozorového úřadu pro ochranu osobních údajů, například u [saské pověřenkyně pro ochranu údajů a transparentnost](https://www.datenschutz.sachsen.de/).

## Kontakt

Otázky ohledně soukromí: [ccb-birdnet@cornell.edu](mailto:ccb-birdnet@cornell.edu)
