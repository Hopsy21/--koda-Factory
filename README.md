<p align="center"><img src="docs/loga/dpmt_logo.svg" height="130" alt="DPMT, Dopravní podnik města Těsto"></p>

# Rys Auto Factory

**Fanouškovská hra pro Android z vymyšleného českého města trolejbusů.**
Verze 1.5.0 · Godot 4.3 · čeština · hra je stále ve vývoji, vydání je plánované během roku 2027

> Neoficiální fanouškovská hra. Nesouvisí se společností Škoda Auto ani s Českými drahami. Hra se dřív jmenovala Škoda Auto Factory.

![Vozovna trolejbusů](docs/vozovna.jpg)

Jsi řidič nebo řidička v Těstě. Ráno přijdeš do vozovny, vezmeš si vůz a vyjedeš na linku. Večer se vrátíš nočním spojem domů do Hradějčína. Mezitím můžeš opravovat auta v dílně, projít se jedoucím vlakem nebo si povídat s kamarády. Všechno vidíš z první osoby a jedna vteřina je jedna herní minuta.

| | |
|---|---|
| ![Vlak v Kamenici](docs/vlak.jpg) | ![T89 Zkušební](docs/t89.jpg) |
| Vlak v Kamenici | Zrezlý prototyp T89 |
| ![Staré Město](docs/stare_mesto.jpg) | ![Velký kruhák](docs/kruhak.jpg) |
| Dlažba ve Starém Městě | Velký kruhák |
| ![Telefon](docs/telefon.jpg) | ![Zima](docs/zima.jpg) |
| Telefon s aplikacemi | Zima v Těstě |

## Co se dá dělat

- řídit auta, autobusy a trolejbusy a chodit uvnitř vozů
- vozit cestující, kteří si pípnou lístek a zmáčknou STOP
- stavět a opravovat vozy díl po dílu, vyměnit i motor
- jezdit vlakem podle jízdního řádu a projít ho celý
- volat a psát šéfovi, dispečinku a kamarádům
- bourat: plech se mačká, skla se tříští, motor může hořet
- vyrobit si vlastní reklamy a polepy na vozy
- nakupovat, vydělávat, bydlet a spát ve vlastním domku

## Kocour a Rys

<p><img src="docs/loga/kocour.png" height="90" alt="Kocour"> &nbsp; <img src="docs/loga/rys.png" height="90" alt="Rys"></p>

Vozy vyrábí vymyšlená automobilka z Těsta. Do roku 1989 se jmenovala **Kocour**, od roku 1990 je to **Rys**. Celou historii najdeš na tabuli v hale.

![Tabule s historií v hale](docs/historie.jpg)

## Vozy

| Osobní auta | Autobusy | Trolejbusy |
|---|---|---|
| Zeta 120 (1984) | 706 Oblouk | T9 Jiskra |
| Lux (1985) | P20 | 20T, kloubový |
| Carosa 12 (1986) | Century2000 (2001) | Zaks 1.0 (1988), kloubový |
| Zetax 220 (1988) | City 10 (2012) | Zaks 2.0 (1990), kloubový |
| Lux 2.0 (1990) | City 18 (2012), kloubový | City (2012), trolej i baterie, tvůj vůz č. 25 |
| Lux Limousine (1995) | | T89 Zkušební (1989), kloubový |
| Lux 2000 (2000) | | |

## Linky

| Linka | Trasa |
|---|---|
| 1 | Nádraží – Náves – Sídliště – Továrna |
| 2 | Nádraží – Továrna – Činžáky – Trolejbusová čtvrť |
| 3 | Nádraží – Náves – Sídliště |
| 4 | Továrna – Sídliště – Náves |
| 5 | Trolejbusová čtvrť – Činžáky – Sídliště – Náves – Nádraží |
| 6 | Továrna – Nádraží – Offroad – Derby aréna – Vrakoviště |
| 7 | Továrna – Činžáky – Trolejbusová čtvrť – Nové sídliště – Náměstí – Jižní točna |
| 8 | Trolejbusová čtvrť – Činžáky – Továrna – Sídliště – Náves – Staré Město |
| 9 | Nádraží – Náves – Staré Město – Baráčky |
| 10 | Trolejbusová čtvrť – Činžáky – Továrna – Sídliště – Staré Město – Baráčky |
| 11 | Nádraží – Náves – Staré Město – Baráčky – Bohumín, náves |
| 24 | Velký kruhák – Květinová – Jižní točna – Náměstí – Nové sídliště – Trolejbusová čtvrť – Činžáky – Továrna – Vozovna – U Komína – Nádraží – U Lomu – Offroad – Derby aréna – Vrakoviště – Benzinka |
| 90 | noční spoj mezi Těstem a Hradějčínem |
| 94 | ranní spoj z Kamenice k vozovně |
| A1 | Nádraží – Kamenice – Hradějčín |
| NB | náhradní autobus po nehodě na trati |

