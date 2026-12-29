extends Node
# TESTSKE NOVINY: kazdy den nove vydani v telefonu. Cast clanku pise o tom, co se ve hre opravdu deje
# (prevzeti vlaku, den D, uzavirky, nehody), zbytek jsou zpravy z mesta. Kresli to telefon_obraz.gd.
var T = null
var posun = 0.0
var konec = 0.0
var posun2 = 0.0             # kde jsem byl v seznamu, nez jsem otevrel clanek
var den = 1                  # ktere vydani mam otevrene
var clanek : Variant = null
var cteno = 0                # posledni vydani, ktere jsem otevrel
var ohlas = 0
var nehody = []              # [den, cislo vlaku]
const ZPET = 9               # kolik starych vydani se da listovat
const BARVY = {"ŽELEZNICE": Color("a3162b"), "DOPRAVA": Color("c46a08"), "TĚSTO": Color("1c5fa8"), "KULTURA": Color("7a3fa0"), "SPORT": Color("1d8245"), "POČASÍ": Color("2b8fb8"), "ČTENÁŘI": Color("5a6270")}

# den -> clanek o zeleznici; prevzeti jednotlivych vlaku se doplni samo
const KOLEJE = {
	1: ["Těstské dráhy vyjíždějí!", "n_cd", "Město má vlastní železnici. Prvních osm vlaků půjčily České dráhy.", "Těstské dráhy (TD) dnes zahájily provoz. Vlastní vozy zatím nemají, a tak jim s rozjezdem pomohly České dráhy. Půjčily osm souprav i s jejich původními barvami a znaky.\n\nPlán je jasný. Do desátého dne TD všechny vlaky převezmou a přelakují na červenou. Dvacátý den přijde takzvaný den D: půjčené soupravy skončí a nahradí je úplně nové vlaky.\n\nJízdenka stojí 40 korun a platí se sama při nástupu."],
	2: ["Dveře dokořán, stačí nastoupit", "n_cd", "Vlaky teď ve stanicích otevírají dveře. Jízdenka se strhne sama.", "Žádné hledání tlačítka. Když vlak zastaví, otevře dveře na stranu nástupiště a cestující prostě vejde dovnitř. Čtyřicet korun se odečte automaticky.\n\nKdo si jen odskočí na nástupiště a vrátí se do stejného vlaku, podruhé neplatí. Dlouhé vlaky otevírají jen ty dveře, před kterými je opravdu nástupiště."],
	11: ["Červená se povedla, říkají cestující", "n_td", "Všech osm půjčených vlaků už jezdí v barvách Těstských drah.", "Ptali jsme se na hlavním nádraží. „Konečně poznám, který vlak je náš,“ říká paní s kočárkem. Pan Karel je opatrnější: „Barva hezká, ale kafe v automatu pořád stejné.“\n\nPodle Těstských drah je lakování jen začátek. Za devět dní přijde den D."],
	12: ["Křeček: motorák, který se ohýbá", "n_krecek", "První pohled na nový dvoudílný vlak pro osobní spoje.", "Křeček TD 20 má dva díly spojené harmonikou, žluté dveře a nízkou podlahu. Bude jezdit osobní vlaky do Kamenice a Hradějčína i celou severní trať.\n\nKdo se rád prochází, projde ho od kabiny ke kabině."],
	13: ["Cvrček nahradí starý motoráček", "n_cvrcek", "Malý, krémový a s pravými koženkovými sedačkami.", "Lokálku z Těsta do Hradějčína převezme Cvrček TD 8. Je dlouhý jen čtrnáct metrů, ale má velká okna a hnědé sedačky, na které pamětníci nedají dopustit.\n\nPůjčený motorový vůz se v den D vrátí Českým drahám."],
	14: ["Blesk dorazil na zkoušky", "n_blesk", "Elektrická lokomotiva TD 40 povede rychlíky.", "V depu stojí nejrychlejší novinka Těstských drah. Lokomotiva Blesk má špičatý předek, dva sběrače a přes bok bílý pruh. Povede oba rychlíky R 801 a R 803.\n\nStrojvedoucí si chválí hlavně sedačku. Prý je lepší než doma v obýváku."],
	15: ["Bručoun dostane spěšný vlak", "n_brucoun", "Dieselová lokomotiva TD 70 vystřídá 854 a Sysla.", "Jméno dostal podle zvuku motoru. Bručoun povede spěšný vlak Sp 1854 do Hradějčína: dva vagony, z toho jeden s místem pro kola a kočárky, a na konci řídicí vůz Svišť.\n\nDíky Svišti se lokomotiva nemusí na konečné otáčet ani objíždět vlak."],
	16: ["Svíčková na kolejích", "n_jidelni", "Rychlíky dostanou jídelní vůz s barem a lampičkami.", "Bílé ubrusy, lampička na každém stole a bar s kávovarem. Jídelní vůz bude součástí obou rychlíků.\n\nKuchař slibuje, že polévka zůstane v talíři i v oblouku u Bohumína. My mu věříme, ale ubrousek si vezmeme."],
	17: ["Dobrou noc, příští stanice Hradějčín", "n_spaci", "R 803 poveze lůžkový vůz s devíti kupé.", "V každém kupé je palanda, umyvadlo a velké okno. Chodba vede podél oken, takže se dá projít celým vozem a nikoho nevzbudit.\n\nTrať kolem města není dlouhá. Nejrychlejší spáči ale prý usnou do Bohumína."],
	18: ["Strojvedoucí se učí na nové vlaky", "n_blesk", "Škola pro strojvedoucí běží ve dne v noci.", "Pět strojvedoucích Těstských drah tráví dny v kabinách nových lokomotiv. Učí se brzdit, houkat a hlavně najít vypínač světla.\n\n„Vlak je hodný, jen ho musíte poslouchat,“ říká instruktor."],
	19: ["Zítra je den D!", "n_krecek", "Půjčené soupravy dnes jedou naposledy.", "Kdo se chce rozloučit se starými vlaky, má poslední možnost. Dnes večer dojezdí a zítra je na všech tratích nahradí Blesk, Bručoun, Křeček a Cvrček.\n\nJízdní řád se nemění. České dráhy popřály Těstským drahám hodně štěstí a zelenou na návěstidlech."],
	20: ["DEN D: na trať vyjely nové vlaky!", "n_blesk", "Staré soupravy skončily. Těstské dráhy mají vlastní vlaky.", "Je to tady! Ráno se z depa vydaly první soupravy, které patří opravdu jen Těstským drahám. Rychlíky táhne Blesk, spěšný vlak Bručoun, osobní vlaky jezdí jako Křeček a lokálka jako Cvrček.\n\nPůjčené soupravy se vrátily Českým drahám. „Děkujeme, že nám pomohly s rozjezdem,“ vzkázalo vedení TD.\n\nTip redakce: projděte si rychlík pěšky od řídicího vozu až k jídelnímu."],
	21: ["První den s novými vlaky bez zaváhání", "n_cvrcek", "Lidé si nové soupravy fotili na každém nádraží.", "Největší zájem byl o Cvrčka. „Voní jako nová taška do školy,“ popsala ho malá cestující.\n\nVedení drah přiznalo jedinou potíž: v jídelním voze už v poledne došly housky."],
	22: ["Medvěd vyjel s prvním nákladem", "n_blesk", "Kontejnery a cisterny už jezdí kolem města.", "Těstské dráhy vozí i náklad. Silná lokomotiva Medvěd táhne kontejnery, uhlí a cisterny. Pevný jízdní řád nemá, projede vždycky, když je mezi osobními vlaky volno.\n\nU přejezdu čekej na zvednutí závor, nákladní vlak je dlouhý."]}

