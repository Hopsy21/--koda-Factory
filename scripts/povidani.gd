extends RefCounted
# ROZHOVORY S KAMARADY. {x|y} = muzsky|zensky tvar toho, kdo mluvi. Hrace se texty na rod neptaji.
const TEMATA = [
	["Jak se máš?", ["Ale jo, jde to. Jen ta ranní směna je krutá.", "Skvěle! Včera jsem {byl|byla} na výletě v Hradějčíně.", "Unaveně. Celý den samá červená.", "Dobře, doma se pekly buchty. Příště ti vezmu.", "Lepší už to nebude, ale stěžovat si nebudu.", "Mám radost, konečně nám opravili topení v šatně.", "Trochu mě bolí záda od té staré sedačky.", "Dneska paráda. Ani jeden černý pasažér!", "Nevyspale. Soused zase do noci vrtal."]],
	["Co nového ve vozovně?", ["Přivezli nám ten zkušební T89 z roku 1989. Do toho ani neťukni, hned mu chcípne motor!", "Měnili jsme harmoniky na kloubových vozech. Zase jsou jako nové.", "Šéf je dneska v dobré náladě, třeba ti dá volno.", "Pětatřicítka má nové sběrače a dílna je na ni pyšná.", "Někdo zapomněl svačinu v kabině. Týden. Víc ti neřeknu.", "Mají přijít nové sedačky. Prý měkčí!", "Automat na kávu zase bere mince a nic nedává.", "Myčka jede, takže budeme svítit čistotou.", "Slyšel se tu drb, že otevřou další linku."]],
	["Jak ti jezdí vůz?", ["Jako hodinky. Jen v zatáčkách kvílí.", "Brzdy pištějí, ale brzdí!", "Včera mi u aleje spadly tyče. Dvakrát.", "Na dlažbě ve Starém Městě se z toho sypou šroubky.", "Do kopce se zadýchá víc než já.", "Zadní dveře mají vlastní hlavu.", "Krásně tichounce. Lidi mi v něm usínají.", "Kontrolka svítí, ale prý je to jenom kontrolka."]],
	["Co říkáš na linku A1?", ["Z Hradějčína až k Vozovně bez přestupu, to se povedlo!", "Po dálnici to lítá. Jen si hlídej baterky.", "Lidi si ji chválí, konečně nemusejí běhat na vlak.", "Vzít to v půl šesté ráno, to je východ slunce jako z pohlednice."]],
	["Jezdíš někdy linku NB?", ["Jen když se něco stane na přejezdu. Pak je to fofr.", "Naposledy jsem v ní {vezl|vezla} půl vlaku. Doslova.", "NB, to je náhradní bus. Nebo taky Nervy Bolí.", "Radši ne. Když jede NB, znamená to, že někdo vjel pod závory."]],
	["Znáš tu vozovnu v Hradějčíně?", ["Ta patří jiné firmě. Autobusy mají hezké, ale zamčené.", "Zkoušel se tam někdo podívat, a vrátný ho hnal až k přejezdu.", "Mají tam prý lepší kafe než my. To se nesmí nechat jen tak.", "Cizí vozovna, cizí klíče. My máme trolejbusy, a to je víc."]],
	["Co říkáš na novou soupravu?", ["Sysla s osmsetčtyřiapadesátkou? Parádní červený vlak!", "Jo, u závor se na ni čekalo pět minut.", "Prý se dá projít celým vlakem až na konec.", "Pohodlí jako doma, jen gauč chybí."]],
	["Znáš nějaký vtip?", ["Víš, proč trolejbus nikdy nezabloudí? Drží se drátu!", "Potkají se dva trolejbusy a jeden povídá: Ty mě nějak přitahuješ. To bude tím napětím.", "Revizor vešel do vozu a všichni najednou vystupovali.", "Co dělá řidič autobusu o dovolené? Sedí vzadu.", "Přijde trolejbus k doktorovi: Pane doktore, já jsem pořád pod proudem!", "Proč má kloubový autobus harmoniku? Aby si mohl v zácpě zahrát.", "Cestující se ptá: Jede to na nádraží? Řidič: Jede, ale já mám cestou zastávky.", "Jak se pozná optimista? Čeká na poslední spoj a nemá jízdní řád."]],
	["Co budeš dělat po směně?", ["Bota dolů, nohy nahoru.", "Zajdu na Baráčky k ohni. Přijď taky!", "Musím doma opravit kapající kohoutek.", "Půjdu na ryby. Teda koukat na vodu, ryby na mě kašlou.", "Uvařím guláš. Na tři dny.", "Budu lepit model trolejbusu. Ano, i doma."]],
	["Jak se bydlí na Baráčkách?", ["Klid, ptáci, vůně dřeva. A točna hned za plotem!", "Sousedi se tu zdraví, to v paneláku neznáš.", "Jen ráno kohout. Ten nemá jízdní řád.", "Večer oheň, povídání a hvězdy. Co víc chtít?"]],
	["Co nejhoršího se ti v práci stalo?", ["Spadly mi tyče uprostřed křižovatky a za mnou svatba. Troubili do rytmu.", "Pán si spletl trolejbus s převlékárnou. Víc nechtěj vědět.", "{Ujel|Ujela} jsem vlastní svačině. Ležela na zastávce.", "Dítě se mě ptalo, jestli mám řidičák. Pak chtělo vidět i občanku.", "Koza na dálnici. Nechtěla lístek ani uhnout."]],
	["Máš nějakou radu do provozu?", ["Do zatáčky pomalu a sběrače ti poděkují.", "U závor nikdy nespěchej. Vlak vyhraje vždycky.", "Zadní dveře otvírej včas, ať na tebe nekřičí.", "Na náměstí po dlažbě krokem, jinak ztratíš plomby.", "Než vyjedeš ze zastávky, mrkni do zrcátka. Dvakrát.", "Baterku nech nabít na odpočívadle, ať nezůstaneš viset."]],
	["Co rodina?", ["Všichni zdraví, děkuju za optání.", "Děti chtějí řídit trolejbus. Říkám jim, ať nejdřív uklidí pokoj.", "Máma pořád volá, jestli jím teplé jídlo.", "Pes na mě čeká u dveří. Přesně podle jízdního řádu."]],
	["Jaké bude počasí?", ["Koleno říká, že bude pršet. Koleno se neplete.", "Hlavně ať nenamrzne, to pak vlaky nabírají zpoždění.", "Na počasí se nezlobím. Na klimatizaci ano.", "V rádiu hlásili hezky. Takže si vezmi deštník."]]]

