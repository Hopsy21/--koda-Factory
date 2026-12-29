# Poznámky k vývoji a historie verzí
Neoficiální fanouškovská hra pro Android, nesouvisí se společností Škoda Auto. Názvy vozidel jsou smyšlené. V této veřejné verzi mají vlaky logo vymyšlených Těstských drah od začátku. Zvuky vlaků, hlášení nádraží, znělky a gong dodal autor hry.

Otevři `project.godot` v Godotu 4.3 (GL Compatibility). Kód je ve `scripts/`: `main.gd` svět a dílna, `vozidlo.gd` stavba, jízda a poškození, `hrac.gd` chůze, `hud.gd` dotykové ovládání.

Vozidla: hala 1 Zeta 120, Zetax 220, Carosa 12 (kombi), Lux (limuzína); hala 2 autobus 706 Oblouk a hranatý P20; hala 3 trolejbus T9 Jiskra a kloubový 20T, Zaks 1.0 (cedule s číslem linky) a Zaks 2.0 (LED panely a hlášení); v hale 1 je i Lux 2.0. Vůz v hale vyměníš v menu tlačítkem ZMĚNIT VŮZ.
Místa: Vozovka, Továrna, Offroad, Trolejbusová čtvrť, vozovna s měnírnou, zkušební plocha s nárazovou zdí.
Trolejbus jede jen pod trolejí a při zapnutém proudu; v hale 3 mu jde vestavět bateriový pohon.

Klávesnice (na PC): WASD a šipky, E akce, R demontovat, F sednout/vystoupit, X start, C kamera, mezerník ruční brzda, L světla, H klakson.
Testy: `godot --headless --fixed-fps 60 --path . -s tools/test.gd -- 0` (části 0 až 3) a `tools/vozy.gd -- 4` (části 4 až 127).

Hlášení: vestavěná hlášení čte hlas Piper cs_CZ-jirka (CC0), gong a znělky dodal autor hry. Vlastní texty čte na telefonu stejný hlas přes zásuvný modul PiperHlas (sherpa-onnx 1.12.9, Apache 2.0; fonémy eSpeak NG, GPL 3), hotové nahrávky se ukládají do `user://hlas`. Hlas telefonu je jen záloha.
Pozor při vlastním exportu: standardní šablona Godotu nemá v manifestu `<queries>` pro TTS, na Androidu 11+ pak vlastní hlášení nemusí mluvit. APK se staví ze šablony doplněné skriptem `tools/sablona_tts.py`. Hlas Piper přidává do šablony `tools/sablona_piper.py` (zdroj modulu je v `tools/piper_plugin`); při exportu s obyčejnou šablonou budou vlastní texty číst hlas telefonu.

Novinky 0.4.0: Lux Limousine, Lux 2000, autobus Century2000, výběr všech vozů (menu → VŠECHNY VOZY), mačkání plechu a tříštění skel, převrácení, kouř, požár, hašení a výbuch, vlastní seznam zastávek (na znamení, konečná). `tools/diry.gd` hledá díry v karoserii.

Novinky 0.5.0 (`scripts/svet2.gd`, `scripts/mapa.gd`): větší mapa na západ, autobusová silnice přes offroad, zastávky s jízdními řády, linka 6, navigace šipkou, minimapa a velká mapa, vrakoviště s lisem a bazarem, peníze, nošení dílů a motory z jiných vozů, sklad, benzinka, derby v blátě se soupeři.

Novinky 0.6.0 (`scripts/doprava.gd`): železnice kolem mapy, 5 nádraží, 4 vlaky podle jízdního řádu (každé nádraží jednou za hodinu, jízdenka 40 Kč), 2 přejezdy se závorami, srážky a vykolejení, herní čas (1 sekunda = 1 minuta) s dnem a nocí, doprava NPC (v menu zapnout/vypnout). Sloučené modely pro dopravu vyrábí `tools/npc.gd` do `models/npc/`.