# [rubrika, titulek, foto, perex, text]
const Z_MESTA = [
	["TĚSTO", "Na náměstí přibyly lavičky", "namesti", "Osm nových míst k sezení, jedno už obsadila kočka.", "Město vyměnilo staré lavičky za nové dřevěné. Kočka z domu číslo čtyři si hned vybrala tu na slunci a odmítá ji opustit.\n\nRadnice lavičku uznala jako kočičí a přidá ještě jednu."],
	["TĚSTO", "Velký kruhák slaví výročí", "kruhak", "Největší kruhový objezd v kraji je stále největší.", "Podle dopravního podniku ho denně objede několik stovek vozů. Rekord drží neznámé auto, které vloni objelo střed sedmnáctkrát.\n\nŘidič prý hledal správný výjezd."],
	["TĚSTO", "V Trolejbusové čtvrti se bude sadit", "", "Dvacet nových stromů a jedna houpačka.", "Obyvatelé si vybrali lípy a jeden javor. Troleje zůstanou volné, stromy porostou v bezpečné vzdálenosti.\n\nSázet může přijít každý, lopaty budou na místě."],
	["TĚSTO", "Pekárna ve Starém Městě otevírá dřív", "", "Rohlíky budou už ve čtyři ráno.", "Pekař vyslyšel řidiče ranních směn. Ve čtyři hodiny bude mít první várku rohlíků a teplý čaj.\n\n„Kdo vozí lidi do práce, ten si zaslouží snídani,“ říká."],
	["TĚSTO", "Ztratil se deštník, našly se tři", "nadrazi", "Ztráty a nálezy na hlavním nádraží praskají ve švech.", "Pan Josef hledal černý deštník. Na nádraží mu nabídli tři a ani jeden nebyl jeho. Jeden si nakonec vzal, protože pršelo.\n\nVe skladu čeká na majitele také trumpeta a jedna bruslička."],
	["TĚSTO", "Baráčky budou mít nový ohništní řád", "baracky", "Buřty ano, kytara po desáté jen potichu.", "Sousedé se shodli, že oheň k Baráčkám patří. Nově se bude po desáté hrát jen potichu a písničky maximálně o třech akordech."],
	["TĚSTO", "Automobilka Rys hledá lidi do lakovny", "", "Podmínkou je klidná ruka a smysl pro zelenou.", "Továrna v Těstě má plno práce. Kromě aut teď lakuje i autobusy a trolejbusy pro dopravní podnik.\n\nNa zadní stěně haly visí tabule s historií, od Kocoura až po Rysa. Prohlédnout si ji může každý."],
	["TĚSTO", "Benzinka zavádí kávu bez čekání", "odpocivadlo", "Automat umí espreso, latté a zvláštní zvuky.", "Řidiči si novinku pochvalují. Zvuky má na svědomí mlýnek, který prý jen potřebuje čas.\n\nNa odpočívadle vedle si kávu můžete vypít s výhledem na silnici."],
	["DOPRAVA", "Zelených autobusů přibývá", "depo", "Dopravní podnik lakuje další vozy.", "Dopravní podnik města Těsto postupně přelakovává autobusy a trolejbusy na zelenou se žlutou linkou. Každý den je hotový další vůz.\n\nVůz číslo 25 zůstává ve vlastních barvách. Prý si to zaslouží."],
	["DOPRAVA", "T89 stále čeká na opravu", "t89", "Prototyp stojí ve vozovně a hlásí útržky.", "Zkušební trolejbus T89 z roku 1989 dál rezaví ve vozovně. Mechanici tvrdí, že by ještě jel. Trolejbus sám občas ohlásí zastávku, která nikdy neexistovala."],
	["DOPRAVA", "Revizor pochválil celý autobus", "", "Všech čtyřicet lidí mělo lístek.", "Na lince 24 se stalo něco nevídaného. Revizor zkontroloval všechny cestující a každý měl platný lístek.\n\n„Nevěděl jsem, co mám dělat, tak jsem jim zatleskal,“ popsal."],
	["DOPRAVA", "Pozor na závory, připomíná policie", "nadrazi", "Kdo spěchá na přejezdu, ten nakonec čeká nejdéle.", "Srážka s vlakem může zastavit celou trať. Vlak nemůže uhnout a brzdí stovky metrů.\n\nPolicie radí jednoduchou věc: když závory klesají, zastav a dej si bonbon."],
	["DOPRAVA", "Severní trať je oblíbená u fotografů", "trat", "Rovná kolej, hory v pozadí a žádné sloupy v záběru.", "O víkendu stálo u trati dvacet lidí s foťáky. Strojvedoucí jim zahoukal a oni mu zamávali.\n\nKdo chce také fotit, ať zůstane za plotem."]]
