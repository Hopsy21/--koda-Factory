extends RefCounted
# CO SE DA RICT PO TELEFONU: texty sefa a dispecinku. Klice z SEF maji i hlas (sounds/hlaseni/sf_*.wav, dela je tvorba/hlaseni.py)
const SEF = {
	"halo": "No nazdar, tady šéf. Co potřebuješ?",
	"halo2": "Šéf u telefonu. Povídej, mám chvilku.",
	"nashle": "Tak jo, měj se a jezdi opatrně!",
	"volno_ano": "Dobře, zítra si dej volno. Zaskočí za tebe Mirek.",
	"volno_uz": "Vždyť zítra volno máš! Mrkni do kalendáře.",
	"volno_ne": "Teď ne, volno jsem ti dával nedávno. Zkus to za pár dní.",
	"dnes_ano": "Tak zůstaň dneska doma a dej se do pořádku. Směnu ti škrtám.",
	"dnes_uz": "Dneska přece vůbec nemusíš chodit do práce.",
	"dov_proc": "Dovolenou? A z jakého důvodu?",
	"dov_dni": "Rozumím. Na kolik dní to bude?",
	"dov_nemoc": "Hlavně se vylež a dej se do pořádku. Dovolenou máš schválenou.",
	"dov_deti": "Děti jsou na prvním místě. Dovolenou máš schválenou.",
	"dov_oprava": "Trolejbus si v klidu oprav, linku zatím vezme Mirek. Dovolenou máš schválenou.",
	"dov_nic": "Tak nic. Kdyby něco, zavolej.",
	"dov_uz": "Vždyť ty už dovolenou máš. Užij si ji!",
	"dobro_ano": "To rád slyším! Směna je tvoje a z výplaty ti nic nestrhnu.",
	"zaloha_ano": "Dobře, posílám ti zálohu pět set korun. Za dva dny ti ji strhnu.",
	"zaloha_ne": "Nejdřív srovnáme tu minulou zálohu, pak se můžeme bavit.",
	"servis_ano": "Posílám pro něj odtahovku. Za chvilku ti bude stát opravený na svém místě.",
	"servis_ne": "Na odtah a opravu nemáš na účtu dost peněz. Stojí to tři sta korun.",
	"servis_ok": "Vždyť je v pořádku! Neplaš mě.",
	"premie_ano": "Odvádíš dobrou práci. Posílám ti prémii tři sta korun.",
	"premie_ne": "Prémie je za svezené lidi. Ještě trochu zaber a zavolej znovu.",
	"jizda": "Jasně. Vyplň, kterou linku chceš a kdy vyjedeš, a já ti pošlu jízdní řád.",
	"nabidka": "Ahoj, tady šéf. Vypadl mi řidič. Vezmeš za něj jednu jízdu navíc?",
	"nab_ano": "Jsi poklad! Posílám ti jízdní řád a dvě stě korun navíc.",
	"nab_ne": "Nevadí, někoho seženu. Hezký den!",
	"jak1": "Znáš to. Papíry, telefony a studené kafe. Ale jinak dobře!",
	"jak2": "Ujde to. Kdyby mi nikdo nevolal, bylo by to ještě lepší.",
	"jak3": "Dneska skvěle, nikdo nic nenaboural. Zatím."}

const HRAC_SEF = [["Chci si domluvit jízdu.", "jizda"], ["Co je dnes nového?", "novinky"], ["Chci dovolenou.", "dovolena"], ["Můžu mít zítra volno?", "volno"], ["Dneska nepřijdu, je mi špatně.", "nemoc"], ["Rozbil se mi vůz.", "servis"], ["Potřebuju zálohu.", "zaloha"], ["Zasloužím si prémii?", "premie"], ["Jak se máš, šéfe?", "jak"]]
const HRAC_DOV = [["Nemocenská, není mi dobře.", "d_nemoc"], ["Kvůli dětem.", "d_deti"], ["Oprava trolejbusu.", "d_oprava"], ["Vlastně nic, půjdu do práce.", "d_nic"]]
const HRAC_DNI = [["Na jeden den.", "dni1"], ["Na dva dny.", "dni2"], ["Na tři dny.", "dni3"], ["Vlastně nic, půjdu do práce.", "d_nic"]]
const DOBRO = ["Přijdu dneska dobrovolně řídit.", "dobro"]
const HRAC_DIS = [["Jezdí vlaky včas?", "vlaky"], ["Kde je zavřená silnice?", "silnice"], ["Kdy mi jede něco domů?", "domu"], ["Jede náhradní doprava?", "nb"], ["Kolik vlaků už mají Těstské dráhy?", "nater"]]