Novinky 1.20.0: denní výplata 25 000 Kč (`vyplata.gd`; bez práce se strhne 4 000 Kč, za volno na přání a dovolenou 1 000 Kč, vyúčtuje se ve 20:00), dovolená u šéfa s důvodem (hovor i chat) a dobrovolná služba na volnu,
Kocour T89 se rozebírá na 143 dílů (`rozpad89.gd`, díly v `models/t89_dily.res` dělá `tools/t89_dily.gd`), díly jdou prodat a na vrakovišti koupit včetně skeletu (`t89.gd`); kusy po krajině zmizely,
deník pádů (`denik.gd`): po pádu ukáže v menu zprávu ke zkopírování, nic se nikam neposílá; modely tratí a tramvají se už nenačítají ve vedlejším vlákně.

Novinky 1.19.0: nové ovládání při chůzi a jízdě (kreslené symboly a kontrolky v `knof.gd`, tachometr `budik.gd`), písmo Barlow (licence OFL, `fonts/OFL.txt`).

Novinky 1.18.1: tlačítko SKOK při chůzi.

Novinky 1.18.0: televize vysílá jako opravdová stanice: TV noviny, Sport, Počasí, Dopravní podnik, Auto moto a Dokument, s moderátory ve studiu a znělkami; hlavní zpráva, běžící řádek, hodiny a předpověď se kreslí podle dne ve hře (`televize.gd`).

Novinky 1.17.0: auto se ve velké rychlosti několikrát překulí a po třetím překulení je zdemolované (`_kutalej`, `zdemoluj` ve `vozidlo.gd`), v běžné zatáčce se už nepřevrátí; televize v domku a v bytě pouští sedm pořadů natočených ve hře (`televize.gd`, videa Ogg Theora ve `video/`, komentář čte Piper cs_CZ-jirka).

Novinky 1.16.0: podnájem bytu v paneláku a smlouvy (elektřina, voda, internet, reklama na balkoně, pojištění auta) s týdenním vyúčtováním, domek má jen elektřinu a vodu (`smlouvy.gd`); kalendář v telefonu a cesta do jiného dne (`cesta_na` v `main.gd`, původní hra čeká v `*_ted.json`); kusy osmi vraků T89 a stavba vlastní T89 s motorem z Rys City 10 (`t89.gd`, kusy karoserie dělá `tools/t89_kusy.gd`).

Novinky 1.15.0: nákladní vlak s Medvědem, jídelní a lůžkový vůz, opravdový sníh s kolejemi od kol a Vánoce (`zaver.gd`), střídání všech 19 tramvají, montáž tramvají v nové továrně, zastávka Kolejov s přestupem na tramvaj, tři vraky trolejbusů k opravě a panelák s výtahem a bytem (`panelak.gd`). Masku sněhu `models/snih_maska.res` vyrábí `tools/snih.gd`.

Novinky 1.14.0: převrácený vůz se po chvíli sám postaví a z garáže už nejde vypadnout pod mapu. Den 12 se stará továrna uzavře (`s_stara_tovarna_uzavreni`). Dny 20 až 29 se přestaví všech devět ostatních nádraží, dny 30 až 50 se po úsecích A–G pokládají nové koleje s výlukami a náhradním autobusem NB. Od dne 38 odváží nová auta z továrny vlak po vlečce. Vše je v `zeleznice.gd`, modely jsou předem spojené v `models/z` (dělá je `tools/spojit.gd`).

Novinky 1.13.0: den 14 se zavře stará továrna a do dne 21 na jejím místě vyroste Tovární náměstí s tržnicí a kavárnou; montáž je zatím v trolejbusovém depu. Den 30 až 37 se na jihu města staví nová továrna s linkami, roboty, kotelnou a vlečkou (`stavby.gd`, místa `namesti`, `nova_tovarna`, `vlecka`). Přestavěné hlavní nádraží má digitální displeje (`doprava.gd`, `_displej`), stará nádraží starší LED tabule.