const T89 = ["DOPRAVA", "Dvacet trolejbusů T89 a žádný nejezdí", "t89", "Skelet a díly jsou k mání na vrakovišti.", "V roce 1989 vyrobil Kocour dvacet zkušebních trolejbusů T89. Skoro nic na nich nefungovalo a všechny skončily ve šrotu. Jeden stojí ve vozovně, ostatní skončily na vrakovišti u benzinky.\n\n„Kdo si koupí skelet a všechny díly, může postavit jednadvacátý,“ říká mechanik. „Jen motor by chtěl moderní, třeba z Rys City 10. To nebude levné!“ Rozebrat jde T89 do poslední sedačky a každý díl se dá zase prodat."]
const KOLEJOV = ["DOPRAVA", "V Kolejově se staví tramvaje", "", "Nové město na okresní silnici je rozkopané. Vozovna zatím nepustí nikoho dovnitř.", "Mezi Baráčky a Bohumínem vyrostlo nové město Kolejov. Domy stojí, okresní silnice je průjezdná a jižní ulice taky, ale střed města je jedna velká jáma: pokládají se první panely s tramvajovými kolejemi.\n\nVozovna Kolejov už má tři vrata, dvě tramvaje a jeden velký zámek. Otevře se, až bude po čem jezdit. Do té doby prosíme řidiče, aby nejezdili za zábrany. Slavnostní otevření je naplánované na den 5."]
const KOLEJOV2 = ["DOPRAVA", "Kolejov je otevřený, tramvaje jezdí!", "", "Linky 1 a 2 vozí cestující, vozovna otevřela vrata.", "Bagry odjely a výkopy zmizely. V Kolejově dnes vyjely první tramvaje. Linka 1 jezdí kolem náměstí přes Pekárnu, linka 2 okolo sídliště a vozovny. Každá má čtyři zastávky a jízdenka stojí 20 korun.\n\nVozovna Kolejov má vrata dokořán a kdo chce, může se jít podívat dovnitř. Řidiči, pozor: tramvaj má přednost a brzdí pomalu."]
const SPOJKA = ["ŽELEZNICE", "Severní trať má výhybku do města", "trat", "Vlaky Os 7201 a Os 7203 nově staví na hlavním nádraží i v Těstě městě.", "Konec přestupování pěšky! Severní trať je novou spojkou připojená ke zbytku kolejí. RegioPanter i Regionova vyjíždějí z nové koleje 3 ve stanici Těsto město, zastaví na hlavním nádraží a pokračují přes Derby a Horní Kamenici do stanice Hradějčín sever.\n\nZpátky jedou přes Těsto sever novým obloukem rovnou do Těsta města. Rychlíky kvůli tomu čekají déle v Bohumíně, aby na hlavním nádraží uvolnily kolej."]
const STAVBY = {
	2: ["Zítra začne velká přestavba", "Vozovna, nádraží, benzinka i točna dostanou novou podobu.", "Dopravní podnik zveřejnil plán. Den 3: bourá se stará trolejbusová vozovna u továrny. Den 4: autobusové nádraží. Den 6: benzinka, odpočívadlo a točna na Velkém kruháku. Den 7: na louce u Baráček vyroste nová vozovna.\n\nDo dne 12 má být všechno hotové."],
	3: ["Stará vozovna jde k zemi", "Žlutou halu u továrny dnes začal bourat bagr.", "Hala už nestačila. Za dva dny po ní zbude prázdná plocha a ve dne 11 se na ní začne stavět nové depo.\n\nVypínač proudu se přestěhoval do šedé skříně mezi továrnou a stavbou.\n\nZastávka Vozovna je po dobu bourání dočasná: označník, lavička a dva kužely. Autobusy tu staví jako dřív."],
	4: ["Autobusové nádraží je zavřené", "Zmizí stará hala i dva paneláky vedle ní.", "Obyvatelé obou domů dostali nové byty na Novém sídlišti. Na ulici je místo zastávky Nádraží dočasný označník, linky tu staví dál. Autobusy z nádraží zatím parkují jinde.\n\nPozítří má být hotovo."],
	5: ["Nádraží roste před očima", "Ráno základy, v poledne už stojí zdi.", "Dělníci se střídají na směny. Zítra ráno se otevře nová hala s bistrem, čekárnou a osmi stáními pod střechou."],
	6: ["Nové autobusové nádraží je otevřené!", "Osm stání, prosklená hala a bistro.", "Vjíždí se od jihu, vyjíždí rovnou do ulice. Autobusy 9, 10 a 11 se vrátily a zastávka Nádraží na ulici má nový přístřešek.\n\nDnes se ale zavřela benzinka i s odpočívadlem a kope se na Velkém kruháku. Palivo je zatím z cisterny na dvoře továrny a linka 24 jezdí kruhákem dál. Zastávky Benzinka a Velký kruhák jsou do dne 10 dočasné."],
	7: ["U Baráček se staví nová vozovna", "Na louce jezdí bagry a stojí jeřáb.", "Nová trolejbusová vozovna bude mít kryté stání pro dvanáct vozů, myčku, dílnu a vrátnici se závorami. Příjezd vede mezi chalupami přímo z ulice.\n\nOtevřít se má už zítra."],
	8: ["Nová vozovna otevřela závory", "Dvanáct krytých stání, myčka a dílna.", "Podívat se může každý, závory jsou nahoře. Najdeš ji v menu mezi místy.\n\nStará benzinka mezitím zmizela. Nová se staví za tratí u okresní silnice, protože na starém místě by se nevešla."],
	9: ["Benzinka už má střechu", "Zítra se otevře i nová točna.", "Na nové benzince stojí první stojany. Točna na Velkém kruháku má nový chodník a krytá stání."],
	10: ["Nová benzinka a nová točna", "Dvanáct stojanů, hřiště a hodiny uprostřed kruháku.", "Benzinka stojí za tratí u okresní silnice. Má velkou střechu, obchod, stání pro autobusy a odpočívadlo s houpačkami.\n\nVelký kruhák dostal nové pruhy, záhony, hodiny a budovu pro řidiče. Dočasné zastávky zmizely a místo nich stojí nové."],
	11: ["U továrny se staví nové depo", "Na místě staré vozovny dnes vznikají základy.", "Odpoledne už mají stát zdi. Depo bude mít troje vrata, montážní jámy a zvedáky."],
	12: ["Depo je hotové, stará továrna dnes zavřela", "Všechny vozy se od dneška staví v novém depu.", "Depo má troje vrata, dvě jámy a trolej až dovnitř. Zastávka Vozovna má nový přístřešek.\n\nMontáž se ráno přestěhovala do depa a kolem staré továrny vyrostl plot. Okna jsou zabedněná a na bráně visí cedule Uzavřeno. Zítra přijedou bagry."],
	13: ["Bagry bourají halu trolejbusů", "Odpoledne po ní zbude jen plocha.", "Suť odvážejí náklaďáky. Zítra přijde na řadu i zbytek staré továrny a město na jejím místě postaví velké náměstí s kašnou a parkem.\n\nAuta, autobusy i trolejbusy se budou zatím stavět v novém depu."],
	14: ["Bourá se zbytek staré továrny", "Na jejím místě bude náměstí.", "Bagry se pustily do hal hned ráno. Starý komín zůstane stát jako památka. Zastávka se od dneška jmenuje Park.\n\nVšechny vozy se zatím montují v trolejbusovém depu. Nová továrna vyroste za Baráčky."],
	15: ["Z hal staré továrny zbyly jen zdi", "Zítra začne vyklízení plochy.", "Tři bagry nakládají cihly a ocel. Část cihel se použije znovu na stavbu tržnice.\n\nKolem staveniště se dá projít po jižním chodníku."],
	16: ["Na náměstí se kopou základy", "Kašna bude mít průměr patnáct metrů.", "Plocha po továrně je vyklizená a komín dostal lešení. Dělníci ho opraví až nahoru.\n\nZítra navíc začnou opravy zastávek v celém městě, každé ráno dvě."]}