const OTAZKY = [
	["A co ty, jak ti to dneska jede?", [["Výborně!", "To {rád|ráda} slyším! Hlavně ať to vydrží do konce směny."], ["Nic moc.", "Hlavu vzhůru. Dáme kafe a bude líp."], ["Zatím bez škrábnutí.", "Ťukni to na dřevo! Třeba tady do lavice."]]],
	["Kterou linku máš nejradši?", [["Čtyřiadvacítku.", "Jasně, benzinka na konečné, to má něco do sebe."], ["A1 do Hradějčína.", "Taky! Ta dálnice, ta volnost."], ["Žádnou, chci domů.", "Haha, to je linka číslo postel."]]],
	["Kafe, nebo čaj?", [["Kafe.", "Tak to si rozumíme. Bez kafe nevyjedu."], ["Čaj.", "S citronem? No, někdo musí být za kulturního."], ["Limonádu.", "A brčko k tomu? Dobrá volba na léto."]]],
	["Co takhle výlet do Bohumína?", [["Jedu hned!", "Tak v sobotu. Já vezmu řízky."], ["Až bude volno.", "Napiš, až šéf povolí."], ["Radši gauč.", "Chápu. Gauč neodmlouvá."]]],
	["Stalo se ti někdy, že ti spadly tyče?", [["Každou chvíli.", "Vítej v klubu! Lano, rukavice a hlavně klid."], ["Nikdy.", "Tak to na tebe jednou čeká. Neboj, pomůžu ti."]]],
	["Víš, že v Hradějčíně mají vlastní vozovnu?", [["Vím, je zamčená.", "Jo, drží si to jak poklad."], ["Nevím, zajedu se podívat.", "Jeď přes přejezd na sever. A na autobusy nesahej!"]]],
	["Máš hlad?", [["Jako vlk.", "Na benzince mají rohlík s párkem. Chutná líp, než vypadá."], ["Ani ne.", "Tak mi aspoň drž palce, já mám pořád."]]],
	["Pojedeš někdy na dovolenou?", [["K moři.", "Pošli pohled! A mušli."], ["Na hory.", "Dobře děláš. Čistý vzduch a žádný semafor."], ["Zůstanu tady.", "Tady je taky hezky. A my tu budeme s tebou."]]],
	["Slyšíš to? Není to divný zvuk?", [["To bude motor.", "Tak to nech vychladnout a mrkneme na to."], ["To jsi ty.", "Můj žaludek! Máš pravdu, promiň."], ["Nic neslyším.", "Dobře. Tak jsme ho oba neslyšeli."]]],
	["Půjčíš mi příště klíč třináctku?", [["Jasně.", "Díky! Vrátím ho. Tentokrát opravdu."], ["Nemám ho.", "Aha, tak to ho mám pořád já."]]],
	["Co si myslíš o T89, má cenu ho opravovat?", [["Určitě!", "Tak se mi to líbí. Zachránit každý kousek historie."], ["Je to vrak.", "Vrak s duší! Ale jo, spíš vrak."]]],
	["Kolik cestujících dneska?", [["Plno.", "Hlavně že si pípli."], ["Pár.", "Taky dobře, aspoň je klid."], ["Nepočítám je.", "Já je počítám, když nemůžu spát."]]],
	["Věříš, že trolejbus je lepší než tramvaj?", [["Samozřejmě!", "Konečně rozumné slovo."], ["Tramvaj má něco do sebe.", "Pšt, ne nahlas! Slyší nás trolej."]]],
	["Zahrajeme si někdy karty?", [["Prší!", "Beru. Kdo prohraje, myje vozy."], ["Radši šachy.", "To mi dej týden, musím si vzpomenout, jak chodí kůň."], ["Neumím to.", "Naučím tě. A pak tě oberu o svačinu."]]],
	["Jaký máš telefon? Mně pořád dochází baterka.", [["Taky mi dochází.", "Tak až zavoláš, mluv rychle!"], ["Vydrží dlouho.", "Tak ti budu volat i za sebe."]]],
	["Co bude dneska večer, přijdeš na Baráčky?", [["Přijdu!", "Paráda, schováme ti místo u ohně."], ["Možná.", "Oheň hoří do půl jedenácté, tak se rozmysli."], ["Musím spát.", "Jasně. Budík nečeká."]]],
	["Taky na tebe koukal ten revizor?", [["Jo, celou cestu.", "Asi hledal lístek pro řidiče."], ["Žádného tu nebylo.", "Tak to byl pán s aktovkou. Uf."]]],
	["Myslíš, že je lepší jezdit ráno, nebo večer?", [["Ráno.", "Ta tma a pak slunce, co? Souhlas."], ["Večer.", "Světla města a prázdno. Taky krása."], ["V poledne.", "Kvůli obědu! {Prokoukl|Prokoukla} jsem tě."]]],
	["Jaký vůz je pro tebe ten nej ze všech?", [["Nový trolejbus.", "S klimatizací! Snít se musí."], ["Lux 2000.", "Ta kožená sedadla. Jé."], ["Vlak.", "Zrada! No dobře, vlaky jsou taky hezké."]]],
	["{Dal|Dala} bych si hudbu. Co posloucháš?", [["Rock.", "Tak nahlas a okna dolů!"], ["Dechovku.", "To se bude líbit Mirkovi."], ["Motor.", "Mluvíš mi z duše."]]],
	["Není ti zima?", [["Trochu.", "Pojď blíž k ohni, nebo si dej čaj."], ["Vůbec ne.", "Tvrdá povaha. To já mám dvoje ponožky."]]],
	["Víš, co je na naší práci nejlepší?", [["Lidi.", "Přesně. Někdy i nejhorší, ale většinou nejlepší."], ["Volant.", "Velký jak pizza! Mám hlad."], ["Konec směny.", "Haha, pravda!"]]],
	["Sejdeme se zítra na kafe?", [["Rozhodně.", "Platím já. Teda jestli najdu peněženku."], ["Uvidíme.", "Stačí zavolat, víš kam."]]],
	["Myslíš, že lidi čtou jízdní řády?", [["Čtou.", "Tak proč se mě pořád ptají?"], ["Nečtou.", "Já to {věděl|věděla}!"]]]]