## Železnice

<img src="docs/loga/tdr_logo.svg" height="70" alt="Těstské dráhy">

Kolem celé mapy vede dvoukolejná trať s trolejí, na severu je další rovná trať. Prvních osm vlaků půjčily Těstským drahám České dráhy. Během hry je Těstské dráhy jeden po druhém převezmou a přelakují na červenou. Kdo vlak provozuje, je vidět v jízdních řádech.

![Vlak v nátěru Těstských drah](docs/natery.jpg)

Po kolejích jezdí rychlíky, osobní vlaky i spěšný vlak se Syslem. Mají výhybky, návěstidla, přejezdy se závorami, rozhlas a LED tabule se zpožděním. Srážka na přejezdu způsobí zpoždění a po těžké nehodě vlak vykolejí.

Ve stanicích vlaky otevírají dveře. Stačí vejít a jízdenka za 40 Kč se strhne sama. Uvnitř sedí a chodí cestující. V den 20 přijde den D: půjčené soupravy skončí a nahradí je nové vlaky Blesk, Bručoun, Křeček a Cvrček, i s jídelním a lůžkovým vozem.

![Blesk Těstských drah](docs/nove_vlaky.jpg)
![Jídelní vůz](docs/jidelni_vuz.jpg)

## Telefon

![Síť Trolejka](docs/trolejka.jpg)

Sedmnáct aplikací: Telefon, Zprávy, Moje jízda, Jízdní řády, Do práce, Domů, Mapa, Moje vozy, Trolejka (sociální síť), Foťák, Galerie, Trolejhad, Budík, Peněženka, Počasí, Svítilna a Noviny. Zprávy píšeš vlastními slovy a kamarádi, dispečink i šéf ti odpoví.

Těstské noviny vycházejí každý den. Píše se v nich o městě, dopravě, železnici a změnách dopravce.

![Těstské noviny](docs/noviny.jpg)

## Svět a počasí

Těsto, Staré Město, Trolejbusová čtvrť, Nové sídliště, Baráčky, Velký kruhák, Bohumín, Kamenice a Hradějčín, k tomu dílny, vozovna, offroad, derby aréna, vrakoviště a zkušební plocha s nárazovou zdí. Střídá se den a noc i roční období. V zimě je sníh, námraza na trolejích a jezdí pluh.

## Ovládání

| Na telefonu | |
|---|---|
| Chůze | joystick vlevo |
| Rozhlížení | tažení prstem vpravo |
| Dveře a díly | namiř křížkem a použij tlačítko |
| Řízení | šipky vlevo, plyn a brzda vpravo |

| Na počítači | |
|---|---|
| WASD a šipky | chůze a jízda |
| E / R / F | akce / demontovat díl / sednout a vystoupit |
| X / C / L / H | start / kamera / světla / klakson |
| mezerník | ruční brzda |

## Spuštění projektu

1. Stáhni repozitář a otevři `project.godot` v **Godotu 4.3**.
2. Počkej na import a spusť hru klávesou F5.
3. Po úpravě skriptů znovu předpočítej svět, zrychlí to start: `godot --path . -s tools/upec.gd`

Hotové APK v repozitáři zatím není. Skripty jsou ve `scripts/`, testy a nástroje v `tools/`, podrobnosti a historie verzí v [docs/VYVOJ.md](docs/VYVOJ.md). Textová verze tohoto popisu je v [README.txt](README.txt).

## Plány

- závěje, do kterých se dá zabořit
- panelák s výtahem a schody
- modernější auta
- výkup starých trolejbusů
- další rozšíření železnice a trolejbusových tratí

Plány se můžou změnit.

## Práva a poděkování

Škoda a České dráhy jsou názvy svých vlastníků a jsou tu zmíněné bez spojení s nimi. Automobilky Kocour a Rys, vozy, města, linky, Těstské dráhy (TD) i Dopravní podnik města Těsto (DPMT) jsou vymyšlené.

Zvuky vlaků, hlášení nádraží a znělky dodal autor hry.

Licence hry zatím není určená. Bez dohody s autorem ji nešiř ani nepoužívej ve svých projektech.

Použité součásti: Godot Engine (MIT), hlas Piper cs_CZ-jirka (CC0), sherpa-onnx (Apache 2.0), eSpeak NG (GPL 3), písmo Inter v logách (OFL).