# prestavba ostatnich nadrazi a nove koleje po usecich
const STAVBY4 = {
	7: ["Staré trolejbusy čekají na záchranu", "Tři vraky jsou na prodej na vrakovišti.", "Jiskra č. 215, kloubový 20T č. 318 a Zaks č. 402 rezaví za plotem. Kdo vůz koupí, tomu ho odtahovka doveze do haly.\n\nMuzeum dopravy pošle 5 000 Kč každému, kdo trolejbus úplně opraví."],
	9: ["Kolejov má vlakovou zastávku", "Z vlaku rovnou na tramvaj.", "Lokálka zastavuje na znamení kousek od tramvaje, která se teď jmenuje Kolejov, nádraží.\n\nVozovna navíc každé ráno posílá na linky jiné vozy. Uvidíš všech devatenáct."],
	11: ["Panelák u Potravin má nový výtah", "Osm pater a výhled na celé město.", "V pátém patře je otevřený byt s vláčky na poličce. Soused nahoře prý rád poradí."],
	40: ["Tramvaje se skládají v nové továrně", "Hledají se šikovné ruce.", "Podvozky, karoserie, sedačky, dveře a sběrač. Za každý krok je 300 Kč a za hotovou tramvaj prémie 2 000 Kč. Linka TRAMVAJE je hned za vraty."],
	20: ["Po hlavním nádraží přijdou na řadu další", "Začíná Bohumín a Těsto sever.", "Do dne 29 dostane novou budovu a nástupiště všech devět dalších nádraží. Vlaky během stavby zastavují u kusu nástupiště, který zrovna není rozkopaný.\n\nVelká nádraží trvají tři dny, malé zastávky den a půl."],
	23: ["Bohumín a Těsto město mají nová nádraží", "Digitální tabule ukazují odjezdy i příjezdy.", "Bohumínská hala má skleněnou stěnu a dveře, které se otevírají samy. Dnes začala stavba v Hradějčíně."],
	26: ["Hradějčín má nové nádraží", "Kamenice začíná, Derby také.", "Hala v Hradějčíně je největší po hlavním nádraží. Zbývá Kamenice, Derby a Nádraží Eko."],
	29: ["Všechna nádraží jsou nová!", "Zítra začne výměna kolejí.", "Poslední se otevřela Kamenice a Nádraží Eko. Od zítřka se po úsecích pokládají nové koleje.\n\nKaždý úsek bude dva dny zavřený a třetí den se po něm zase pojede. Místo vlaků pojede bus NB."],
	30: ["Výluka: Těsto město – Bohumín", "Vlaky se obracejí, dál jede bus NB.", "Bagry trhají staré pražce. Úsek bude zavřený dnes a zítra, pozítří se po nových kolejích zase pojede.\n\nNáhradní autobus NB staví u silnice nedaleko nádraží, poznáš ho podle oranžového označníku."],
	33: ["Výluka: Bohumín – Eko", "První úsek je hotový, začal druhý.", "Mezi Těstem městem a Bohumínem už vlaky jezdí po nových betonových pražcích. Bus NB teď jede z Bohumína přes Eko do Hradějčína."],
	36: ["Výluka: Eko – Hradějčín", "Nejdelší kus tratě na západě.", "Dělníci tu mají práci na dva dny. Náhradní bus NB jede po dálnici."],
	38: ["Z továrny odjíždí první vlak s auty", "Dvakrát denně, v osm a ve dvě.", "Lokomotiva Brouček přistaví na vlečku dva patrové vagony. Dvanáct nových aut si do nich vyjede po rampě, a jakmile je naloženo a trať volná, vlak odjede.\n\nKdyž je zrovna výluka kolem Těsta města, vlak s auty počká."],
	39: ["Výluka: Hradějčín – Kamenice", "Spěšný vlak do Hradějčína dnes nejede.", "Bus NB jede přímo po dálnici. Rychlíky i osobní vlaky se obracejí na obou koncích."],
	42: ["Výluka: Kamenice – Těsto hl. n.", "Nové koleje se blíží k městu.", "Zavřeno je dva dny a nejede ani lokálka na sever. Bus NB zastavuje u hlavního nádraží."],
	45: ["Výluka: hlavní nádraží – Těsto město", "Nejkratší úsek, ale nejrušnější.", "Severní trať na dva dny přeruší provoz. Pozítří se mezi oběma nádražími zase pojede."],
	48: ["Výluka na severní trati", "Poslední úsek nových kolejí.", "Lokálka dva dny nejede, bus NB objíždí všechny severní zastávky."],
	50: ["Hotovo! Celá trať má nové koleje", "Po jednadvaceti dnech prací.", "Vlaky dnes poprvé projely celý okruh i severní trať po nových kolejích. Těstské dráhy děkují cestujícím za trpělivost a řidičům busu NB za každý kilometr."]}