Novinky 1.12.0: linky 1 až 11 jezdí oběma směry podle jízdního řádu (`doprava.gd`, `LINKY_J`), časy jsou na zastávkách i v telefonu; den 10 nové Potraviny, den 12 až 14 nová silnice před hlavním nádražím, den 15 až 19 přestavba hlavního nádraží s podchodem, výtahy a digitálními tabulemi (`stavby.gd`, písmo `models/led.ttf`); linka 24 má jinou trasu pro kloubové vozy.

Novinky 1.10.0: tři uložené hry (menu → ULOŽENÉ HRY): SAVE, načtení, nová hra, návrat na začátek dne a RESET. Soubory jsou `user://save.json`, `save_2.json`, `save_3.json` a k nim `*_rano.json` se začátkem dne.

Novinky 1.9.0: v den 12 se bourá východní část továrny (hala 3), montáž trolejbusů se stěhuje do nového depa, v den 14 se otevře park s cestou k hlavnímu nádraží a zastávka Továrna se jmenuje Hlavní nádraží (klíč ve skriptech zůstává „Továrna“, název dává `stavby.nazev()`). Dny 17 až 27: postupné opravy zastávek (`OPR` v `stavby.gd`, modely `s_z_*`). Hlášení a vlastní zastávky jdou nastavit ve všech autobusech a trolejbusech.

Novinky 1.8.0: velká přestavba (`stavby.gd`): stará vozovna, autobusové nádraží, benzinka a točna se podle herních dnů bourají a staví znovu, přibyla nová vozovna u Baráček. Modely fází jsou `models/s_*.glb`.

Novinky 1.7.0: v den 5 se Kolejov otevře (`kolejov.gd`, `tramvaje.gd`): čtyři tramvaje na linkách 1 a 2, osm zastávek, otevírací dveře, nástup i výstup hráče a cestujících, otevřená vozovna.

Novinky 1.6.0: město Kolejov (`kolejov.gd`): domy, průjezdné ulice, rozkopaná tramvajová třída s díly z kolejové stavebnice a zavřená vozovna; severní trať je výhybkami spojená s hlavní tratí. Os 7201 a Os 7203 jezdí Těsto město (nová kolej 3) – Těsto hl. n. – Derby – Horní Kamenice – Hradějčín sever a zpět přes Těsto sever (`_trat_sever` v `doprava.gd`). Rychlejší kreslení: `sluc.gd` spojuje kvádry do větších sítí.

Novinky 1.5.0: vlaky ve stanicích otevírají dveře, nastupuje se chůzí a jízdenka 40 Kč se strhne sama. Ve vlacích sedí a chodí cestující, ve stanicích vystupují a nastupují (sedačky v `mista_vlak.gd`). Do dne 10 jsou všechny vlaky červené, v den 20 (den D) je nahradí nové soupravy TD: Blesk, Bručoun, Křeček a Cvrček s jídelním a lůžkovým vozem (`nater.gd`, `NOVE` v `doprava.gd`, sítě vyrábí `tools/vlaky_sit.gd`). V telefonu jsou Těstské noviny (`noviny.gd`). Nová grafika JEDNODUCHÁ pro slabé telefony; hra ji na slabém telefonu zapne sama hned při startu (`_poznej_telefon` v `main.gd`).

Novinky 1.4.2: hra se jmenuje Rys Auto Factory (dřív Škoda Auto Factory) a má novou ikonu.

Novinky 1.4.1: vozidla mají vymyšlené značky, starší do roku 1989 KOCOUR a novější RYS, v hale visí tabule s historií (cedulky a znaky v `models/textury`).

Novinky 1.4.0: vlaky půjčené od Českých drah postupně přebírají Těstské dráhy (červený nátěr, logo TD), autobusy a trolejbusy se lakují na zelenou DPMT, dopravce je v jízdních řádech (`nater.gd`).

