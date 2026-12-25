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
	22: ["Medvěd čeká na svou příležitost", "n_blesk", "Nákladní lokomotiva se zatím chystá v depu.", "Těstské dráhy chtějí vozit i náklad. Silná lokomotiva Medvěd, kontejnerové vozy, cisterna a vůz na auta jsou podle nich připravené, na trať ale vyjedou až později.\n\nZájem už má i automobilka Rys, která by po kolejích ráda posílala nová auta."]}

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