# dalsi stavby, ktere bezi soucasne; clanek o nich je v tomtez vydani
const STAVBY3 = {
	18: ["Tržnice už má střechu", "Na náměstí se staví tržnice, kavárna i pódium.", "Jeřáb zvedá zubatou střechu, která připomíná starou továrnu. První část dlažby kolem kašny je hotová."],
	30: ["Začíná stavba nové továrny", "Na jihu Těsta, hned u trati.", "U silnice ke spodní točně jezdí bagry a betonují se základy. Do otevření se vozy dál montují v trolejbusovém depu.\n\nHotovo má být v den 37."],
	33: ["Nová továrna roste do výšky", "Jeřáby staví ocelovou kostru haly.", "Vedle haly stojí nové komíny kotelny. K trati se zároveň pokládá vlečka, po které budou odjíždět hotová auta."],
	35: ["Továrna má střechu, montují se linky", "Uvnitř přibývají roboti a dopravní pásy.", "Kocour i Rys budou mít vlastní linku. Své stání dostanou i autobusy, trolejbusy a tramvaje."],
	37: ["Nová továrna je otevřená!", "Výroba se dnes stěhuje z depa.", "Balonky, páska a hned první směna. Vjíždí se ze silnice ke spodní točně, trolej vede až do haly.\n\nMalá budova ze staré továrny teď slouží jako ředitelství."],
	21: ["Tovární náměstí je otevřené!", "Kašna, tržnice, kavárna a pódium.", "Od hlavního nádraží se dá dojít rovnou k zastávkám Park a U Komína. U stánků se prodává ovoce a pečivo, kavárna má stolky venku.\n\nStarý komín stojí na svém místě, jen už nekouří."]}