const REKNE = ["Hele, zase někdo zapomněl zavřít závory. Nebo otevřít.", "Ten kopec mi nějak roste rok od roku.", "Dneska je krásně, co?", "Víš o tom přejezdu u Baráčků? Nová cesta, nové závory.", "Kdybych {měl|měla} korunu za každé „jede to na nádraží?“, tak už nejezdím.", "Voní to tu dřevem. A trochu naftou.", "Zítra si beru čistou košili. Slavnostně.", "Šéf říkal, že jsme prima parta. Asi něco chce.", "Podívej, letadlo! Ne, to je lampa.", "Už aby byl oběd. Nebo večeře. Cokoliv.", "Nějak mi vrže bota.", "Ještě že tě tu máme.", "Včera mi babička v buse dala bonbon. Mentolový, z roku raz dva.", "Přemýšlím, že si pořídím kolo. Ale kdo by ho řídil?", "Paneláky mají nové fasády, viď? Hned je to jiný svět."]
const KOUR = ["Tak jednu na klid. Ale stejně bychom s tím měli přestat.", "Doktor říkal, že mám přestat. Tak přestávám. Od zítřka.", "Díky. Nejlíp chutná venku a v partě.", "Hele, tahle je poslední. To říkám pokaždé."]
const ANO = ["Jasně, vyrážím! Za chvíli jsem na odpočívadle u benzinky.", "Super nápad, už startuju. Drž mi místo u stolu!", "Dobře, stejně jsem se doma {nudil|nudila}. Jedu!", "Mám volno a chuť na kafe. Čekej mě na odpočívadle."]
const PRIJEL = ["Ahoj! Tak co, máme tu ještě teplé kafe?", "Nazdar! Cesta jako po másle, jen u závor se stálo.", "Čau, jsem tady! Je tu místo?", "Tak jsem tu! Kde sedíme?"]
const POJDEME = ["Tak jo, projdeme se. Nohy taky potřebují jízdní řád.", "Jasně, jdu s tebou. Kam to bude?", "Procházka! Lepší než sedět za volantem."]
const NASEDL = ["Tak jedem! Pás mám.", "Pěkně to tu máš. Jeď, nikam nespěchám.", "Konečně se vezu i já!", "Sedím. A nebrzdi moc, mám v ruce kafe."]
const CEKAM = ["Dobře, počkám tady.", "Tak já si zatím odpočinu.", "Jasně, zůstanu tu a budu koukat na lidi."]
const SBOHEM = ["Tak ahoj! A ozvi se zas.", "Měj se, uvidíme se na trati!", "Čau! Pozor na závory.", "Tak dobrou. A brzdi včas!"]

const ZENY = ["Lenka", "Radka", "Věrka"]
static func rod(s, jm):
	var z = 1 if jm in ZENY else 0
	while s.contains("{"):
		var a = s.find("{")
		var b = s.find("}", a)
		s = s.substr(0, a) + s.substr(a + 1, b - a - 1).split("|")[z] + s.substr(b + 1)
	return s