Novinky 1.3.1: rychlejší start. Hned po spuštění je vidět načítací obrazovka s průběhem (`start.gd`), silnice, koleje, kopce a trasy jsou předem spočítané v `models/svet.res` (`pec.gd`). Po úpravě skriptů spusť `godot --path . -s tools/upec.gd` (ne --headless), jinak se svět počítá při startu znovu. Drobné popisky se do světa přidávají, až když je hráč blízko.

Novinky 1.3.0: malý telefon s ikonami aplikací (`telefon.gd`, `telefon_obraz.gd`, texty `hovory.gd`): konverzace, volání šéfovi, dispečinku a kamarádům, volno, záloha, prémie, odtah a oprava vozu, šéf někdy zavolá sám. Dveře vozů jdou tlačítky otevřít i zavřít, z cizích autobusů lidé vystupují a nastupují. T89 už sám dokola neotevírá dveře. Nová rovná dvoukolejná trať na severu: Těsto sever, Derby nádraží, Horní Kamenice, Hradějčín sever (Os 7201, Os 7203). Ulice vedou přes křižovatky rovně, i na mapě. Telefon vypadá jako skutečný mobil: vlastní psané zprávy, síť Trolejka s příspěvky, lajky a komentáři (`sit.gd`), foťák a galerie (fotky v `user://fotky`), hra Trolejhad. Ve vozech sedí skutečná těla (`lide.gd`, modely dělá `tools/tela.gd`): za volantem kamarádi podle směny, kamarád, který jde s tebou, si sedne do vozu.

Novinky 1.2.0: nové menu (HRÁT, DNES, VOZY, KAM CHCI, NASTAVENÍ, MOJE REKLAMY). Mapa: Baráčky, Velký kruhák (bez trolejí, nabíječka a odpočívárna), Dolní Bohumín, cizí vozovna v Hradějčíně, nové přejezdy a domy, zastávky i na druhé straně. Linka 24 má 16 zastávek (Velký kruhák až Benzinka, o víkendu končí u Vozovny), nové linky A1, 9, 10, 11 a náhradní NB. Některé dny je silnice rozkopaná (`uzavirky.gd`), šéf pošle objížďku. V telefonu ŠÉF: MOJE JÍZDA (`sef.gd`) nahlásíš jízdu a šéf ukáže řád jako PDF. Kamarádi (`kamaradi.gd`, `povidani.gd`) mají nové postavy a otázky. Roční období a počasí (`sezony.gd`) podle data v telefonu, pevně, nebo vypnuto: sníh, stopy, déšť, zamlžená skla, pluh, zpožděné vlaky, námraza na trolejích. Vlastní reklamy a polepy (`reklamy.gd`).

Opraveno v 1.1.1: klakson cizích aut (a zvuk hasičáku) hrál po prvním zatroubení donekonečna; harmoniky vozů stojících ve vozovně mají boky i zvenku.

Novinky 1.1.0: Kocour T89 Zkušební (1989), zrezlý kloubový trolejbus mimo provoz, stojí ve vozovně vedle vozu 25 (i v nabídce haly 3). Sběrače má vzadu a dole, zvedají se ručně lanem na zádi. Po lehkém ťuknutí vypadne motor: otevřít zadní kryt, podržet OPRAVIT, zvednout sběrače, START. Dveře se samy otvírají a zasekávají, hlásič mele útržky, harmonika vrže i ve stání, sjeté pneumatiky kloužou. Model: `tvorba/bus.py t89`, chování: konec `scripts/vozidlo.gd`.