const STAVBY2 = {
	10: ["Potraviny se dnes přes den přestavují", "Ráno bagr, večer rohlíky.", "Starý obchod u Sídliště jde ráno k zemi a ještě dnes večer v 18:00 má na stejném místě otevřít nový. Bude větší, světlejší a s posuvnými dveřmi.\n\nDo večera je zavřeno. Zastávka Sídliště funguje normálně."],
	11: ["Nové Potraviny mají za sebou první večer", "Fronta sahala až k zastávce.", "„Měli jsme otevřeno pár hodin a došly rohlíky,“ říká prodavačka. Dnes už je zboží dost pro všechny."],
	12: ["Před hlavním nádražím se kope silnice", "Hotovo má být už pozítří.", "Od U Komína povede nová silnice kolem hlavního nádraží až do Trolejbusové čtvrti. Bagry dnes odkryly celou trasu.\n\nK vlakům se dá projít provizorním přechodem přes výkop."],
	13: ["Silnice k nádraží už má podklad", "Válec jezdí tam a zpátky od rána.", "Na štěrk se pokládají první vrstvy asfaltu a osazují se obrubníky. K nádraží se pořád chodí provizorním přechodem.\n\nZítra tudy projede první trolejbus."],
	14: ["Linky 24 a 90 staví přímo před nádražím", "Nová silnice je otevřená.", "Zastávka se jmenuje Hlavní nádraží, má dva přístřešky, přechod a hodiny. Linka 24 tudy jezdí mezi Trolejbusovou čtvrtí a U Komína. Dlouhé kloubové vozy jedou od Lomu ještě kolem Návsi, protože se na křižovatce nevytočí.\n\nLinka 90 odsud nově vyjíždí a také tu končí."],
	15: ["Hlavní nádraží se bourá", "Vlaky jezdí dál, kolej 2 je bez nástupu.", "Dělníci začali budovou a druhým nástupištěm. Čtyři dny tu bude staveniště, ve dne 19 má být otevřeno.\n\nNastupuje se jen na kolej 1. Vlaky na koleji 2 v nádraží dveře neotevřou, nejbližší výstup je Těsto město. U silnice stojí výluková stanice."],
	16: ["Pod kolejemi vzniká podchod", "Konec chození přes trať.", "Bagr hloubí jámu tři a půl metru hlubokou. Povedou z ní schody i výtahy na obě nástupiště a do nové haly.\n\nKolej 2 je i dnes bez nástupu."],
	17: ["Nové nástupiště vozí první lidi", "Výluka se přesunula na kolej 1.", "Nástupiště 2 je hotové a nastupuje se na něm. Nová hala už má ocelovou kostru a zdi.\n\nVlaky na koleji 1 teď dveře neotevřou, dělá se u ní nástupiště a severní východ."],
	18: ["Zítra se otevře nové hlavní nádraží", "Jeřáb zvedl poslední díly střechy.", "Uvnitř se dodělává hala s jízdenkami, čekárnou a bistrem. Elektrikáři zapojují tabule odjezdů a příjezdů.\n\nDnes naposledy platí výluka na koleji 1."],
	19: ["Nové hlavní nádraží je otevřené!", "Hala, podchod, výtahy a velké tabule.", "Z haly se jde podchodem na obě nástupiště a severním východem ven za trať. Dveře se otevírají samy a výtah přijede, když si k němu stoupneš.\n\nObě koleje jsou v provozu. Zítra na ně vyjedou nové vlaky."]}
const Z_VOLNA = [
	["KULTURA", "Kino promítá film o trolejbusech", "", "Tři hodiny, dva sběrače a jeden velký příběh.", "Dokument Pod dráty sleduje jeden den vozovny. Největší potlesk sklidila scéna, ve které řidič nasadí sběrač na první pokus."],
	["KULTURA", "Kapela Harmonika hraje v Hradějčíně", "", "Zní prý přesně jako kloubový autobus v zatáčce.", "Pětičlenná skupina zahraje v sobotu na náměstí. Vstup je zdarma, sedí se na schodech.\n\nPoslední spoj linky 90 na posluchače počká."],
	["KULTURA", "Výstava starých jízdenek", "", "Nejstarší kousek je z doby, kdy lístek stál korunu.", "Sběratel z Bohumína ukazuje přes dva tisíce lístků. Jeden je celý okousaný. Patřil prý psovi, který jezdil sám."],
	["KULTURA", "Knihovna půjčuje i společenské hry", "", "Nejžádanější je Člověče, nezlob se.", "Hru si lze půjčit na týden. Knihovnice prosí, aby se vracely všechny figurky. Zelených už chybí šest."],
	["SPORT", "Fotbalisté Těsta vyhráli 3 : 2", "", "Rozhodla hlava náhradního brankáře.", "Zápas proti Kamenici byl napínavý do poslední minuty. Vítězný gól dal náhradní brankář, který šel do útoku omylem.\n\n„Myslel jsem, že se mění strany,“ přiznal."],
	["SPORT", "Derby aréna hlásí plno", "", "Diváci chtějí plechy, plechy dostanou.", "Na derby dorazily stovky lidí. Vyhrálo auto bez dveří, kapoty a výfuku. Řidič děkoval hlavně izolepě."],
	["SPORT", "Běh kolem Velkého kruháku", "kruhak", "Závodníci běželi správným směrem, až na jednoho.", "Pan Láďa vyběhl proti směru a doběhl první. Porota mu udělila zvláštní cenu a mapu."],
	["SPORT", "Hokejbalisté hledají gólmana", "", "Rukavice jsou, chybí ten, kdo je bude nosit.", "Tým z Nového sídliště má deset útočníků a žádného brankáře. Zájemci se mohou hlásit každý čtvrtek na hřišti."]]
const DOPISY = [
	["ČTENÁŘI", "Děkuji řidiči, který počkal", "", "Dopis čtenářky ze Sídliště.", "Běžela jsem na autobus a už jsem se loučila s nadějí. Řidič mě viděl v zrcátku a počkal. Malá věc, ale spravila mi celý den.\n\nPaní Alena"],
	["ČTENÁŘI", "Proč nejezdí tramvaj?", "", "Ptá se pan Bedřich, odpovídá redakce.", "Vážený pane Bedřichu, tramvaj v Těstě nejezdí, protože tu nejsou koleje. Vlastně jsou, ale jezdí po nich vlaky.\n\nTrolejbusy máme moc rádi a doufáme, že je máte rád i vy."],
	["ČTENÁŘI", "Vtip dne", "", "Poslala Radka z vozovny.", "Přijde trolejbus k doktorovi. „Pane doktore, nějak nemám energii.“\n„A chytáte se drátů?“\n„Jen když mi někdo zvedne sběrače.“"],
	["ČTENÁŘI", "Recept: řidičská svačina", "", "Vydrží celou směnu i s přestávkou.", "Dva krajíce chleba, sýr, okurka a jablko navrch. Zabalit do papíru, schovat před kolegy.\n\nNejlépe chutná na konečné, když je otevřené okno."],
	["ČTENÁŘI", "Horoskop pro řidiče", "", "Hvězdy radí: nechte si odstup.", "Beran: dnes nespěchejte. Býk: zkontrolujte tlak v pneumatikách. Lev: někdo vám zamává. Ryby: vezměte si stěrače.\n\nVšichni ostatní: pozor na kruhák."],
	["ČTENÁŘI", "Sousedka sečetla vlaky", "trat", "Za jediný den jich napočítala desítky.", "Bydlím u trati a mám nový koníček. Zapisuji si čísla vlaků do sešitu. Červené se mi líbí nejvíc.\n\nPaní Věra z Kamenice"]]

func _ready():
	den = 1

func _vyber(L, d, krok, posun_):
	return L[(int(d) * krok + posun_) % L.size()]

func _cl(q):
	return {"r": q[0], "t": q[1], "f": q[2], "p": q[3], "x": q[4]}

func vydani(d):
	# clanky pro den d; prvni je na titulni strane
	var W = T.H.vlaky
	var N = T.H.nater
	var R = []
	if KOLEJE.has(d):
		var k = KOLEJE[d]
		R.append(_cl(["ŽELEZNICE", k[0], k[1], k[2], k[3]]))
	for i in N.PO:
		if N.PO[i] == d and d < N.DEN_D:
			var c = W.vlaky[i]["cislo"]
			var kolik = N.PO.values().filter(func(x): return x <= d).size()
			var zb = N.PO.size() - kolik
			var jm = W.SOUPRAVY[W.VLAKY[i][0]]["jm"]
			if zb == 0:
				R.append(_cl(["ŽELEZNICE", "Poslední vlak změnil dopravce", "n_td", "Spoj %s dnes přešel pod Těstské dráhy. Všech osm vlaků je červených." % c, "Desátý den je hotovo. Souprava %s na spoji %s dnes dostala červený nátěr a znak TD jako poslední. Od teď se na nástupišti vlak Těstských drah opravdu nedá přehlédnout.\n\nPůjčené soupravy budou jezdit ještě deset dní. V den D, tedy v den %d, je nahradí úplně nové vlaky." % [jm, c, N.DEN_D]]))
			else:
				R.append(_cl(["ŽELEZNICE", "%s mění dopravce" % c, "n_td", "Místo Českých drah ho dnes přebírají Těstské dráhy.", "Změna dopravce na trati: spoj %s, který dosud jezdil pod Českými drahami, dnes převzaly Těstské dráhy. Souprava %s zůstává, dostala ale červený nátěr a znak TD.\n\nZ osmi vlaků jich už pod Těstskými drahami jezdí %d, pod Českými drahami zbývá %d. Poslední přijde na řadu desátý den. Kdo který vlak provozuje, je vidět v jízdních řádech v telefonu." % [c, jm, kolik, zb]]))
	for q in nehody:
		if q[0] == d - 1:
			R.push_front(_cl(["ŽELEZNICE", "Vlak %s vykolejil" % q[1], "n_cd" if d <= 10 else "trat", "Nehoda zastavila část trati. Nikomu se nic nestalo.", "Včera vykolejil vlak %s po srážce s vozidlem. Cestující vystoupili v pořádku a dopravu převzala náhradní linka NB.\n\nJeřáb trať uklidil a vlaky už znovu jezdí. Drážní inspekce prosí řidiče, aby na přejezdech nespěchali." % q[1]]))
	var z = T.H.uzav.plan(d)
	if z >= 0:
		var u = T.H.uzav.U[z]
		R.append(_cl(["DOPRAVA", "Rozkopaná je dnes %s" % u[0], "", "Auta i autobusy jezdí objížďkou.", "Dělníci od rána opravují: %s. Silnice je uzavřená celý den a objížďka je značená.%s\n\nZítra by mělo být hotovo." % [u[0], " Zastávka %s se ruší%s." % [", ".join(u[4]), ", místo ní jezdí spoje na zastávku " + u[5] if u[5] != "" else ""] if not u[4].is_empty() else ""]]))
	elif T.H.uzav.plan(d + 1) >= 0:
		var u = T.H.uzav.U[T.H.uzav.plan(d + 1)]
		R.append(_cl(["DOPRAVA", "Zítra se bude kopat", "", "Uzavřená bude %s." % u[0], "Počítejte zítra s objížďkou, uzavřená bude %s. Autobusy pojedou jinudy a některé zastávky se mohou rušit. Kdo může, ať vyrazí o chvíli dřív." % u[0]]))
	if R.is_empty() or R[0]["r"] != "ŽELEZNICE":
		var s = N.prehled() if d == W.den else "Vlaky Těstských drah jezdí podle jízdního řádu."
		R.append(_cl(["ŽELEZNICE", "Jak jezdí vlaky", "trat", "Krátký přehled z dispečinku.", s + "\n\nJízdenka stojí 40 korun a strhne se sama, jakmile vejdeš do vlaku."]))
	if d in [2, 12, 36]:
		R.append(_cl(T89))
	if d in [1, 4]:
		R.append(_cl(SPOJKA))
	if d in [1, 2, 4]:
		R.append(_cl(KOLEJOV))
	if STAVBY.has(int(d)):
		var sb = STAVBY[int(d)]
		R.insert(1 if not R.is_empty() and nehody.any(func(q): return q[0] == d - 1) else 0, _cl(["DOPRAVA", sb[0], "", sb[1], sb[2]]))
	elif d >= 17 and d <= 27:
		R.insert(1 if not R.is_empty() and nehody.any(func(q): return q[0] == d - 1) else 0, _cl(_opravy(int(d))))
	if STAVBY3.has(int(d)):
		R.push_front(_cl(["MĚSTO", STAVBY3[int(d)][0], "", STAVBY3[int(d)][1], STAVBY3[int(d)][2]]))
	if STAVBY4.has(int(d)):
		R.push_front(_cl(["ŽELEZNICE", STAVBY4[int(d)][0], "", STAVBY4[int(d)][1], STAVBY4[int(d)][2]]))
	if STAVBY2.has(int(d)):
		var s2 = _cl(["DOPRAVA" if d != 10 and d != 11 else "MĚSTO", STAVBY2[int(d)][0], "", STAVBY2[int(d)][1], STAVBY2[int(d)][2]])
		if d in [14, 15, 17, 19]:
			R.push_front(s2)
		else:
			R.insert(mini(1, R.size()), s2)
	if d == 5:
		R.push_front(_cl(KOLEJOV2))
	elif d in [6, 8]:
		R.append(_cl(KOLEJOV2))
	R.append(_cl(_vyber(Z_MESTA, d, 1, 0)))
	R.append(_cl(_vyber(Z_MESTA, d, 1, 6)))
	R.append(_cl(_vyber(Z_VOLNA, d, 3, 1)))
	if d == W.den:
		var o = clampi(T.H.sez.ted, 0, 3)
		R.append(_cl(["POČASÍ", "Dnes kolem %d stupňů" % T.teplota(), "zima" if o == 3 else "", ["Jaro je tady, pylu taky dost.", "Letní den, větrejte i v trolejbusu.", "Podzim, na silnicích leží listí.", "Zima, pozor na namrzlé troleje."][o], ["Ráno může být chladno, odpoledne už stačí mikina.", "Odpoledne se vyplatí hledat stín. Řidičům doporučujeme dost vody.", "Mokré listí klouže jako led. Brzděte dřív a s citem.", "Na trolejích se může tvořit námraza a vlaky nabírají zpoždění. Chodníky se solí, silnice hrnou pluhy."][o]]))
	R.append(_cl(_vyber(DOPISY, d, 1, 2)))
	return R