Novinky 1.0.0: mapa je asi pětkrát delší. Těsto město a hlavní nádraží zůstaly, Kamenice, Eko, Bohumín a nové město Hradějčín jsou daleko (`scripts/hradejcin.gd`): dálnice přes kopce, značky začátku a konce obcí. Bydlí se v domku v Hradějčíně (postel, lednice, sprcha, gauč s televizí), u něj stojí Lux 2000. Nová hra začíná ve 20:00, směna je od 6:00 do 20:00. Linka 90 jezdí domů do Hradějčína, linka 94 (5:00 až 9:00) z Kamenice k vozovně, obě mají jízdní řád na zastávkách. Telefon (`scripts/telefon.gd`): hodiny, jízdní řády se zpožděním, hlídání spojů, zprávy od šéfa (volno), budík, mapa, kamarádi, svítilna, peněženka. Železnice: souprava 854 + 2 červené vozy + Sysel (Sp 1854) jezdí oběma směry, výhybky, návěstidla, vlaky na sebe čekají; vozy spojují měchy a dá se projít celým vlakem. Do trolejbusů a autobusů kamarádů se dá nastoupit a povídat si. Vozovna: harmoniky u stojících kloubových vozů, prázdné vozy, stání vozu 25. Opraveno: sezení v lince 90, nekonečný rámus po srážce.

Novinky 0.9.1: zastávky na západní silnici otočené k vozovce, u všech zastávek nástupiště a žlutý pás; asfalt všude stejný, opravené křižovatky; sloupy trolejí mají ramena nad silnicí a stojí všude, kde vedou dráty; odpočívadlo trolejbusů u benzinky (3 stání, nabíječky, přestávka 20 minut).

Novinky 0.9.0: hra vede trolejbus po lince (zelené šipky, mapa), sběrače se pod trolejí samy zvednou a jinde složí. Staré Město s hrbolatou dlažbou, linka 8 a zastávka Staré Město. Trolejbusové parkoviště s 8 vozy, autobusové nádraží se stáním vozu 25. Můj trolejbus je zelená Škoda City č. 25, každý jiný vůz má vlastní číslo. Zamykání vozu, vypnutí tabulí, „Manipulační jízda, nenastupujte“. Cestující sedí na sedačkách, nastupují předními dveřmi a pípají lístky, na vystoupení zmáčknou STOP a řeknou si o zadní dveře. Směna do 20:00, linka 90 (22:00, 2:30, 3:30, 4:30, 5:30) jezdí sama po celé mapě, doma se dá spát do 3:00. Obchod s batohem. Srážka auta s vlakem = zpoždění na tabulích.

Novinky 0.8.0: hranatý parciální trolejbus Rys City (2012), mimo troleje jede na baterii. Trolejbusová čtvrť je zvětšená o Nové sídliště (s trolejí) a jih bez troleje: Náměstí a Jižní točna s nabíječkou. Linky 7 a 24, uvnitř vozů LED s cílem a tabulky se zastávkami. Trasy linek jsou v `TRASY_L` ve `scripts/vozidlo.gd`. Autobusy City 18 (kloubový) a City 10. Čtyři další Parciály ve vozovně si můžeš vzít (`PARK` v `main.gd`). Auta vidí i zadní článek kloubových vozů, stojící vůz objedou nebo couvnou. Nádražní hlášení `sounds/nadrazi/01.mp3` až `19.mp3` dodal autor hry (soukromé použití).

Novinky 0.7.0: dvojkolejná trať s trolejí. Kolej 1: rychlík RegioPanter (R 801, R 803), kolej 2: Regionova (Os 8141) a 809 (Os 8091, zastavuje i na znamení). Nádraží Těsto hl. n., Těsto město, Bohumín nad Ještědem, Kamenice a Eko s čekárnami, LED tabulemi s polohou vlaků a rozhlasem; LED i ve vlacích. Jména nádraží jsou v `STANICE` v `scripts/doprava.gd`, texty hlášení v `sounds/hlaseni/`. Vlastní nahrávka celé věty se jmenuje `vlastni_<části>.wav` (např. `vlastni_ns_r_ns_s_naves_ns_k1.wav`) a má přednost. Znělky `ini_*` a modely s logem ČD jsou jen pro soukromé použití. Sloučené modely vlaků vyrábí `tools/vlaky_sit.gd`.