func hlavni(d):
	return vydani(d)[0]["t"]

func otevri():
	den = int(T.H.vlaky.den)
	cteno = den
	posun = 0.0

func list(k):
	var d = int(T.H.vlaky.den)
	den = clampi(den + k, maxi(1, d - ZPET), d)
	posun = 0.0

func cti(c):
	clanek = c
	T.otevri("clanek")

func nove():
	return 1 if cteno < int(T.H.vlaky.den) else 0

func nehoda(cislo):
	nehody.append([int(T.H.vlaky.den), cislo])
	nehody = nehody.slice(-12)

func krok():
	var W = T.H.vlaky
	if W.cas > 330.0 and ohlas < int(W.den):
		ohlas = int(W.den)
		T.upozorni("Vyšly Těstské noviny: %s" % hlavni(int(W.den)))

func uloz():
	return {"cteno": cteno, "ohlas": ohlas, "nehody": nehody}

func nacti(s):
	if not s is Dictionary:
		return
	cteno = int(s.get("cteno", 0))
	ohlas = int(s.get("ohlas", 0))
	var n = s.get("nehody", [])
	if n is Array:
		nehody = n.filter(func(q): return q is Array and q.size() == 2).map(func(q): return [int(q[0]), str(q[1])])

func _opravy(d):
	# postup oprav zastavek: co se dnes kope, co je hotove a co prijde zitra
	var O = T.H.stavby.OPR
	var den = func(x, i): return O.keys().filter(func(j): return O[j][i] == x and O[j][1] >= 17)
	var ted = den.call(d, 1)
	var hot = den.call(d, 3)
	var zit = den.call(d + 1, 1)
	if ted.is_empty():
		return ["DOPRAVA", "Všechny zastávky jsou opravené", "", "Poslední dvě se otevřely dnes ráno.", "Hotové jsou i zastávky %s. Město má všude nové zelené přístřešky s lavičkou a tabulí.\n\nModré přístřešky skončily ve sběru. Jeden si prý odvezl pan Láďa na zahradu." % " a ".join(hot)]
	var s = "Dělníci dnes ráno rozkopali zastávky %s. Odpoledne už má stát kostra nového přístřešku. Autobusy a trolejbusy staví dál u dočasného označníku hned vedle." % " a ".join(ted)
	if not hot.is_empty():
		s += "\n\nOd včerejška jsou hotové zastávky %s." % " a ".join(hot)
	if not zit.is_empty():
		s += "\n\nZítra přijdou na řadu zastávky %s." % " a ".join(zit)
	return ["DOPRAVA", "Oprava zastávek: " + " a ".join(ted), "", "Staví se u dočasného označníku, zítra už bude nový přístřešek.", s]
