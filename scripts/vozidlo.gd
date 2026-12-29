extends VehicleBody3D
const Lide = preload("res://scripts/lide.gd")
# VOZIDLO slozene z dilu: kazdy dil jde namontovat, utahnout, otevrit, poskodit i utrhnout.
# Model ma predek v ose +X, hra v ose -Z.

const MDL = Basis(Vector3.UP, PI * 0.5)

# dil: [id, jmeno, uzly, co musi byt drive, odolnost]
const DILY_AUTO = [
	["napravy", "Nápravy a pružiny", ["Napravy"], [], 260], ["motor", "Motor 1,2 l", ["Motor"], ["napravy"], 170],
	["chladic", "Chladič", ["Chladic"], ["motor"], 60], ["baterie", "Baterie", ["Baterie"], [], 90], ["vyfuk", "Výfuk", ["Vyfuk"], ["motor"], 90],
	["kolo_pl", "Kolo levé přední", ["Kolo_PL"], ["napravy"], 130], ["kolo_pp", "Kolo pravé přední", ["Kolo_PP"], ["napravy"], 130],
	["kolo_zl", "Kolo levé zadní", ["Kolo_ZL"], ["napravy"], 130], ["kolo_zp", "Kolo pravé zadní", ["Kolo_ZP"], ["napravy"], 130],
	["palubka", "Palubní deska a volant", ["Palubka"], [], 220], ["sed_p", "Přední sedačky", ["Sedacky_P"], [], 300], ["sed_z", "Zadní sedačka", ["Sedacky_Z"], [], 300],
	["sklo_p", "Čelní sklo", ["Sklo_P"], [], 32], ["sklo_z", "Zadní sklo", ["Sklo_Z"], [], 32],
	["dvere_pl", "Dveře řidiče", ["Dvere_PL"], [], 85], ["dvere_pp", "Dveře spolujezdce", ["Dvere_PP"], [], 85],
	["dvere_zl", "Levé zadní dveře", ["Dvere_ZL"], [], 85], ["dvere_zp", "Pravé zadní dveře", ["Dvere_ZP"], [], 85],
	["rezerva", "Rezerva a nářadí", ["Rezerva"], [], 300], ["kapota", "Kapota motoru", ["Kapota"], ["motor"], 70], ["kufr", "Víko kufru", ["Kufr"], [], 70],
	["svetla_p", "Přední světla a maska", ["Svetla_P"], [], 38], ["svetla_z", "Zadní světla", ["Svetla_Z"], [], 38],
	["naraz_p", "Přední nárazník", ["Naraznik_P"], [], 48], ["naraz_z", "Zadní nárazník", ["Naraznik_Z"], [], 48], ["vicko", "Víčko nádrže", ["Vicko_nadrze"], [], 60]]
const DILY_BUS = [
	["napravy", "Nápravy", ["Napravy"], [], 500], ["motor", "Motor", ["Motor"], ["napravy"], 260], ["baterie", "Baterie", ["Baterie"], [], 160],
	["kolo_pl", "Kolo levé přední", ["Kolo_PL"], ["napravy"], 240], ["kolo_pp", "Kolo pravé přední", ["Kolo_PP"], ["napravy"], 240],
	["kolo_zl", "Dvojkolo levé", ["Kolo_ZL"], ["napravy"], 240], ["kolo_zp", "Dvojkolo pravé", ["Kolo_ZP"], ["napravy"], 240],
	["palubka", "Pult řidiče a volant", ["Palubka"], [], 300], ["sed_p", "Sedačka řidiče", ["Sedacka_ridice"], [], 400], ["prepazka", "Přepážka a dvířka kabiny", ["Prepazka", "Dvere_kab"], [], 300],
	["sed_z", "Sedačky cestujících", ["Sedacky_Z"], [], 500], ["skla", "Boční okna", ["Skla"], [], 70], ["sklo_p", "Čelní sklo", ["Sklo_P"], [], 45],
	["dvere_1", "Přední dveře", ["Dvere_1A", "Dvere_1B"], [], 130], ["dvere_2", "Střední dveře", ["Dvere_2A", "Dvere_2B"], [], 130], ["dvere_3", "Zadní dveře", ["Dvere_3A", "Dvere_3B"], [], 130],
	["zavazadla", "Zavazadla", ["Zavazadla"], [], 500], ["kufr", "Zavazadlový prostor", ["Kufr"], [], 90], ["poklop", "Střešní poklop", ["Poklop"], [], 300],
	["kapota", "Kryt motoru", ["Kapota"], ["motor"], 90], ["svetla_p", "Přední světla", ["Svetla_P"], [], 50], ["svetla_z", "Zadní světla", ["Svetla_Z"], [], 50],
	["naraz_p", "Přední nárazník", ["Naraznik_P"], [], 80], ["naraz_z", "Zadní nárazník", ["Naraznik_Z"], [], 80]]
const DILY_KLOUB = [["kola3", "Kola druhého článku", ["Kolo_3L", "Kolo_3P"], ["napravy"], 300], ["dvere_4", "Čtvrté dveře", ["Dvere_4A", "Dvere_4B"], [], 130], ["dvere_5", "Páté dveře", ["Dvere_5A", "Dvere_5B"], [], 130]]
const EXTRA = {"autobus": [["chladic", "Chladič", ["Chladic"], ["motor"], 90], ["vyfuk", "Výfuk", ["Vyfuk"], ["motor"], 150]],
	"trolejbus": [["odpory", "Střešní odporníky", ["Odporniky"], [], 200], ["sberace", "Sběrače (tyče)", ["Sberace", "Tyc_L", "Tyc_P"], ["odpory"], 200]]}

# co se otevira: uzel -> [osa, uhel, jmeno, skupina]
const PANT_AUTO = {"Kapota": ["z", 1.05, "kapotu motoru", ""], "Kufr": ["z", -1.15, "kufr", ""], "Dvere_PL": ["y", -1.15, "dveře řidiče", ""], "Dvere_PP": ["y", 1.15, "dveře spolujezdce", ""],
	"Dvere_ZL": ["y", -1.1, "zadní dveře", ""], "Dvere_ZP": ["y", 1.1, "zadní dveře", ""], "Prihradka": ["z", 1.35, "přihrádku", ""], "Vicko_nadrze": ["y", -1.9, "víčko nádrže", ""],
	"Okno_PL": ["okno", 1.0, "okna", "okna"], "Okno_PP": ["okno", 1.0, "okna", "okna"], "Okno_ZL": ["okno", 1.0, "okna", "okna"], "Okno_ZP": ["okno", 1.0, "okna", "okna"], "Stresni_okno": ["posun", 1.0, "střešní okno", ""]}
const PANT_BUS = {"Kapota": ["z", -1.5, "kryt motoru", ""], "Kufr": ["x", 1.45, "zavazadlový prostor", ""], "Dvere_kab": ["y", 1.5, "dvířka kabiny", ""], "Poklop": ["z", -0.45, "střešní poklop", ""],
	"Dvere_1A": ["y", 1.45, "přední dveře", "d1"], "Dvere_1B": ["y", -1.45, "přední dveře", "d1"], "Dvere_2A": ["y", 1.45, "střední dveře", "d2"], "Dvere_2B": ["y", -1.45, "střední dveře", "d2"],
	"Dvere_3A": ["y", 1.45, "zadní dveře", "d3"], "Dvere_3B": ["y", -1.45, "zadní dveře", "d3"],
	"Dvere_4A": ["y", 1.45, "čtvrté dveře", "d4"], "Dvere_4B": ["y", -1.45, "čtvrté dveře", "d4"], "Dvere_5A": ["y", 1.45, "páté dveře", "d5"], "Dvere_5B": ["y", -1.45, "páté dveře", "d5"]}

const TYPY = {
	"auto": {"jm": "Kocour Zeta 120 (1984)", "hmot": 950.0, "sila": 4300.0, "vmax": 41.0, "brzda": 26.0, "rejd": 0.6, "r": 0.3, "tuh": 42.0, "slip": 2.6, "sfmax": 14000.0, "zdvih": 0.14,
		"oci": Vector3(-0.32, 1.17, -0.36), "ven": Vector3(0.1, 0.1, -1.55), "kam": [6.0, 2.3], "box": [[-2.08, 0.4, -0.8, 2.08, 0.9, 0.8], [-1.35, 0.9, -0.62, 0.55, 1.45, 0.62]], "tez": -0.0, "motorove": ["ZL", "ZP"], "lak": Color(0.62, 0.1, 0.08), "lak2": Color(0.5, 0.09, 0.07), "ton": 1.0},
	"autobus": {"jm": "Kocour 706 Oblouk (autobus)", "hmot": 8200.0, "sila": 21000.0, "vmax": 23.0, "brzda": 190.0, "rejd": 0.62, "r": 0.48, "tuh": 34.0, "slip": 2.6, "sfmax": 120000.0, "zdvih": 0.2,
		"oci": Vector3(4.02, 2.02, -0.62), "ven": Vector3(4.2, 0.8, 0.3), "kam": [13.0, 4.4], "box": [[-5.4, 0.55, -1.2, 5.4, 2.4, 1.2]], "tez": 0.1, "motorove": ["ZL", "ZP"], "lak": Color(0.66, 0.12, 0.08), "lak2": Color(0.92, 0.88, 0.76), "ton": 0.55},
	"trolejbus": {"jm": "Kocour T9 Jiskra (trolejbus)", "hmot": 8800.0, "sila": 25000.0, "vmax": 19.5, "brzda": 200.0, "rejd": 0.62, "r": 0.48, "tuh": 34.0, "slip": 2.6, "sfmax": 120000.0, "zdvih": 0.2,
		"oci": Vector3(4.02, 2.02, -0.62), "ven": Vector3(4.2, 0.8, 0.3), "kam": [13.0, 4.8], "box": [[-5.4, 0.55, -1.2, 5.4, 2.4, 1.2]], "tez": 0.1, "motorove": ["ZL", "ZP"], "lak": Color(0.1, 0.3, 0.52), "lak2": Color(0.92, 0.88, 0.76), "ton": 0.8},
	"zetax": {"jm": "Kocour Zetax 220 (1988)", "hmot": 900.0, "sila": 5600.0, "vmax": 54.0, "brzda": 27.0, "rejd": 0.6, "r": 0.3, "tuh": 48.0, "slip": 2.9, "sfmax": 14000.0, "zdvih": 0.14,
		"oci": Vector3(-0.32, 1.18, -0.36), "ven": Vector3(0.1, 0.1, -1.55), "kam": [5.8, 2.3], "box": [[-1.95, 0.4, -0.8, 2.08, 0.9, 0.8], [-1.75, 0.9, -0.62, 0.55, 1.47, 0.62]], "tez": -0.1, "motorove": ["PL", "PP"], "lak": Color(0.1, 0.34, 0.6), "ton": 1.15, "motor": "Motor 1,6 l"},
	"carosa": {"jm": "Kocour Carosa 12 (1986, kombi)", "hmot": 1050.0, "sila": 4500.0, "vmax": 38.0, "brzda": 28.0, "rejd": 0.6, "r": 0.3, "tuh": 46.0, "slip": 2.6, "sfmax": 16000.0, "zdvih": 0.15,
		"oci": Vector3(-0.32, 1.2, -0.36), "ven": Vector3(0.1, 0.1, -1.55), "kam": [6.3, 2.5], "box": [[-2.08, 0.4, -0.8, 2.08, 0.9, 0.8], [-1.95, 0.9, -0.62, 0.55, 1.53, 0.62]], "tez": 0.05, "motorove": ["ZL", "ZP"], "lak": Color(0.85, 0.6, 0.1), "ton": 0.95, "motor": "Motor 1,3 l"},
	"lux": {"jm": "Kocour Lux (1985, limuzína)", "hmot": 1450.0, "sila": 7800.0, "vmax": 50.0, "brzda": 40.0, "rejd": 0.58, "r": 0.3, "tuh": 36.0, "slip": 2.7, "sfmax": 20000.0, "zdvih": 0.15,
		"oci": Vector3(-0.38, 1.17, -0.38), "ven": Vector3(0.05, 0.1, -1.65), "kam": [6.8, 2.4], "box": [[-2.36, 0.4, -0.85, 2.2, 0.9, 0.85], [-1.65, 0.9, -0.65, 0.55, 1.43, 0.65]], "tez": 0.0, "motorove": ["ZL", "ZP"], "lak": Color(0.09, 0.1, 0.11), "ton": 0.8, "motor": "Šestiválec 2,8 l"},
	"p20": {"jm": "Kocour P20 (hranatý autobus)", "hmot": 8600.0, "sila": 25000.0, "vmax": 25.0, "brzda": 200.0, "rejd": 0.62, "r": 0.48, "tuh": 34.0, "slip": 2.6, "sfmax": 120000.0, "zdvih": 0.2,
		"oci": Vector3(4.02, 2.02, -0.62), "ven": Vector3(4.2, 0.8, 0.3), "kam": [13.0, 4.4], "box": [[-5.4, 0.55, -1.2, 5.4, 2.6, 1.2]], "tez": 0.1, "motorove": ["ZL", "ZP"], "lak": Color(0.75, 0.32, 0.08), "lak2": Color(0.92, 0.9, 0.84), "ton": 0.6},
	"dvacet": {"jm": "Kocour 20T (kloubový trolejbus)", "kloub": true, "hmot": 12000.0, "sila": 36000.0, "vmax": 20.0, "brzda": 270.0, "rejd": 0.66, "r": 0.48, "tuh": 34.0, "slip": 2.7, "sfmax": 160000.0, "zdvih": 0.2,
		"oci": Vector3(4.02, 2.02, -0.62), "ven": Vector3(4.2, 0.8, 0.3), "kam": [16.0, 5.6], "box": [[-4.2, 0.55, -1.2, 5.4, 2.6, 1.2]], "tez": 0.0, "motorove": ["ZL", "ZP"], "lak": Color(0.62, 0.1, 0.08), "lak2": Color(0.92, 0.9, 0.84), "ton": 0.9},
	"t89": {"jm": "Kocour T89 Zkušební (1989, kloubový)", "krehky": true, "kloub": true, "hmot": 12000.0, "sila": 31000.0, "vmax": 16.0, "brzda": 190.0, "rejd": 0.66, "r": 0.48, "tuh": 34.0, "slip": 1.75, "sfmax": 160000.0, "zdvih": 0.2,
		"oci": Vector3(4.02, 2.02, -0.62), "ven": Vector3(4.2, 0.8, 0.3), "kam": [16.0, 5.6], "box": [[-4.2, 0.55, -1.2, 5.4, 2.6, 1.2]], "tez": 0.0, "motorove": ["ZL", "ZP"], "lak": Color(0.36, 0.55, 0.56), "lak2": Color(0.87, 0.82, 0.67), "ton": 0.8},
	"zaks1": {"jm": "Kocour Zaks 1.0 (1988, kloubový)", "kloub": true, "hmot": 12000.0, "sila": 37000.0, "vmax": 20.5, "brzda": 280.0, "rejd": 0.66, "r": 0.48, "tuh": 34.0, "slip": 2.7, "sfmax": 160000.0, "zdvih": 0.2,
		"oci": Vector3(4.02, 2.02, -0.62), "ven": Vector3(4.2, 0.8, 0.3), "kam": [16.0, 5.6], "box": [[-4.2, 0.55, -1.2, 5.4, 2.6, 1.2]], "tez": 0.0, "motorove": ["ZL", "ZP"], "lak": Color(0.72, 0.13, 0.07), "lak2": Color(0.93, 0.88, 0.72), "ton": 0.85},
	"zaks2": {"jm": "Rys Zaks 2.0 (1990, LED panely)", "hlasi": true, "kloub": true, "hmot": 12000.0, "sila": 42000.0, "vmax": 22.0, "brzda": 280.0, "rejd": 0.66, "r": 0.48, "tuh": 34.0, "slip": 2.7, "sfmax": 160000.0, "zdvih": 0.2,
		"oci": Vector3(4.02, 2.02, -0.62), "ven": Vector3(4.2, 0.8, 0.3), "kam": [16.0, 5.6], "box": [[-4.2, 0.55, -1.2, 5.4, 2.6, 1.2]], "tez": 0.0, "motorove": ["ZL", "ZP"], "lak": Color(0.04, 0.42, 0.46), "lak2": Color(0.94, 0.95, 0.95), "ton": 1.05},
	"t30": {"jm": "Rys City (trolejbus 2012, trolej + baterie)", "hlasi": true, "parcial": true, "hmot": 8200.0, "sila": 33000.0, "vmax": 23.0, "brzda": 220.0, "rejd": 0.66, "r": 0.48, "tuh": 34.0, "slip": 2.8, "sfmax": 130000.0, "zdvih": 0.2,
		"oci": Vector3(3.385, 2.02, -0.62), "ven": Vector3(3.565, 0.8, 0.3), "kam": [12.0, 4.4], "box": [[-4.77, 0.55, -1.2, 4.77, 2.6, 1.2]], "tez": 0.1, "motorove": ["ZL", "ZP"], "lak": Color(0.16, 0.52, 0.24), "lak2": Color(0.95, 0.97, 0.95), "ton": 1.15},
	"c10": {"jm": "Rys City 10 (2012, krátký autobus)", "hlasi": true, "hmot": 7800.0, "sila": 33000.0, "vmax": 23.0, "brzda": 220.0, "rejd": 0.66, "r": 0.48, "tuh": 34.0, "slip": 2.8, "sfmax": 130000.0, "zdvih": 0.2,
		"oci": Vector3(3.385, 2.02, -0.62), "ven": Vector3(3.565, 0.8, 0.3), "kam": [12.0, 4.4], "box": [[-4.77, 0.55, -1.2, 4.77, 2.6, 1.2]], "tez": 0.1, "motorove": ["ZL", "ZP"], "lak": Color(0.93, 0.4, 0.04), "lak2": Color(0.95, 0.97, 0.95), "ton": 1.15},
	"c18": {"jm": "Rys City 18 (2012, kloubový autobus)", "hlasi": true, "kloub": true, "hmot": 12000.0, "sila": 42000.0, "vmax": 26.0, "brzda": 280.0, "rejd": 0.66, "r": 0.48, "tuh": 34.0, "slip": 2.7, "sfmax": 160000.0, "zdvih": 0.2,
		"oci": Vector3(4.02, 2.02, -0.62), "ven": Vector3(4.2, 0.8, 0.3), "kam": [16.0, 5.6], "box": [[-4.2, 0.55, -1.2, 5.4, 2.6, 1.2]], "tez": 0.0, "motorove": ["ZL", "ZP"], "lak": Color(0.93, 0.4, 0.04), "lak2": Color(0.95, 0.97, 0.95), "ton": 1.05},
	"lux2": {"jm": "Rys Lux 2.0 (1990)", "hmot": 1420.0, "sila": 9800.0, "vmax": 61.0, "brzda": 52.0, "rejd": 0.6, "r": 0.3, "tuh": 40.0, "slip": 3.2, "sfmax": 22000.0, "zdvih": 0.14, "airbag": true, "displej": true,
		"oci": Vector3(-0.38, 1.16, -0.385), "ven": Vector3(0.05, 0.1, -1.65), "kam": [6.8, 2.4], "box": [[-2.36, 0.4, -0.86, 2.2, 0.9, 0.86], [-1.65, 0.9, -0.65, 0.55, 1.42, 0.65]], "tez": 0.0, "motorove": ["ZL", "ZP"], "lak": Color(0.36, 0.4, 0.45), "ton": 0.9, "motor": "Vstřikovací šestiválec 3,0"},
	"limo": {"jm": "Rys Lux Limousine (1995)", "hmot": 1950.0, "sila": 11500.0, "vmax": 54.0, "brzda": 66.0, "rejd": 0.62, "r": 0.3, "tuh": 38.0, "slip": 3.0, "sfmax": 30000.0, "zdvih": 0.15, "airbag": true, "displej": true,
		"oci": Vector3(-0.38, 1.16, -0.385), "ven": Vector3(0.05, 0.1, -1.65), "kam": [8.4, 2.7], "box": [[-3.66, 0.4, -0.86, 2.2, 0.9, 0.86], [-2.95, 0.9, -0.65, 0.55, 1.42, 0.65]], "tez": 0.7, "motorove": ["ZL", "ZP"], "lak": Color(0.05, 0.055, 0.065), "ton": 0.85, "motor": "Osmiválec 4,0"},
	"lux2000": {"jm": "Rys Lux 2000 (2000)", "hmot": 1380.0, "sila": 11500.0, "vmax": 66.0, "brzda": 60.0, "rejd": 0.6, "r": 0.3, "tuh": 44.0, "slip": 3.5, "sfmax": 22000.0, "zdvih": 0.13, "airbag": true, "displej": true, "displej_p": Vector3(-0.17, -0.055, 0.0),
		"oci": Vector3(-0.4, 1.15, -0.385), "ven": Vector3(0.05, 0.1, -1.7), "kam": [6.6, 2.3], "box": [[-2.42, 0.4, -0.88, 2.28, 0.9, 0.88], [-1.7, 0.9, -0.62, 0.7, 1.42, 0.62]], "tez": 0.0, "motorove": ["PL", "PP"], "lak": Color(0.1, 0.24, 0.46), "ton": 1.1, "motor": "Motor 2,0 16V"},
	"century": {"jm": "Rys Century2000 (2001, autobus)", "hlasi": true, "hmot": 8900.0, "sila": 32000.0, "vmax": 28.0, "brzda": 230.0, "rejd": 0.64, "r": 0.48, "tuh": 34.0, "slip": 2.8, "sfmax": 130000.0, "zdvih": 0.2,
		"oci": Vector3(4.02, 2.02, -0.62), "ven": Vector3(4.2, 0.8, 0.3), "kam": [13.0, 4.4], "box": [[-5.4, 0.55, -1.2, 5.4, 2.6, 1.2]], "tez": 0.1, "motorove": ["ZL", "ZP"], "lak": Color(0.08, 0.3, 0.62), "lak2": Color(0.94, 0.95, 0.96), "ton": 0.7}}
const DRUH = {"auto": "auto", "zetax": "auto", "carosa": "auto", "lux": "auto", "autobus": "autobus", "p20": "autobus", "trolejbus": "trolejbus", "dvacet": "trolejbus", "zaks1": "trolejbus", "zaks2": "trolejbus", "t89": "trolejbus", "t30": "trolejbus", "c10": "autobus", "c18": "autobus", "lux2": "auto", "limo": "auto", "lux2000": "auto", "century": "autobus"}
# kloubovy vuz: osa kloubu a vzdalenost zadni napravy od nej
const KL_X = -4.72
const KL_L = 3.6

var typ = "auto"
var druh = "auto"           # auto | autobus | trolejbus
var cl2 = null              # druhy clanek klouboveho vozu
var cl_naprava = null
var cl_uhel = 0.0
var cl_tvar = null
var mech = null
var mech_u = 99.0
var blok_x = 0.0
var T = {}
var H = null                 # hlavni hra
var mdl = null
var dily = {}                # id -> {jm, uzly, potreba, max, zdravi, dotah, je, domov:{uzel:Transform}, venku}
var poradi = []
var panty = {}               # uzel -> {osa, uhel, jm, sk, stav, cil, domov}
var kola = {}                # PL.. -> VehicleWheel3D
var maty = {"lak": [], "lak2": [], "svetlo_p": [], "svetlo_z": [], "blinkr": []}
var barva = Color.WHITE
var vnitrek = null
var dvere_blok = {}

var ai = false               # soupere v derby ridi pocitac
var vrak = false             # stoji na vrakovisti nebo v lisu
var mot = {}                 # vlastnosti motoru, ktery je zrovna ve voze
var spina = 0.0              # zabahneni 0..1
var spina_u = 0.0
var mat_spina = null
var bah_t = 0.0
var ridic = false
var plyn = 0.0
var brzdi = 0.0
var volant = 0.0
var rucka = true
var bezi = false             # nastartovano
var start_t = 0.0
var palivo = 80.0
var teplota = 20.0
var ot = 0.0
var stupen = 1
var svetla = false
var blik = 0                 # -1 vlevo, 1 vpravo
var na_troleji = false
var tyce_nahore = false      # sberace: pod drátem se samy zvednou, jinak lezi na strese
var cestujici = 0
var sed_mista = []           # [uzel sedacek, misto]; cestujici se na ne usazuji
var sed_lide = []
var znam = 0                 # kolik lidi chce na pristi zastavce vystoupit (zmackli tlacitko)
var znam_z = null
var zamceno = false
var evc = ""                 # evidencni cislo na skrini
var evc_l = []
var led_stav = 0             # 0 linka, 1 manipulacni jizda, 2 tabule vypnute

# kazdy vuz ma jine cislo; 25 patri jen mne. 1 az 11 stoji na parkovistich, doprava bere volna od 21
const CISLA = {"t30": "25", "autobus": "12", "p20": "13", "century": "14", "c10": "15", "c18": "16", "trolejbus": "17", "dvacet": "18", "zaks1": "19", "zaks2": "20", "t89": "89"}
var vyst_z = null            # zastavka, kde uz se rozhodlo, kdo vystoupi
var prosba_t = 0.0
var cerni = 0                # kdo si nepipl listek
var pipli = 0
var stop_l = []

func _stop_led():
	# cervene STOP nad celnim sklem u ridice a vzadu nad ulickou
	var o = T["oci"]
	for q in [[Vector3(o.x + 0.95, o.y + 0.21, o.z + 0.3), 0.34, 0.11], [Vector3(3.27 - zkr, 2.02, 0.1), 0.5, 0.13]]:
		var u = Node3D.new()
		u.position = q[0]
		u.rotation.y = -PI * 0.5
		mdl.add_child(u)
		var b = MeshInstance3D.new()
		b.mesh = BoxMesh.new()
		b.mesh.size = Vector3(q[1], q[2], 0.03)
		b.material_override = H._barva(Color(0.05, 0.02, 0.02))
		b.position.z = -0.02
		u.add_child(b)
		var l = Label3D.new()
		l.text = "STOP"
		l.font_size = 64
		l.pixel_size = q[2] * 0.95 / 64.0
		l.outline_size = 0
		l.shaded = false
		l.double_sided = false
		l.position.z = 0.002
		u.add_child(l)
		stop_l.append(l)

func _stop_krok():
	for l in stop_l:
		l.modulate = Color(1.0, 0.08, 0.05) if znam > 0 else Color(0.16, 0.05, 0.05)

func mimo():
	# vuz ted nevozi cestujici
	return padla or led_stav != 0 or T.has("krehky")      # zkusebni vuz je mimo provoz

func posad():
	# usadi tolik cestujicich, kolik jich veze
	if sed_mista.is_empty():
		var M = Lide.mista(typ)
		for nm in M:
			var x = find_child(nm, true, false)
			if x != null:
				for p in M[nm]["p"]:
					sed_mista.append([x, Vector3(p.x, 0.455, p.y)])
		seed(77)
		sed_mista.shuffle()
		randomize()
	while sed_lide.size() < mini(cestujici, sed_mista.size()):
		var i = sed_lide.size()
		sed_lide.append(Lide.clovek(i * 7 + i / 6, sed_mista[i][1], sed_mista[i][0]))
	for i in range(sed_lide.size()):
		if is_instance_valid(sed_lide[i]):
			sed_lide[i].visible = i < cestujici

var ozdoby = []              # co visi v kabine (z obchodu)
var ozd_u = null

func ozdob():
	if ozd_u != null:
		ozd_u.queue_free()
	ozd_u = Node3D.new()
	mdl.add_child(ozd_u)
	ozd_u.position = T["oci"] + (Vector3(1.0, 0.3, 0.75) if druh != "auto" else Vector3(0.42, 0.1, 0.33))
	for k in ozdoby:
		for i in range(2 if k == "kostky" else 1):
			var m = MeshInstance3D.new()
			m.mesh = BoxMesh.new() if k == "kostky" else PrismMesh.new()
			m.mesh.size = Vector3(0.055, 0.055, 0.055) if k == "kostky" else Vector3(0.07, 0.11, 0.006)
			m.material_override = H._barva(Color(0.85, 0.12, 0.2) if k == "kostky" else Color(0.1, 0.5, 0.2))
			m.position = Vector3(0, -0.09 - i * 0.05, i * 0.07 if k == "kostky" else -0.12)
			m.rotation = Vector3(0.2, 0.5 + i, 0.15) if k == "kostky" else Vector3(0, PI * 0.5, 0)
			ozd_u.add_child(m)
			var s = MeshInstance3D.new()
			s.mesh = BoxMesh.new()
			s.mesh.size = Vector3(0.004, 0.09 + i * 0.05, 0.004)
			s.material_override = H._barva(Color(0.9, 0.9, 0.9))
			s.position = Vector3(0, -0.045 - i * 0.025, m.position.z)
			ozd_u.add_child(s)

func dvere_misto():
	# kudy se leze ven: prostredni dvere, jinak predni
	for n in ["Dvere_2A", "Dvere_1A"]:
		if panty.has(n):
			var q = panty[n]["u"].global_position
			return Vector3(q.x, H.mesto.zem(q.x, q.z), q.z)
	return global_position

func _evc():
	var k = 0.55 if typ in ["t30", "c10"] else (-0.1 if typ in ["c18", "zaks2"] else (-0.24 if typ == "century" else 0.0))
	for q in [[mdl, Vector3(5.42 - k * 1.25, 0.8, 0.22), PI * 0.5, 0.17], [mdl, Vector3(3.55 - k, 1.02, -1.235), PI, 0.17], [cl2 if cl2 != null else mdl, Vector3(-3.0 if cl2 != null else -2.6 + k, 1.02, 1.235), 0.0, 0.17], [mdl, Vector3(3.3 - zkr, 2.03, -0.35), -PI * 0.5, 0.09]]:
		var l = Label3D.new()
		l.font_size = 64
		l.pixel_size = q[3] / 64.0
		l.outline_size = 0
		l.double_sided = false
		l.visibility_range_end = 45.0
		l.position = q[1]
		l.rotation.y = q[2]
		q[0].add_child(l)
		evc_l.append(l)
	cislo_vozu(evc if evc != "" else CISLA[typ])

func cislo_vozu(s):
	evc = s
	for l in evc_l:
		l.text = s
	if evc_l.is_empty():
		return
	for i in range(3):           # cervene na svetlem laku, bile na tmavem
		evc_l[i].modulate = Color(0.75, 0.08, 0.08) if barva.get_luminance() > 0.55 else Color.WHITE
var bat_pohon = false        # dodatecny bateriovy pohon jako u dnesnich trolejbusu
var aku = 100.0
var zpet = false
var nouze = 0.0              # po narazu ciziho auta dojede kazdy trolejbus kousek na nouzovou baterii zpet pod trolej

var zvuk = null
var kour = null
var refl = []
var minv = Vector3.ZERO
var naraz_cd = 0.0
var volne = []               # odpadle dily
var t = 0.0

func priprav(typ_, hra):
	typ = typ_
	H = hra
	T = TYPY[typ]
	nova89 = typ == "t89" and _moje89()
	if nova89:                  # vlastni T89 je zdrava, nic na ni nezlobi
		T = T.duplicate()
		T.erase("krehky")
		T["jm"] = "Kocour T89 vlastní stavba (kloubový)"
	druh = DRUH[typ]
	mass = T["hmot"]
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3(0, 0.42 if druh == "auto" else 0.75, T["tez"])
	contact_monitor = true
	max_contacts_reported = 8
	continuous_cd = true
	collision_layer = 4
	collision_mask = 1 | 4 | 8
	can_sleep = false
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.friction = 0.2
	mot = T
	bat_pohon = T.has("parcial")
	zkr = 0.635 if typ in ["t30", "c10"] else 0.0
	mdl = load("res://models/" + typ + ".glb").instantiate()
	var c2 = mdl.find_child("Clanek2", true, false)
	if c2 != null:               # kloubove trolejbusy maji sberace vzadu, na druhem clanku (jako T89)
		for q in [["Sberace", Vector3(-1.9, 2.76, 0)], ["Tyc_L", Vector3(-1.9, 2.99, -0.3)], ["Tyc_P", Vector3(-1.9, 2.99, 0.3)]]:
			var n = mdl.find_child(q[0], true, false)
			if n != null and n.get_parent() != c2:
				n.owner = null
				n.get_parent().remove_child(n)
				c2.add_child(n)
				n.owner = mdl
				n.position = q[1]
	mdl.transform = Transform3D(MDL, Vector3.ZERO)
	if typ == "t89":
		celky = Rozpad89.pridej(mdl)
	add_child(mdl)
	for b in T["box"]:
		var cs = CollisionShape3D.new()
		var bs = BoxShape3D.new()
		bs.size = Vector3(b[5] - b[2], b[4] - b[1], b[3] - b[0])
		cs.shape = bs
		cs.position = MDL * Vector3((b[0] + b[3]) * 0.5, (b[1] + b[4]) * 0.5, (b[2] + b[5]) * 0.5)
		add_child(cs)
	_materialy()
	if nova89:
		H.kus.vzhled(self) if H.kus != null else preload("res://scripts/t89.gd").new().vzhled(self)
	for k in ["PL", "PP", "ZL", "ZP"]:
		var u = mdl.find_child("Kolo_" + k, true, false)
		var w = VehicleWheel3D.new()
		var p = MDL * u.position
		w.position = p + Vector3(0, T["zdvih"] - 9.8 / (4.0 * T["tuh"]), 0)
		w.wheel_radius = T["r"]
		w.wheel_rest_length = T["zdvih"]
		w.suspension_travel = 0.16
		w.suspension_stiffness = T["tuh"]
		w.damping_compression = 3.4
		w.damping_relaxation = 4.6
		w.suspension_max_force = T["sfmax"]
		w.wheel_friction_slip = T["slip"]
		w.wheel_roll_influence = 0.12
		w.use_as_steering = k[0] == "P"
		w.use_as_traction = k in T["motorove"]
		add_child(w)
		u.get_parent().remove_child(u)
		w.add_child(u)
		u.transform = Transform3D(MDL, Vector3.ZERO)
		kola[k] = w
	var L = seznam_dilu(typ)
	for d in L:
		var uz = []
		var dom = {}
		for nm in d[2]:
			for n2 in [nm, nm + "2"]:
				if n2 != nm and (typ == "t89" or not nm in ["Skla", "Sedacky_Z", "Napravy"]):
					continue
				var u = find_child(n2, true, false)
				if u != null:
					uz.append(u)
					dom[u] = u.transform
		if uz.is_empty():
			continue             # treba kombi nema samostatne zadni sklo
		dily[d[0]] = {"jm": d[1], "uzly": uz, "potreba": d[3], "max": float(d[4]), "zdravi": float(d[4]), "dotah": 1.0, "je": true, "domov": dom, "venku": Transform3D(), "leti": false, "rodic": uz[0].get_parent()}
		poradi.append(d[0])
	if T.has("motor"):
		dily["motor"]["jm"] = T["motor"]
	var PN = PANT_AUTO if druh == "auto" else PANT_BUS
	for nm in PN:
		var u = find_child(nm, true, false)
		if u == null:
			continue
		panty[nm] = {"u": u, "osa": PN[nm][0], "uhel": PN[nm][1], "jm": PN[nm][2], "sk": PN[nm][3], "stav": 0.0, "cil": 0.0, "domov": u.transform, "zapadka": 1.0}
	cl2 = mdl.find_child("Clanek2", true, false)
	_vnitrek()
	_tabule()
	_vybava()
	_efekty()
	lakuj(T["lak"])
	if nova89:
		_cizi("motor", "c10")
	if T.has("krehky"):
		_zlobici()
		zestarni()

const Rozpad89 = preload("res://scripts/rozpad89.gd")
var celky = []               # T89: [puvodni velka sit, [jeji kusy]]

static func seznam_dilu(t_):
	# z ceho se vuz sklada
	if DRUH[t_] == "auto":
		return DILY_AUTO
	return Rozpad89.seznam() if t_ == "t89" else EXTRA[DRUH[t_]] + DILY_BUS + (DILY_KLOUB if TYPY[t_].has("kloub") else [])

func _celky_krok():
	# cely vuz kresli puvodni site; kdyz neco chybi nebo je pomackane, ukazou se jednotlive kusy
	for q in celky:
		var cely = q[1].all(func(u): return u.visible and not u.top_level and not u.has_meta("puvodni") and not u.has_meta("mat"))
		if (q[0].layers == 1) != cely:
			q[0].layers = 1 if cely else 0
			for u in q[1]:
				u.layers = 0 if cely else 1

func _materialy():
	var hot = {}
	for mi in mdl.find_children("*", "MeshInstance3D", true, false):
		for i in range(mi.mesh.get_surface_count()):
			var m = mi.mesh.surface_get_material(i)
			if m == null:
				continue
			if maty.has(m.resource_name):
				if not hot.has(m):
					hot[m] = m.duplicate()
					maty[m.resource_name].append(hot[m])
				mi.set_surface_override_material(i, hot[m])

func lakuj(c):
	barva = c
	cislo_vozu(evc)
	for m in maty["lak"]:
		m.albedo_color = c
	for m in maty["lak2"]:
		m.albedo_color = c.darkened(0.2) if druh == "auto" else T["lak2"]

var zkr = 0.0                # zkraceny vuz: predek i zadek jsou o tolik bliz ke stredu

func _xk(x):
	return x - zkr if x > 1.7 else x + zkr

func _blok(b, jm = ""):
	if zkr > 0.0:
		b = [_xk(b[0]), b[1], b[2], _xk(b[3]), b[4], b[5]]
	var cs = CollisionShape3D.new()
	var bs = BoxShape3D.new()
	bs.size = Vector3(b[5] - b[2], b[4] - b[1], b[3] - b[0])
	cs.shape = bs
	cs.position = MDL * Vector3((b[0] + b[3]) * 0.5 + blok_x, (b[1] + b[4]) * 0.5, (b[2] + b[5]) * 0.5)
	vnitrek.add_child(cs)
	if jm != "":
		dvere_blok[jm] = cs
	return cs

func _telo(kam):
	vnitrek = AnimatableBody3D.new()
	vnitrek.sync_to_physics = false
	vnitrek.collision_layer = 2
	vnitrek.collision_mask = 0
	kam.add_child(vnitrek)

func _doma(u):
	for id in dily:
		if dily[id]["domov"].has(u):
			return dily[id]["domov"][u]
	return u.transform

func _domov_v(u):
	# domovska poloha uzlu vuci vozidlu
	var M = Transform3D(MDL, Vector3.ZERO)
	var d = _doma(u)
	var r = u.get_parent()
	while r is MeshInstance3D:          # volant a rucky patri k pultu
		d = _doma(r) * d
		r = r.get_parent()
	if cl2 != null and r == cl2:
		return M * Transform3D(Basis.IDENTITY, Vector3(KL_X, 0, 0)) * d
	if r == mdl or (r != null and r.get_parent() == mdl):      # model ma pod korenem jeste jeden uzel
		return M * d
	return M

func _vnitrek():
	# steny, podlaha a schody pro chodce (vozidlo samo se srazi jednoduchym kvadrem)
	_telo(self)
	if druh == "auto":
		var b0 = T["box"][0]
		_blok([b0[0], 0.2, b0[2], b0[3], 0.92, b0[5]])
		_blok(T["box"][1])
		return
	if cl2 == null:
		_salon(-4.28, 5.3, [[3.82, 4.7], [0.05, 1.05], [-3.95, -3.05]], 1, true, true)
		return
	_salon(-4.85, 5.3, [[3.82, 4.7], [0.05, 1.05], [-3.95, -3.05]], 1, true, false)
	var pr = vnitrek
	var ot = Node3D.new()        # telo ma uz osu -Z, clanek ma osu X
	ot.transform = Transform3D(MDL.inverse(), Vector3.ZERO)
	cl2.add_child(ot)
	_telo(ot)
	blok_x = -1.6
	_salon(-4.28, 1.75, [[0.05, 1.05], [-3.95, -3.05]], 4, false, true)
	blok_x = 0.0
	vnitrek = pr
	# srazka druheho clanku s okolim
	cl_tvar = CollisionShape3D.new()
	cl_tvar.shape = BoxShape3D.new()
	cl_tvar.shape.size = Vector3(2.4, 2.0, 6.3)
	add_child(cl_tvar)
	inertia = Vector3(60000, 90000, 14000)
	mech = MeshInstance3D.new()
	var m = StandardMaterial3D.new()
	m.albedo_color = Color(0.13, 0.13, 0.14)
	m.roughness = 0.95
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mech.material_override = m
	mdl.add_child(mech)
	var to = MeshInstance3D.new()
	to.mesh = CylinderMesh.new()
	to.mesh.top_radius = 1.0
	to.mesh.bottom_radius = 1.0
	to.mesh.height = 0.04
	to.position = Vector3(KL_X, 0.722, 0)
	to.material_override = H.mat_plech
	mdl.add_child(to)
	_kloub()

func _kloub():
	# druhy clanek je tazeny za kloubem, jeho naprava se odvaluje bez smyku
	var P = global_transform * Vector3(0, 0, -KL_X)
	var b = global_basis.z
	b.y = 0.0
	b = b.normalized()
	if cl_naprava == null or freeze or absf(cl_naprava.distance_to(P) - KL_L) > 1.2:
		cl_naprava = P + b * KL_L
	var d = cl_naprava - P
	d.y = 0.0
	d = d.normalized()
	cl_uhel = clampf(b.signed_angle_to(d, Vector3.UP), -0.95, 0.95)
	d = b.rotated(Vector3.UP, cl_uhel)
	var stara = cl_naprava
	cl_naprava = P + d * KL_L
	cl2.rotation.y = cl_uhel
	cl_tvar.transform = Transform3D(MDL, Vector3.ZERO) * cl2.transform * Transform3D(MDL.inverse(), Vector3(-3.75, 1.55, 0))
	var ujel = (cl_naprava - stara).dot(-d)
	if absf(ujel) < 1.0:
		for id in ["kola3", "kola3p"]:
			if dily.has(id) and dily[id]["je"] and not dily[id]["leti"]:
				for u in dily[id]["uzly"]:
					u.rotate_object_local(Vector3.BACK, -ujel / T["r"])
	if absf(cl_uhel - mech_u) > 0.006:
		_mechy()

func _mechy():
	mech_u = cl_uhel
	mech.mesh = mech_sit(cl_uhel)

static func mech_rovny():
	return mech_sit(0.0)

static func mech_sit(uhel):
	var R0 = [Vector2(0.5, -1.0), Vector2(0.62, -1.13), Vector2(2.5, -1.13), Vector2(2.64, -1.0), Vector2(2.64, 1.0), Vector2(2.5, 1.13), Vector2(0.62, 1.13), Vector2(0.5, 1.0)]
	var A = Transform3D(Basis.IDENTITY, Vector3(-4.2, 0, 0))
	var B = Transform3D(Basis(Vector3.UP, uhel), Vector3(KL_X, 0, 0)) * Transform3D(Basis.IDENTITY, Vector3(-0.52, 0, 0))
	var K = []
	var n = 16
	for k in range(n + 1):
		var r = []
		for q in R0:
			var s = 0.05 if k % 2 == 1 else 0.0
			var v = Vector3(0, q.x - signf(q.x - 1.5) * s, q.y - signf(q.y) * s)
			r.append((A * v).lerp(B * v, float(k) / n))
		K.append(r)
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in range(n):
		for i in range(R0.size()):
			var j = (i + 1) % R0.size()
			for v in [K[k][i], K[k + 1][i], K[k][j], K[k][j], K[k + 1][i], K[k + 1][j]]:
				st.set_smooth_group(-1)
				st.add_vertex(v)
	st.generate_normals()
	return st.commit()

func _salon(x0, x1, dv, prvni, vpredu, vzadu):
	# podlaha, steny a schody jednoho clanku autobusu
	_blok([x0, 0.55, -1.2, x1, 0.74, 0.76])
	var u = x1
	for ab in dv + [[x0, x0]]:
		_blok([ab[1], 0.35, 0.76, u, 0.74, 1.2])
		_blok([ab[1], 0.35, 1.12, u, 2.4, 1.2])
		u = ab[0]
	_blok([x0, 0.35, -1.2, x1, 2.4, -1.12])
	if vzadu:
		_blok([-5.4, 0.35, -1.2, -4.22, 2.4, 1.2])
	if vpredu:
		_blok([5.15, 0.35, -1.2, 5.4, 2.4, 1.2])
		_blok([3.37, 0.74, -1.12, 3.43, 2.2, -0.14])
		_blok([3.43, 0.74, -0.15, 4.37, 1.7, -0.09], "Dvere_kab")
		_blok([4.62, 0.74, -1.1, 5.2, 1.5, 0.3])
	var i = prvni
	for ab in dv:
		_blok([ab[0], 0.35, 1.1, ab[1], 2.3, 1.18], "d%d" % i)
		# schody jako sikma plocha
		var cs = CollisionShape3D.new()
		var cv = ConvexPolygonShape3D.new()
		var P = PackedVector3Array()
		for x in ab:
			for yz in [[0.745, 0.6], [0.745, 0.82], [0.0, 1.95], [0.0, 0.6]]:
				P.append(MDL * Vector3(_xk(x) + blok_x, yz[0], yz[1]))
		cv.points = P
		cs.shape = cv
		vnitrek.add_child(cs)
		i += 1

# ------------------------------------------------------------ LINKA: cedule za okny (Zaks 1.0) a LED panely (Zaks 2.0)
const LINKY = [["1", "TOVÁRNA"], ["2", "TROLEJBUSOVÁ ČTVRŤ"], ["3", "SÍDLIŠTĚ"], ["4", "NÁVES"], ["5", "NÁDRAŽÍ"], ["6", "VRAKOVIŠTĚ"], ["7", "JIŽNÍ TOČNA"], ["24", "BENZINKA"], ["8", "STARÉ MĚSTO"], ["A1", "VOZOVNA"], ["9", "BARÁČKY"], ["10", "BARÁČKY"], ["11", "BOHUMÍN"], ["NB", "HRADĚJČÍN"], ["", "MANIPULAČNÍ JÍZDA"]]
const CESTY = ["NÁVES, SÍDLIŠTĚ", "TOVÁRNU, ČINŽÁKY", "NÁDRAŽÍ, NÁVES", "SÍDLIŠTĚ", "SÍDLIŠTĚ, NÁVES", "OFFROAD, DERBY", "NOVÉ SÍDLIŠTĚ, NÁMĚSTÍ", "TOVÁRNU, OFFROAD", "SÍDLIŠTĚ, NÁVES", "DÁLNICI, NÁDRAŽÍ", "STARÉ MĚSTO", "SÍDLIŠTĚ, STARÉ MĚSTO", "STARÉ MĚSTO, BARÁČKY", "NÁHRADNÍ DOPRAVA", "NENASTUPUJTE"]
# zastavky linek popořadě (index jako v LINKY); posledni je konecna
const TRASY_L = [
	["Nádraží", "Náves", "Sídliště", "Továrna"],
	["Nádraží", "Továrna", "Činžáky", "Trolejbusová čtvrť"],
	["Nádraží", "Náves", "Sídliště"],
	["Továrna", "Sídliště", "Náves"],
	["Trolejbusová čtvrť", "Činžáky", "Sídliště", "Náves", "Nádraží"],
	["Továrna", "Nádraží", "Vrakoviště"],
	["Továrna", "Činžáky", "Trolejbusová čtvrť", "Nové sídliště", "Náměstí", "Jižní točna"],
	["Velký kruhák", "Květinová", "Jižní točna", "Náměstí", "Nové sídliště", "Trolejbusová čtvrť", "Činžáky", "Továrna", "Vozovna", "U Komína", "Nádraží", "Benzinka"],
	["Trolejbusová čtvrť", "Činžáky", "Sídliště", "Náves", "Staré Město"],
	["Hradějčín, náměstí", "Hradějčín, sídliště", "Hradějčín, nádraží", "Nádraží", "Vozovna"],
	["Nádraží", "Staré Město", "Baráčky"],
	["Trolejbusová čtvrť", "Činžáky", "Sídliště", "Náves", "Staré Město", "Baráčky"],
	["Nádraží", "Staré Město", "Baráčky", "Bohumín, náves"],
	["Nádraží", "Kamenice, nádraží", "Hradějčín, nádraží"],
	[]]
# u Nadrazi se autobus neotoci: tyhle linky jedou zpatky druhou pulkou okruhu, takze maji jine zastavky
const TRASY_ZP = {
	5: ["Vrakoviště", "Derby aréna", "Offroad", "Nádraží", "Sídliště", "Továrna"],
	7: ["Benzinka", "Vrakoviště", "Derby aréna", "Offroad", "U Lomu", "Nádraží", "Náves", "Sídliště", "Činžáky", "Trolejbusová čtvrť", "Nové sídliště", "Náměstí", "Jižní točna", "Květinová", "Velký kruhák"]}
# o vikendu se od Vozovny vraci kolem cele Navsi, take bez otaceni
const ZP_VIK = ["Vozovna", "U Komína", "Nádraží", "Náves", "Sídliště", "Činžáky", "Trolejbusová čtvrť", "Nové sídliště", "Náměstí", "Jižní točna", "Květinová", "Velký kruhák"]
var linka = 1
var padla = false            # noc: ridic nema smenu, tabule jsou zhasnute
var zpatky = false           # linka jede z konecne nazpet

static var u_nadrazi = false   # od dne 14 jezdi linka 24 po nove silnici pred hlavnim nadrazim
static var u_parku = false     # od dne 14 je Tovarna (Hlavni nadrazi) az za Vozovnou
const MESTO24 = ["Trolejbusová čtvrť", "Nové sídliště", "Náměstí", "Jižní točna", "Květinová", "Velký kruhák"]
const ZAPAD24 = ["Benzinka", "Vrakoviště", "Derby aréna", "Offroad", "U Lomu"]
static func zast_l(i, vikend, zp = false, kl = false):
	if LINKY[i][0] == "24" and (u_nadrazi or zp and not vikend and not kl):
		var R = MESTO24.duplicate()
		if not u_nadrazi:            # normalni vuz se u Lomu vytoci na U Komína
			return ZAPAD24 + ["U Komína", "Vozovna", "Továrna", "Činžáky"] + R
		if zp and vikend:
			return ["Vozovna", "Činžáky"] + R
		if zp:                       # kloubovy vuz se tam nevytoci, jede kolem Navsi
			return ZAPAD24 + (["Nádraží", "Náves", "Sídliště", "Vozovna", "Továrna", "U Komína"] if kl else []) + ["Hlavní nádraží"] + R
		R.reverse()
		return R + ["Hlavní nádraží"] + (["U Komína", "Továrna", "Vozovna"] if vikend else ["Nádraží", "Benzinka"])
	# linka 24 jezdi v pracovni dny az k benzince, o vikendu konci u Vozovny
	var L = TRASY_L[i]
	if vikend and LINKY[i][0] == "24":
		L = ZP_VIK.duplicate() if zp else L.slice(0, L.find("Vozovna") + 1)
		if zp and u_parku:
			L[0] = "Továrna"
		zp = false
	elif zp and TRASY_ZP.has(i):
		L = TRASY_ZP[i]
		zp = false
	L = L.duplicate()
	if zp:
		L.reverse()
	var a = L.find("Továrna")
	var b = L.find("Vozovna")
	if u_parku and a >= 0 and b >= 0 and absi(a - b) == 1:
		L[a] = "Vozovna"
		L[b] = "Továrna"
	return L

func zast_ted(zp = false):
	return H.uzav.uprav(zast_l(linka, H.vlaky.vikend(), zp, T.has("kloub")))

func _cesty():
	if u_nadrazi and LINKY[linka][0] == "24":
		return "NOVÉ SÍDLIŠTĚ, HLAVNÍ NÁDRAŽÍ"
	return "ČINŽÁKY, TOVÁRNU" if _vik24() else CESTY[linka]

func _vik24():
	return LINKY[linka][0] == "24" and H.vlaky.vikend()

func zastavky_linky():
	# co ukazuje jizdni rad uvnitr vozu
	if led_stav == 1:
		return []
	if H.trasa_plati():
		return H.trasa_l().map(func(x): return x["n"])
	if led["vlastni"]:
		return []
	return zast_ted(zpatky)

func otoc_linku():
	zpatky = not zpatky
	_popis_linky()

func _rad(kde, p, ry, w = 0.8, h = 1.26):
	# tabulka linky uvnitr vozu: cislo, cil, vsechny zastavky a sipka u te pristi
	var u = Node3D.new()
	u.transform = Transform3D(Basis(Vector3.UP, ry), p)
	kde.add_child(u)
	var Q = []
	for q in [[Vector3(0, 0, -0.012), Vector2(w + 0.03, h + 0.03), Color(0.2, 0.22, 0.25)], [Vector3(0, 0, -0.004), Vector2(w, h), Color(0.97, 0.97, 0.94)], [Vector3(0, h * 0.5 - 0.075, 0.0), Vector2(w, 0.15), Color(0.1, 0.42, 0.2)], [Vector3.ZERO, Vector2(w, 0.05), Color(1.0, 0.85, 0.25)]]:
		var b = MeshInstance3D.new()
		b.mesh = BoxMesh.new()
		b.mesh.size = Vector3(q[1].x, q[1].y, 0.008)
		var m = StandardMaterial3D.new()
		m.albedo_color = q[2]
		b.material_override = m
		b.position = q[0]
		u.add_child(b)
		Q.append(b)
	var z = [null, "rad", w, h, Q[3], []]
	for i in range(17):
		var l = Label3D.new()
		l.font_size = 48
		l.outline_size = 0
		l.double_sided = false
		l.modulate = Color(0.08, 0.08, 0.1) if i > 0 else Color.WHITE
		l.position.z = 0.009
		l.visibility_range_end = 25.0
		u.add_child(l)
		z[5].append(l)
	z[0] = z[5][0]
	tabule.append(z)

func _popis_radu(x):
	var w = x[2]
	var h = x[3]
	var L = zastavky_linky()
	var P = H.pristi_jmeno(self) if H.v_aute == self else ""
	var s = str(L, P, cislo(), smer())
	if x[4].get_meta("s", "") == s:
		return
	x[4].set_meta("s", s)
	_napis(x[5][0], (cislo() + "  " if cislo() != "" else "") + "► " + smer(), -w * 0.48, w * 0.48, h * 0.5 - 0.075, 0.13)
	x[4].visible = false
	var n = mini(L.size(), 16)
	var r = minf((h - 0.17) / maxi(n, 1), 0.14)
	for i in range(1, 17):
		var l = x[5][i]
		l.text = ""
		if i > n:
			continue
		var y = h * 0.5 - 0.16 - r * (i - 0.5)
		var ted = P != "" and (P == L[i - 1] or P.begins_with(L[i - 1] + " ("))
		l.text = ("► " if ted else "•  ") + H.stavby.nazev(L[i - 1])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		l.pixel_size = minf(r * 0.8 / 64.0, w * 0.92 / ThemeDB.fallback_font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x)
		l.position = Vector3(-w * 0.46, y, l.position.z)
		if ted:
			x[4].visible = true
			x[4].position.y = y
			x[4].mesh.size.y = r * 0.95
var tabule = []              # [Label3D, druh, sirka, vyska]
var tab_t = 0.0
var tab_text = ""

func _deska(kde, p, ry, w, h, co, led):
	var u = Node3D.new()
	u.transform = Transform3D(Basis(Vector3.UP, ry), p)
	kde.add_child(u)
	var b = MeshInstance3D.new()
	b.mesh = BoxMesh.new()
	b.mesh.size = Vector3(w, h, 0.03 if not led else 0.05)
	var m = StandardMaterial3D.new()
	var cerna = led or co.begins_with("cil")
	m.albedo_color = Color(0.03, 0.03, 0.035) if cerna else Color(0.96, 0.95, 0.9)
	m.roughness = 0.5
	b.material_override = m
	b.position.z = -0.02 if not led else -0.03
	u.add_child(b)
	var l = Label3D.new()
	l.font_size = 64
	l.outline_size = 0
	l.shaded = not led
	l.modulate = Color(1.0, 0.7, 0.16) if led else (Color(0.97, 0.96, 0.9) if cerna else Color(0.06, 0.06, 0.07))
	l.double_sided = false
	l.position.z = 0.004
	u.add_child(l)
	if led:                      # mrizka pres pismo = jednotlive diody
		var q = MeshInstance3D.new()
		q.mesh = QuadMesh.new()
		q.mesh.size = Vector2(w, h)
		var g = StandardMaterial3D.new()
		g.albedo_texture = H.tex_led
		g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		g.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		g.uv1_scale = Vector3(w / 0.0125, h / 0.0125, 1)
		g.render_priority = 2
		q.material_override = g
		q.position.z = 0.008
		u.add_child(q)
	var z = [l, co, w, h]
	if co == "led":              # velke cislo vlevo, cil a pod nim "pres"
		for k in range(2):
			var d = l.duplicate()
			u.add_child(d)
			z.append(d)
	tabule.append(z)

func _tabule():
	var PX = PI * 0.5
	if typ == "zaks1":
		_deska(mdl, Vector3(5.29, 2.28, 0), PX, 1.7, 0.22, "cil", false)
		_deska(mdl, Vector3(5.21, 1.43, 0.72), PX, 0.36, 0.3, "cislo", false)
		_deska(mdl, Vector3(3.45, 1.5, 1.155), 0.0, 0.36, 0.3, "cislo", false)
		_deska(mdl, Vector3(2.87, 1.46, 1.155), 0.0, 0.76, 0.24, "cil2", false)
		_deska(mdl, Vector3(3.6, 1.5, -1.155), PI, 0.36, 0.3, "cislo", false)
		_deska(cl2, Vector3(-3.6, 1.5, 1.155), 0.0, 0.36, 0.3, "cislo", false)
		_deska(cl2, Vector3(-6.9, 1.62, 0.6), -PX, 0.36, 0.3, "cislo", false)
	elif typ == "zaks2":
		_deska(mdl, Vector3(5.225, 2.285, 0), PX, 1.7, 0.32, "led", true)
		for s in [0.0, PI]:
			_deska(mdl, Vector3(2.45, 2.28, 1.225 if s == 0.0 else -1.225), s, 1.9, 0.27, "led", true)
			_deska(cl2, Vector3(-3.1, 2.28, 1.225 if s == 0.0 else -1.225), s, 1.9, 0.27, "led", true)
		_deska(cl2, Vector3(-7.09, 2.27, 0), -PX, 1.6, 0.3, "led", true)
		_deska(mdl, Vector3(3.3, 2.32, 0.1), -PX, 1.3, 0.13, "pristi", true)
	elif typ == "c18":
		_deska(mdl, Vector3(5.335, 2.29, 0), PX, 1.9, 0.27, "led", true)
		for s in [0.0, PI]:
			_deska(mdl, Vector3(2.45, 2.28, 1.215 if s == 0.0 else -1.215), s, 1.9, 0.27, "led", true)
			_deska(cl2, Vector3(-3.1, 2.28, 1.215 if s == 0.0 else -1.215), s, 1.9, 0.27, "led", true)
		_deska(cl2, Vector3(-6.94, 2.27, 0), -PX, 1.6, 0.28, "led", true)
		_deska(mdl, Vector3(3.3, 2.32, 0.1), -PX, 1.3, 0.13, "pristi", true)
	elif typ in ["t30", "c10"]:
		_deska(mdl, Vector3(4.70, 2.29, 0), PX, 1.9, 0.27, "led", true)
		for s in [0.0, PI]:
			_deska(mdl, Vector3(1.815, 2.28, 1.215 if s == 0.0 else -1.215), s, 1.9, 0.27, "led", true)
		_deska(mdl, Vector3(-4.70, 2.27, 0), -PX, 1.6, 0.28, "led", true)
		_deska(mdl, Vector3(2.665, 2.32, 0.1), -PX, 1.3, 0.13, "pristi", true)
	elif typ == "century":
		_deska(mdl, Vector3(5.2, 2.29, 0), PX, 1.7, 0.32, "led", true)
		for s in [0.0, PI]:
			_deska(mdl, Vector3(2.45, 2.28, 1.215 if s == 0.0 else -1.215), s, 1.9, 0.27, "led", true)
		_deska(mdl, Vector3(-5.5, 2.27, 0), -PX, 1.5, 0.3, "led", true)
		_deska(mdl, Vector3(3.3, 2.32, 0.1), -PX, 1.3, 0.13, "pristi", true)
	if tabule.size() > 0:        # pro cestujici uvnitr: za kabinou ridice a u zadnich dveri
		_rad(mdl, Vector3(3.345 - zkr, 1.44, -0.63), -PX)
		if typ != "zaks1":
			_deska(mdl, Vector3(3.3 - zkr, 2.17, 0.1), -PX, 1.3, 0.13, "cil_in", true)
		if cl2 != null:
			_rad(cl2, Vector3(-1.95, 1.6, -1.09), 0.0, 0.62, 0.92)
		else:
			_rad(mdl, Vector3(-1.75 + zkr, 1.6, -1.09), 0.0, 0.62, 0.92)
	if druh != "auto":
		_evc()
		_stop_led()
	if typ == "t30":
		linka = 7                # moje linka 24
	_popis_linky()

const LED_BARVY = [Color(1.0, 0.7, 0.16), Color(1.0, 0.22, 0.12), Color(0.3, 1.0, 0.35), Color(0.4, 0.75, 1.0), Color(1.0, 1.0, 0.95), Color(1.0, 0.4, 0.9)]
const LED_JMENA = ["ORANŽOVÁ", "ČERVENÁ", "ZELENÁ", "MODRÁ", "BÍLÁ", "RŮŽOVÁ"]
const LED_EFEKTY = ["DVA ŘÁDKY", "BĚŽÍCÍ PŘES", "JEN CÍL", "BLIKÁ"]
var led = {"vlastni": false, "cislo": "7", "text": "", "text2": "", "barva": 0, "efekt": 0, "hlas": true, "rozhlas": false}

func dalsi_linka():
	linka = (linka + 1) % LINKY.size()
	zpatky = false
	led["vlastni"] = false
	led_stav = 0
	_popis_linky()
	return ("LINKA " + cislo() + ": " if cislo() != "" else "") + smer()

func cislo():
	if led_stav == 1:
		return ""
	return led["cislo"] if led["vlastni"] else LINKY[linka][0]

func smer():
	if led_stav == 1:
		return "MANIPULAČNÍ JÍZDA"
	if zpatky and not led["vlastni"] and not TRASY_L[linka].is_empty():
		return H.stavby.nazev(TRASY_L[linka][0].to_upper())
	return led["text"] if led["vlastni"] else H.stavby.nazev(("TOVÁRNA" if u_parku and not u_nadrazi else "VOZOVNA") if _vik24() else LINKY[linka][1])

func druhy_text():
	if led_stav == 1:
		return "NENASTUPUJTE"
	if zpatky and not led["vlastni"]:
		var C = Array((_cesty()).split(", "))
		C.reverse()
		return H.stavby.nazev(", ".join(C))
	return led["text2"] if led["vlastni"] else H.stavby.nazev(_cesty())

func pres():
	var s = druhy_text()
	if s == "" or led_stav == 1 or (not led["vlastni"] and linka == LINKY.size() - 1):
		return s
	return "PŘES: " + s

func _napis(l, s, x0, x1, y, h, max_h = 0.86):
	# text vepsany do obdelniku x0..x1 kolem vysky y
	var r = s.count("\n") + 1
	var w = 1.0
	for q in s.split("\n"):
		w = maxf(w, ThemeDB.fallback_font.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, 64).x)
	l.text = s
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.pixel_size = minf(h * max_h / (64.0 * r * (1.0 if r == 1 else 1.3)), (x1 - x0) * 0.96 / w)
	l.position.x = (x0 + x1) * 0.5
	l.position.y = y

func _popis_linky():
	_stop_krok()
	var f = ThemeDB.fallback_font
	var ven = led_stav == 1 or led_stav == 0 and not padla
	var zap = dily["baterie"]["je"] and ven
	for x in tabule:
		var l = x[0]
		if x[1] in ["cislo", "cil", "cil2"]:
			l.visible = ven
		var w = x[2]
		var h = x[3]
		match x[1]:
			"rad":
				_popis_radu(x)
			"cil_in":
				l.modulate = LED_BARVY[led["barva"]]
				l.visible = zap
				_napis(l, (cislo() + "  " if cislo() != "" else "") + "► " + smer(), -w * 0.5, w * 0.5, 0.0, h)
			"cislo":
				_napis(l, cislo() if cislo() != "" else "–", -w * 0.5, w * 0.5, 0.0, h)
			"cil":
				_napis(l, smer(), -w * 0.5, w * 0.5, 0.0, h)
			"cil2":
				_napis(l, smer() + ("\n" + pres().to_lower() if pres() != "" else ""), -w * 0.5, w * 0.5, 0.0, h)
			"pristi":
				l.modulate = LED_BARVY[led["barva"]]
				l.visible = zap
				var z = H.pristi_jmeno(self)
				_napis(l, "PŘÍŠTÍ: " + z.to_upper() if fmod(tab_t, 7.0) < 4.5 and z != "" else H.vlaky.cas_text() + "   LINKA " + cislo(), -w * 0.5, w * 0.5, 0.0, h)
			"led":
				var sviti = zap and (led["efekt"] != 3 or fmod(tab_t, 1.2) < 0.75)
				for k in [0, 4, 5]:
					x[k].modulate = LED_BARVY[led["barva"]]
					x[k].visible = sviti
				var xl = -w * 0.49
				if cislo() != "":
					var ps = h * 0.98 / 64.0
					var cw = minf(f.get_string_size(cislo(), HORIZONTAL_ALIGNMENT_LEFT, -1, 64).x * ps / 0.96, w * 0.3)
					_napis(x[4], cislo(), xl, xl + cw, 0.0, h, 0.98)
					xl += cw + w * 0.03
				else:
					x[4].text = ""
				var p = pres()
				if led["efekt"] == 2 or p == "":
					_napis(l, smer(), xl, w * 0.49, 0.0, h)
					x[5].text = ""
					continue
				_napis(l, smer(), xl, w * 0.49, h * 0.2, h * 0.54, 0.95)
				if led["efekt"] != 1:
					_napis(x[5], p, xl, w * 0.49, -h * 0.26, h * 0.42, 0.95)
					continue
				# bezici spodni radek: po znacich se posouva okno
				var cely = p + "     *     "
				var ps2 = h * 0.42 * 0.95 / 64.0
				var o = int(tab_t * 5.0) % cely.length()
				cely = cely.substr(o) + cely.substr(0, o)
				while cely.length() < 60:
					cely += cely
				var n = 1
				while f.get_string_size(cely.substr(0, n + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 64).x * ps2 < w * 0.49 - xl:
					n += 1
				x[5].horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
				x[5].position = Vector3(xl, -h * 0.26, x[5].position.z)
				x[5].pixel_size = ps2
				x[5].text = cely.substr(0, n)

# ------------------------------------------------------------ VYBAVA 90. LET (Lux 2.0)
var displej = null
var airbag = null

func _vybava():
	var pal = mdl.find_child("Palubka", true, false)
	if T.has("displej"):
		displej = Label3D.new()
		displej.font_size = 48
		displej.pixel_size = 0.0007
		displej.outline_size = 0
		displej.shaded = false
		displej.modulate = Color(0.3, 1.0, 0.6)
		var dp = T.get("displej_p", Vector3(-0.192, 0.0, 0.1))
		displej.position = dp + Vector3(-0.013, 0, 0)
		displej.rotation.y = -PI * 0.5
		pal.add_child(displej)
		var b = MeshInstance3D.new()
		b.mesh = BoxMesh.new()
		b.mesh.size = Vector3(0.02, 0.055, 0.3)
		var m = StandardMaterial3D.new()
		m.albedo_color = Color(0.02, 0.05, 0.04)
		b.material_override = m
		b.position = dp
		pal.add_child(b)
	if T.has("airbag"):
		airbag = MeshInstance3D.new()
		airbag.mesh = SphereMesh.new()
		airbag.mesh.radius = 0.24
		airbag.mesh.height = 0.34
		var m = StandardMaterial3D.new()
		m.albedo_color = Color(0.93, 0.92, 0.88)
		m.roughness = 1.0
		airbag.material_override = m
		airbag.transform = Transform3D(Basis(Vector3.BACK, PI * 0.5 - 0.42), Vector3(-0.46, 0.06, -0.385))
		airbag.visible = false
		pal.add_child(airbag)

func _efekty():
	zvuk = AudioStreamPlayer3D.new()
	zvuk.stream = H.zvuky["t89" if T.has("krehky") else ("trolej" if druh == "trolejbus" else "motor")]
	zvuk.unit_size = 7.0
	zvuk.max_distance = 120.0
	add_child(zvuk)
	kour = CPUParticles3D.new()
	var q = QuadMesh.new()
	q.size = Vector2(0.5, 0.5)
	kour.mesh = q
	kour.material_override = H.mat_kour
	kour.amount = 26
	kour.lifetime = 2.2
	kour.local_coords = false
	kour.direction = Vector3(0, 1, 0)
	kour.spread = 18.0
	kour.gravity = Vector3(0, 0.5, 0)
	kour.initial_velocity_min = 0.6
	kour.initial_velocity_max = 1.3
	kour.scale_amount_min = 0.7
	kour.scale_amount_max = 1.8
	var g = Gradient.new()
	g.set_color(0, Color(0.5, 0.5, 0.52, 0.55))
	g.set_color(1, Color(0.7, 0.7, 0.72, 0.0))
	kour.color_ramp = g
	kour.emitting = false
	kour.position = _domov_v(dily["motor"]["uzly"][0]).origin + Vector3(0, 0.3, 0)
	add_child(kour)
	for s in [-1.0, 1.0]:
		var l = SpotLight3D.new()
		l.position = Vector3(s * (0.58 if druh == "auto" else 0.8), 0.65, -2.1 if druh == "auto" else -5.4)
		l.rotation.x = -0.07
		l.spot_range = 45.0
		l.spot_angle = 30.0
		l.light_energy = 5.0
		l.light_color = Color(1.0, 0.94, 0.8)
		l.visible = false
		add_child(l)
		refl.append(l)

# ------------------------------------------------------------ STAVBA
func jde_na(id):
	# co jeste chybi, aby sel dil namontovat ("" = jde to)
	for p in dily[id]["potreba"]:
		if not dily[p]["je"]:
			return dily[p]["jm"]
	return "díl z vrakoviště" if dily[id].get("pryc", false) else ""

func brani(id):
	# ktery namontovany dil brani demontazi
	for k in dily:
		if dily[k]["je"] and id in dily[k]["potreba"]:
			return dily[k]["jm"]
	return ""

func poloz(id, misto):
	# demontovany dil lezi na palete
	var d = dily[id]
	d["je"] = false
	d["dotah"] = 0.0
	d["venku"] = misto
	for u in d["uzly"]:
		u.visible = true
		u.top_level = true
		var rel = _domov_v(u)
		rel.origin -= _domov_v(d["uzly"][0]).origin
		u.global_transform = misto * rel
	for nm in panty:
		if panty[nm]["u"] in d["uzly"]:
			panty[nm]["stav"] = 0.0
			panty[nm]["cil"] = 0.0
	if id.begins_with("kolo_"):
		_kolo(id, false)

func _kolo(id, je):
	var w = kola[id.substr(5).to_upper()]
	w.wheel_radius = T["r"] if je else 0.12
	w.wheel_friction_slip = T["slip"] if je else 0.5

func namontuj(id, hned = false):
	var d = dily[id]
	if d["je"] or d["leti"]:
		return
	d["leti"] = true
	d["zdravi"] = d["max"]
	if hned:
		_hotovo(id)
		return
	var tw = create_tween()
	tw.set_parallel(true)
	for u in d["uzly"]:
		var cil = u.get_parent().global_transform * d["domov"][u]
		var a = u.global_transform
		tw.tween_method(func(k):
			var x = a.interpolate_with(cil, k)
			x.origin.y += sin(k * PI) * 0.9
			u.global_transform = x, 0.0, 1.0, 0.75).set_trans(Tween.TRANS_SINE)
	tw.chain().tween_callback(_hotovo.bind(id))

func _hotovo(id):
	var d = dily[id]
	d["leti"] = false
	d["je"] = true
	d.erase("pryc")
	d["dotah"] = maxf(d["dotah"], 0.3)
	for u in d["uzly"]:
		u.top_level = false
		u.transform = d["domov"][u]
		u.visible = true
		_narovnej(u)
	if id.begins_with("kolo_"):
		_kolo(id, true)
	H.zvuk3("cvak", global_position)

func dotahni(id, k):
	var d = dily[id]
	d["dotah"] = minf(1.0, d["dotah"] + k)
	d["zdravi"] = minf(d["max"], d["zdravi"] + d["max"] * k)
	if d["dotah"] >= 1.0 and d["zdravi"] >= d["max"]:
		if id == "motor":
			porucha = false
		for u in d["uzly"]:
			_narovnej(u)
		return true
	return false

func stav_dilu(id):
	return dily[id]["zdravi"] / dily[id]["max"]

var nova89 = false
func _moje89():
	var q = (H.zav.vr if H.zav != null and not H.zav.vr.is_empty() else H.zav_s.get("vr", {})).get("t89")
	return q is Dictionary and bool(q.get("ted", false))

func hotovost():
	var n = 0
	for id in dily:
		if dily[id]["je"]:
			n += 1
	return float(n) / dily.size()

func najdi_dil(S, id):
	# kde ve skladu lezi dil, ktery sem patri
	for i in range(S.size()):
		if S[i]["id"] == id and (S[i]["typ"] == "t89" or id == "motor" and S[i]["typ"] == "c10") and (id != "motor" or S[i]["typ"] == dily[id].get("typ", typ)):
			return i
	return -1

func chybi_dilu():
	return dily.values().filter(func(d): return d.get("pryc", false)).size()

func doplneni(S):
	# prodane a ulozene dily T89 se nevrati samy; co je ve skladu, to se vezme
	for id in poradi:
		if dily[id].get("pryc", false):
			var i = najdi_dil(S, id)
			if i >= 0:
				S.remove_at(i)
				dily[id].erase("pryc")
				dily[id]["zdravi"] = dily[id]["max"]

func oprav_vse():
	for v in volne:
		if is_instance_valid(v):
			v.queue_free()
	volne.clear()
	for id in poradi:
		var d = dily[id]
		if d.get("pryc", false):
			continue
		if not d["je"]:
			d["leti"] = false
			namontuj(id, true)
		d["zdravi"] = d["max"]
		d["dotah"] = 1.0
		for u in d["uzly"]:
			_narovnej(u)
	for nk in ["Karoserie", "Karoserie2"] if typ != "t89" else ["Karoserie__z", "Karoserie2__z"]:
		if mdl.find_child(nk, true, false) != null:
			_narovnej(mdl.find_child(nk, true, false))
	porucha = false
	demolice = false
	preval = 0
	kul_strecha = 0
	kuli = false
	bouly.clear()
	_cekaji.clear()
	_hotove.clear()
	if _uloha >= 0:
		WorkerThreadPool.wait_for_task_completion(_uloha)
		_uloha = -1
		_davka = null
	ohen = 0.0
	dohoriva = 0.0
	doutna = 0.0
	if vyhorely:
		vyhorely = false
		_zcernej(false)
	_kola_krivo()
	for nm in panty:
		panty[nm]["zapadka"] = 1.0
	if airbag != null:
		airbag.visible = false
	teplota = 20.0
	palivo = maxf(palivo, 30.0)
	spina = 0.0

# ------------------------------------------------------------ OTEVIRANI
func dvere_volno(nm):
	# jsou dvere aspon pootevrene? (i zaseknute v pulce)
	return panty.has(nm) and panty[nm]["cil"] > 0.05

func prepni(nm, otevrit = null):
	var p = panty[nm]
	var o = p["cil"] < 0.05 if otevrit == null else otevrit      # co je pootevrene, to se zavre
	for k in panty:
		if k == nm or (p["sk"] != "" and panty[k]["sk"] == p["sk"]):
			panty[k]["cil"] = 1.0 if o else 0.0
			panty[k]["zapadka"] = maxf(panty[k]["zapadka"], 0.4)
			panty[k]["ruka"] = t
	H.zvuk3("dvere", global_position)

func _panty(delta):
	for nm in panty:
		var p = panty[nm]
		var u = p["u"]
		if u.top_level or not u.visible:
			continue
		var cil = p["cil"]
		if p["zapadka"] <= 0.0:
			cil = clampf(0.35 + 0.25 * sin(t * 7.0 + u.position.x * 3.0) * minf(1.0, linear_velocity.length() * 0.12), 0.0, 1.0)   # vyrazena zapadka: pleskani
		if p["stav"] == cil:
			continue
		p["stav"] = move_toward(p["stav"], cil, delta * 1.9)
		if p["osa"] == "okno":       # sklo sjizdi do dveri
			var k = 1.0 - 0.98 * p["stav"]
			u.transform = p["domov"] * Transform3D(Basis.IDENTITY.scaled(Vector3(1, k, k)), Vector3.ZERO)
			continue
		if p["osa"] == "posun":
			u.transform = p["domov"] * Transform3D(Basis.IDENTITY, Vector3(-0.5 * p["stav"], 0.035 * minf(1.0, p["stav"] * 4.0), 0))
			continue
		var ax = {"x": Vector3.RIGHT, "y": Vector3.UP, "z": Vector3.BACK}[p["osa"]]
		u.transform = p["domov"] * Transform3D(Basis(ax, p["uhel"] * smoothstep(0.0, 1.0, p["stav"])), Vector3.ZERO)
		var kl = p["sk"] if p["sk"] != "" else nm
		if dvere_blok.has(kl):
			dvere_blok[kl].disabled = p["stav"] > 0.5

func otevreno(sk):
	for nm in panty:
		if panty[nm]["sk"] == sk or nm == sk:
			return panty[nm]["stav"] > 0.6
	return false

# ------------------------------------------------------------ JIZDA
func proc_nejede():
	if demolice:
		return "Vůz je zdemolovaný. Oprav ho v dílně."
	if vyhorely:
		return "Vůz vyhořel. Oprav ho v dílně."
	if porucha and dily["motor"]["je"] and ohen <= 0.0 and not prevraceny:
		return "Motor je mimo provoz. Vystup, otevři vzadu kryt motoru a oprav ho."
	if ohen > 0.0:
		return "Hoří motor! Vystup a uhas ho."
	if prevraceny:
		return "Vůz leží převrácený. Otoč ho na kola."
	for id in ["motor", "baterie", "palubka", "napravy"]:
		if not dily[id]["je"]:
			return "Chybí: " + dily[id]["jm"]
	for id in ["kolo_pl", "kolo_pp", "kolo_zl", "kolo_zp"] + (["napr_1", "napr_3", "kola3", "kola3p", "kardan", "volant"] if typ == "t89" else []):
		if not dily[id]["je"]:
			return "Chybí: " + dily[id]["jm"]
	if stav_dilu("motor") <= 0.12:
		return "Motor je zničený. Oprav ho."
	if druh != "trolejbus" and palivo <= 0.0:
		return "Prázdná nádrž."
	return ""

func ma_proud():
	return druh != "trolejbus" or na_troleji or (bat_pohon and aku > 0.0) or nouze > 0.0

func klicek():
	if bezi:
		bezi = false
		return "Motor vypnut"
	var p = proc_nejede()
	if p != "":
		H.zvuk3("starter", global_position)
		return p
	start_t = 0.7 if druh != "trolejbus" else 0.2
	H.zvuk3("starter" if druh != "trolejbus" else "cvak", global_position)
	return "Startuji…"

func rychlost():
	return -linear_velocity.dot(global_basis.z)

func _physics_process(delta):
	t += delta
	if vrak:
		_panty(delta)
		return
	naraz_cd -= delta
	_bahno(delta)
	_kocky(delta)
	sklo_t -= delta
	_prevrat(delta)
	_boule_krok()
	_pozar(delta)
	if cl2 != null:
		_kloub()
	_panty(delta)
	if zl_v != null:
		_zlobi(delta)
	if start_t > 0.0:
		start_t -= delta
		if start_t <= 0.0:
			bezi = true
			rucka = false
	var v = rychlost()
	if bezi and proc_nejede() != "":
		bezi = false
		if ridic:
			H.zprava(proc_nejede())
	var zdr = stav_dilu("motor") if dily["motor"]["je"] else 0.0
	var vykon = 0.25 + 0.75 * zdr
	var F = 0.0
	var br = 0.0
	var pl = plyn if ridic or ai else 0.0
	var bz = brzdi if ridic or ai else 0.0
	zpet = bezi and bz > 0.0 and v < 0.6
	if druh == "trolejbus":
		tyce_nahore = dily["sberace"]["je"] and (typ != "t89" or dily["tyc_l"]["je"] and dily["tyc_p"]["je"]) and not sber_dole and H.trolej_blizko(global_position) < (4.9 if tyce_nahore else 4.2)
		na_troleji = tyce_nahore and dily["odpory"]["je"] and H.proud
	var vm = T["vmax"] if mot == T else (T["vmax"] + mot["vmax"]) * 0.5
	nouze = 0.0 if na_troleji else maxf(0.0, nouze - delta)
	if druh == "trolejbus" and not na_troleji:
		if not (bat_pohon and aku > 0.0) and nouze > 0.0:
			vm = 4.0
			vykon *= 0.7
		elif ma_proud():
			vm = 17.0 if T.has("parcial") else 11.0            # na baterii pomaleji
			vykon *= 0.85 if T.has("parcial") else 0.6
		else:
			vykon = 0.0          # bez elektriny nejede
	elif druh == "trolejbus" and not bat_pohon and H.sez.namrzlo():
		# led na troleji: sberace jiskri a vuz bez baterie skube
		vykon *= 0.55 if fmod(t, 3.1) > 0.35 else 0.0
		vm = minf(vm, 9.0)
	if druh == "trolejbus" and bat_pohon:
		var u = H.u_nabijecky(self)
		if na_troleji or u:
			aku = minf(100.0, aku + delta * (6.0 if u else (2.5 if T.has("parcial") else 1.5)))
		elif bezi:
			aku = maxf(0.0, aku - delta * ((0.03 + pl * 0.15) if T.has("parcial") else (0.08 + pl * 0.4)))
	if bezi:
		if zpet:
			F = -mot["sila"] * 0.55 * bz * vykon * clampf(1.0 - absf(v) / (6.0 if vm > 6.0 else 3.0), 0.0, 1.0)
		elif bz > 0.0:
			br = bz
		if pl > 0.0:
			if v < -0.6:
				br = pl
			else:
				F = mot["sila"] * pl * vykon * clampf(1.25 - v / vm, 0.0, 1.0) / (1.0 + maxf(0.0, v) * 0.035)
	elif bz > 0.0:
		br = bz
	if pl == 0.0 and bz == 0.0:
		br = 0.03 if absf(v) > 0.4 else 0.15
	if rucka or not (ridic or ai):
		br = 1.0
	engine_force = 0.0
	for k in kola:
		var w = kola[k]
		var zk = "kolo_" + k.to_lower()
		var je = dily[zk]["je"]
		if w.use_as_traction:
			w.engine_force = -F * 0.5 if je else 0.0
		w.brake = br * T["brzda"] * (1.0 if je else 0.6)
		if je:
			w.wheel_friction_slip = T["slip"] * H.sez.trenie() * (0.55 + 0.45 * stav_dilu(zk)) * (1.0 - 0.42 * v_bahne) * (0.75 if rucka and absf(v) > 3.0 and k[0] == "Z" else 1.0)
	var rejd = T["rejd"] / (1.0 + absf(v) * (0.055 if druh == "auto" else 0.075))
	var krivo = (1.0 - stav_dilu("napravy")) * 0.06
	steering = -volant * rejd + krivo
	_motor(delta, v, pl, zdr)
	_interier(delta, v)
	minv = linear_velocity

func _motor(delta, v, pl, zdr):
	var cil = 0.0
	if bezi:
		var rozsah = [0.0, 9.0, 16.0, 26.0, 60.0]
		if druh != "auto":
			rozsah = [0.0, 6.0, 11.0, 17.0, 40.0]
		stupen = clampi(stupen, 1, 4)
		var av = absf(v)
		if av > rozsah[stupen] and stupen < 4:
			stupen += 1
		elif stupen > 1 and av < rozsah[stupen - 1] * 0.8:
			stupen -= 1
		cil = clampf(0.16 + 0.78 * av / rozsah[stupen] * (1.0 if stupen < 4 else 1.35) + pl * 0.1, 0.16, 1.0)
		if druh == "trolejbus":
			cil = clampf(av / T["vmax"], 0.02, 1.0)
		else:
			palivo = maxf(0.0, palivo - (0.025 + pl * 0.12) * (1.0 if druh == "auto" else 0.7) * delta)
		var chl = stav_dilu("chladic") if dily.has("chladic") and dily["chladic"]["je"] else (1.0 if druh == "trolejbus" else 0.0)
		teplota += ((62.0 + 26.0 * pl + (1.0 - chl) * 90.0) - teplota) * delta * 0.03
		if teplota > 118.0:
			dily["motor"]["zdravi"] = maxf(0.0, dily["motor"]["zdravi"] - 9.0 * delta)
			if ridic and fmod(t, 5.0) < delta:
				H.zprava("Motor se přehřívá! Zkontroluj chladič.")
	else:
		teplota = move_toward(teplota, 20.0, delta * 1.5)
	ot = lerpf(ot, cil, minf(1.0, delta * 6.0))
	if bezi:
		if not zvuk.playing:
			zvuk.play()
		zvuk.pitch_scale = (0.55 + ot * 1.75) * mot["ton"] * (1.0 + (0.05 * sin(t * 31.0) if zdr < 0.4 else 0.0))
		zvuk.volume_db = (6.0 if porucha_typ() else 0.0) + lerpf(-15.0, -4.0, clampf(ot * 0.7 + pl * 0.4, 0.0, 1.0))
	elif zvuk.playing:
		zvuk.stop()
	var vet = dily["motor"]["uzly"][0].find_child("Vetrak", true, false)
	if vet != null and bezi:
		vet.rotate_object_local(Vector3.BACK if druh != "auto" else Vector3.RIGHT, delta * (6.0 + ot * 40.0))
	# motor se na mistech trese
	if dily["motor"]["je"] and not dily["motor"]["leti"]:
		var u = dily["motor"]["uzly"][0]
		u.position = dily["motor"]["domov"][u].origin + (Vector3(0, sin(t * 70.0) * 0.0025, cos(t * 57.0) * 0.002) if bezi and druh != "trolejbus" else Vector3.ZERO)

func _interier(delta, v):
	if not tabule.is_empty():
		tab_t += delta
		if fmod(tab_t, 0.2) < delta:
			_popis_linky()
	if displej != null:
		displej.text = "%d km/h   %s" % [int(absf(v) * 3.6), H.vlaky.cas_text()] if bezi else T["jm"].split(" ", true, 1)[1].get_slice(" (", 0).to_upper() + "   " + H.vlaky.cas_text()
	var pal = dily["palubka"]["uzly"][0] if typ != "t89" else mdl.find_child("Palubka", true, false)
	var vo = pal.find_child("Volant", true, false)
	var sk = 0.42 if druh == "auto" else 0.95
	if not vo.top_level:
		vo.basis = Basis(Vector3(cos(sk), -sin(sk), 0).normalized(), volant * (2.4 if druh == "auto" else 3.4))
	var m = 140.0 if druh == "auto" else 100.0
	_ruc(pal, "Rucka_rych", absf(v) * 3.6 / m)
	_ruc(pal, "Rucka_ot", ot * (0.95 if druh != "trolejbus" else 0.0) + (plyn * 0.8 if druh == "trolejbus" and bezi and ridic and ma_proud() else 0.0))
	_ruc(pal, "Rucka_benz", (0.9 if na_troleji else (aku * 0.006 if bat_pohon else 0.0)) if druh == "trolejbus" else palivo / 100.0)
	var on = svetla and dily["baterie"]["je"]
	var ps = stav_dilu("svetla_p") > 0.3 and dily["svetla_p"]["je"]
	for l in refl:
		l.visible = on and ps and (l != refl[0] or zl_v == null or sin(t * 9.0) + sin(t * 23.0) > -0.7)     # levy svetlomet T89 poblikava
	for x in maty["svetlo_p"]:
		x.emission_energy_multiplier = 3.0 if on and ps else 0.15
	for x in maty["svetlo_z"]:
		x.emission_energy_multiplier = 3.5 if ridic and brzdi > 0.0 and not zpet else (1.4 if on else 0.1)
	for x in maty["blinkr"]:
		x.emission_energy_multiplier = 3.5 if blik != 0 and fmod(t, 0.8) < 0.4 else 0.1
	if druh == "trolejbus" and dily["sberace"]["je"] and not dily["sberace"]["leti"]:
		for nm in ["Tyc_L", "Tyc_P"]:
			var ty = dily["sberace" if typ != "t89" else nm.to_lower()]
			if ty["je"] and not ty["leti"]:
				_tyc(find_child(nm, true, false), nm, delta)

func _ruc(pal, nm, k):
	var u = pal.find_child(nm, true, false)
	if u.top_level:              # budik lezi na podlaze
		return
	u.rotation.x = lerp_angle(u.rotation.x, deg_to_rad(-130.0 + 260.0 * clampf(k, 0.0, 1.0)), 0.25)

func _tyc(u, nm, delta):
	# sberac mirí na svuj drat, jinak lezi na strese
	var dom = dily["sberace" if typ != "t89" else nm.to_lower()]["domov"][u]
	var cil = dom.basis
	var G = global_transform * Transform3D(MDL, Vector3.ZERO)
	if cl2 != null and u.get_parent() == cl2:        # T89 ma sberace az na zadnim clanku
		G = G * cl2.transform
	if tyce_nahore:
		var c = H.trolej_cil(G * dom.origin, -G.basis.x, 5.45, -1.0 if nm == "Tyc_L" else 1.0)
		var d = G.affine_inverse() * c - dom.origin
		if d.x < -2.0:
			var x = -d.normalized()
			var z = x.cross(Vector3.UP).normalized()
			cil = Basis(x, z.cross(x), z)
	u.basis = u.basis.orthonormalized().slerp(cil.orthonormalized(), minf(1.0, delta * 3.0))

# ------------------------------------------------------------ POSKOZENI
func _integrate_forces(st):
	if naraz_cd > 0.0 or freeze:
		return
	var n = st.get_contact_count()
	if n == 0:
		return
	var dv = (st.linear_velocity - minv)
	dv.y *= 0.5
	var sila = dv.length()
	var bi = 0.0
	var sum = 0.0
	var bod = Vector3.ZERO
	for i in range(n):
		var im = st.get_contact_impulse(i).length() / mass
		bi = maxf(bi, im)
		sum += im
		bod += st.get_contact_collider_position(i) * im
	sila = maxf(sila, bi)
	if zl_v != null and not porucha and sila < 1.6:      # krehkemu vozu staci lehke tuknuti zboku nebo do cela
		var le = 0.0
		for i in range(n):
			if absf(st.get_contact_local_normal(i).y) < 0.6:
				le += st.get_contact_impulse(i).length() / mass
		if le > 0.06:            # osobak v rychlosti chuze
			naraz_cd = 0.4
			call_deferred("vypadni", global_transform.affine_inverse() * (bod / maxf(sum, 0.0001)))
			return
	if sum <= 0.0 or sila < 1.6:
		return
	bod /= sum
	var sir = 0.0                # naraz celou plochou promackne vuz po cele sirce
	for i in range(n):
		if st.get_contact_impulse(i).length() / mass > bi * 0.15:
			sir = maxf(sir, bod.distance_to(st.get_contact_collider_position(i)))
	naraz_cd = 0.18
	call_deferred("naraz", global_transform.affine_inverse() * bod, sila, minf(sir, 1.3))

func _smer_boule(bod):
	# kterou stranou vuz narazil: predek a zad se macka podelne, bok pricne, strecha dolu
	var b = T["box"][0]
	var vrch = T["box"][-1][4]
	var u = clampf(bod.x / b[5], -1.0, 1.0)
	var w = clampf((bod.z + (b[0] + b[3]) * 0.5) / ((b[3] - b[0]) * 0.5), -1.0, 1.0)
	if cl2 != null and bod.z > -b[0]:
		w = 0.0
	var s = Vector3(-signf(u) * pow(absf(u), 3.0), 0.0, -signf(w) * pow(absf(w), 6.0))
	if bod.y > vrch * 0.88:
		s = s * 0.3 + Vector3.DOWN
	elif s.length() < 0.05:
		s = Vector3.UP
	return s.normalized()

func naraz(bod, sila, sir = 0.0):
	# bod v souradnicich vozidla, sila = zmena rychlosti v m/s
	H.zvuk3("naraz", global_transform * bod, clampf(-16.0 + sila * 2.2, -16.0, 4.0), randf_range(0.8, 1.15))
	H.jiskry(global_transform * bod, sila)
	if zl_v != null and not porucha:
		vypadni.call_deferred(bod)
	# v derby hrac vydrzi vic nez jednotlivi souperi, je na nej totiz presila
	var odol = 0.22 if ridic and H.mesto.derby == 2 else 1.0
	var skoda = sila * sila * 2.1 * (1.0 if druh == "auto" else 0.8) * odol
	var R = clampf(0.5 + sila * 0.09, 0.5, 1.7) + sir * 0.45
	for id in poradi:
		var d = dily[id]
		if not d["je"] or d["leti"]:
			continue
		var blizko = 99.0
		for u in d["uzly"]:
			blizko = minf(blizko, _vzdal(u, bod))
		if blizko > R:
			continue
		var k = 1.0 - blizko / R
		d["zdravi"] -= skoda * k / (0.35 + 0.65 * d["dotah"])
		if id == "skla" or id.begins_with("okno"):             # bocni okna autobusu praskaji po jednom (viz _boule)
			d["zdravi"] = maxf(d["zdravi"], d["max"] * 0.05)
			continue
		if id.begins_with("sklo"):
			if d["zdravi"] <= 0.0:
				_rozbij(id)
			elif stav_dilu(id) < 0.85:
				_praskni(d["uzly"][0])
			continue
		for nm in panty:
			if panty[nm]["u"] in d["uzly"] and stav_dilu(id) < 0.45:
				panty[nm]["zapadka"] = 0.0
		if d["zdravi"] <= 0.0:
			d["zdravi"] = 0.0
			if id in ["motor", "napravy", "palubka", "sed_p", "sed_z", "baterie", "zavazadla", "rezerva", "prepazka", "poklop", "sberace", "odpory"]:
				continue
			utrhni(id, (global_transform * bod - global_position).normalized() * sila * 0.35)
	if kuli:                    # pri kutaleni trpi hlavne plech, motor hned nechytne
		dily["motor"]["zdravi"] = maxf(dily["motor"]["zdravi"], dily["motor"]["max"] * 0.105)
	var vys = bod.y > T["box"][-1][4] * 0.75
	if vys and (kuli or demolice):
		kul_strecha += 1
	if sila > 2.2 and not (vys and (kuli and kul_strecha > 3 or demolice)):      # strecha se zmackne, ale zustane videt
		var b = [bod, minf(sila, 3.6), minf(sir, 0.4)] if vys and kuli else [bod, sila, sir]
		bouly.append(b)
		if bouly.size() > 16:
			bouly.pop_front()
		_boule(b)
		_kola_krivo()
	_rozhod(bod, sila)
	if H.mesto.derby == 2 and sila > 1.5:       # v derby trpi motor kazdou ranou
		dily["motor"]["zdravi"] = maxf(0.0, dily["motor"]["zdravi"] - sila * 2.6 * odol)
	if airbag != null and ridic and bezi and sila > 6.5 and bod.z < -1.0 and not airbag.visible:
		airbag.visible = true
		H.zvuk3("naraz", global_position, 0.0, 1.9)
		H.zprava("AIRBAG! V dílně ho při opravě vymění.")
	if ridic:
		H.po_narazu(sila)

# ------------------------------------------------------------ KOUR, OHEN, VYBUCH
var ohen = 0.0               # 0 nehori, 1 tesne pred vybuchem
var doutna = 0.0             # za jak dlouho zniceny motor chytne
var vyhorely = false
var dohoriva = 0.0
var pl_ohen = null
var pl_svetlo = null
var pl_zvuk = null

func zapal():
	if ohen > 0.0 or vyhorely:
		return
	ohen = 0.08
	if ridic:
		H.zprava("HOŘÍ MOTOR! Zastav, vystup a uhas ho.", 5.0)

func has(k):
	if ohen <= 0.0 and dohoriva <= 0.0:
		return false
	ohen = maxf(0.0, ohen - k)
	dohoriva = maxf(0.0, dohoriva - k * 30.0)
	if ohen <= 0.0 and dohoriva <= 0.0:
		doutna = 0.0
		teplota = 60.0
		dily["motor"]["zdravi"] = minf(dily["motor"]["zdravi"], dily["motor"]["max"] * 0.1)
		H.zprava("Uhašeno! Motor je potřeba opravit v dílně." if not vyhorely else "Vrak je uhašený.")
	return true

func _pozar(delta):
	if freeze and ohen <= 0.0 and dohoriva <= 0.0:
		doutna = 0.0
	var zdr = stav_dilu("motor") if dily["motor"]["je"] else 1.0
	# zniceny nebo uvareny motor zacne po chvili horet
	if ohen <= 0.0 and not vyhorely and not freeze and not demolice and dily["motor"]["je"]:
		if zdr < 0.1 or teplota > 125.0:
			doutna += delta
			if doutna > (4.0 if druh != "trolejbus" else 7.0):
				zapal()
		else:
			doutna = maxf(0.0, doutna - delta)
	if ohen > 0.0:
		ohen += delta / 26.0
		for id in ["motor", "chladic", "baterie", "kapota"]:
			if dily.has(id):
				dily[id]["zdravi"] = maxf(0.0, dily[id]["zdravi"] - delta * dily[id]["max"] * 0.05)
		if ohen >= 1.0:
			_vybuch()
	elif dohoriva > 0.0:
		dohoriva -= delta
	var sila = maxf(ohen, clampf(dohoriva / 12.0, 0.0, 0.9))
	if sila > 0.0 and pl_ohen == null:
		_priprav_ohen()
	if pl_ohen != null:
		pl_ohen.emitting = sila > 0.0
		pl_svetlo.visible = sila > 0.0
		if sila > 0.0:
			var k = 0.35 + sila * (1.0 if druh == "auto" else 1.5)
			pl_ohen.global_transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * k), kour.global_position)
			pl_svetlo.light_energy = sila * (2.4 + 0.8 * sin(t * 23.0) + 0.5 * sin(t * 37.0))
			if not pl_zvuk.playing:
				pl_zvuk.play()
			pl_zvuk.volume_db = lerpf(-16.0, 0.0, sila)
		elif pl_zvuk.playing:
			pl_zvuk.stop()
	# kour z motoru: svetly pri poskozeni, cerny pri pozaru
	var hust = clampf((0.72 - zdr) * 1.6, 0.0, 1.0) if druh != "trolejbus" or zdr < 0.35 else 0.0
	kour.emitting = sila > 0.0 or (dily["motor"]["je"] and hust > 0.0 and (bezi or zdr < 0.3) and not freeze) or teplota > 105.0
	var c = 0.6 - 0.35 * hust
	if sila > 0.0:
		c = 0.09
	kour.color = Color(c, c, c, 1.0)
	kour.scale_amount_max = 1.9 + hust + sila * 3.0

func _priprav_ohen():
	pl_ohen = CPUParticles3D.new()
	var q = QuadMesh.new()
	q.size = Vector2(0.7, 0.9)
	pl_ohen.mesh = q
	pl_ohen.material_override = H.mat_ohen
	pl_ohen.amount = 34
	pl_ohen.lifetime = 0.75
	pl_ohen.top_level = true
	pl_ohen.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	pl_ohen.emission_sphere_radius = 0.55
	pl_ohen.direction = Vector3.UP
	pl_ohen.spread = 14.0
	pl_ohen.gravity = Vector3(0, 3.2, 0)
	pl_ohen.initial_velocity_min = 0.8
	pl_ohen.initial_velocity_max = 2.0
	var g = Gradient.new()
	g.set_color(0, Color(1.0, 0.85, 0.35, 0.95))
	g.add_point(0.45, Color(1.0, 0.42, 0.06, 0.8))
	g.set_color(g.get_point_count() - 1, Color(0.5, 0.06, 0.0, 0.0))
	pl_ohen.color_ramp = g
	add_child(pl_ohen)
	pl_svetlo = OmniLight3D.new()
	pl_svetlo.light_color = Color(1.0, 0.55, 0.2)
	pl_svetlo.omni_range = 9.0
	pl_svetlo.position = kour.position + Vector3(0, 0.6, 0)
	add_child(pl_svetlo)
	pl_zvuk = AudioStreamPlayer3D.new()
	pl_zvuk.stream = H.zvuky["ohen"]
	pl_zvuk.unit_size = 6.0
	add_child(pl_zvuk)

func _vybuch():
	ohen = 0.0
	vyhorely = true
	dohoriva = 14.0
	bezi = false
	bat_ohen()
	var p = global_position + Vector3(0, 0.8, 0)
	H.vybuch(p, self)
	freeze = false
	linear_velocity += Vector3(randf_range(-1, 1), 5.5 if druh == "auto" else 2.0, randf_range(-1, 1))
	angular_velocity += Vector3(randf_range(-1.4, 1.4), randf_range(-0.6, 0.6), randf_range(-1.9, 1.9)) * (1.0 if druh == "auto" else 0.3)
	nestab = 2.0
	var kp = global_transform.affine_inverse() * kour.global_position
	_boule([kp + Vector3(0.25, 0.1, 0), 9.0, 0.8])
	bouly.append([kp + Vector3(0.25, 0.1, 0), 9.0, 0.8])
	for id in poradi:
		var d = dily[id]
		if not d["je"] or d["leti"]:
			continue
		d["zdravi"] = minf(d["zdravi"], d["max"] * 0.12)
		if id.begins_with("sklo"):
			_rozbij(id)
		elif id in ["kapota", "kufr", "naraz_p", "svetla_p", "dvere_pl", "dvere_pp", "dvere_1", "poklop"]:
			utrhni(id, Vector3(randf_range(-4, 4), randf_range(3, 6), randf_range(-4, 4)))
	_zcernej(true)

func bat_ohen():
	aku = 0.0
	palivo = 0.0

func _zcernej(a):
	for mi in mdl.find_children("*", "MeshInstance3D", true, false):
		mi.material_overlay = H.mat_spalene if a else null
	for k in kola:
		for mi in kola[k].find_children("*", "MeshInstance3D", true, false):
			mi.material_overlay = H.mat_spalene if a else null

# ------------------------------------------------------------ DILY Z JINYCH VOZU, BAHNO
func _cizi(id, typ2):
	# geometrie dilu se vymeni za dil z jineho modelu
	var d = dily[id]
	var s = load("res://models/" + typ2 + ".glb").instantiate()
	for u in d["uzly"]:
		var z = s.find_child(u.name, true, false)
		if z == null or not z is MeshInstance3D:
			continue
		_narovnej(u)
		for c in u.get_children():
			u.remove_child(c)
			c.queue_free()
		u.mesh = z.mesh
		for i in range(u.get_surface_override_material_count()):
			u.set_surface_override_material(i, null)
		for c in z.get_children():
			var k = c.duplicate(0)
			u.add_child(k)
	s.free()
	d["typ"] = typ2
	if id == "motor":
		mot = TYPY[typ2]
		d["jm"] = TYPY[typ2].get("motor", "Motor 1,2 l" if druh == "auto" else "Motor")
	if vyhorely:
		_zcernej(true)

func vymen_dil(id, typ2, z):
	var d = dily[id]
	if typ2 != d.get("typ", typ):
		_cizi(id, typ2)
	d["leti"] = true
	_hotovo(id)
	d["zdravi"] = d["max"] * z
	d["dotah"] = 1.0
	if id == "motor":
		teplota = 20.0
		doutna = 0.0

func set_overlay(m):
	for r in [mdl] + kola.values():
		for mi in r.find_children("*", "MeshInstance3D", true, false):
			mi.material_overlay = m

var v_bahne = 0.0
var pl_bahno = null
var kocka_m = 0.0            # metry do dalsiho hrbolu
var na_kockach = false

func _kocky(delta):
	# kocici hlavy: kazdy hrbol nadhodi jedno kolo, cim rychleji, tim vic
	var v = absf(rychlost())
	na_kockach = not freeze and v > 0.7 and H.stare.kocky(global_position)
	if not na_kockach:
		return
	kocka_m -= v * delta
	if kocka_m > 0.0:
		return
	kocka_m = randf_range(0.7, 1.5) * (1.6 if druh != "auto" else 1.0)
	var s = clampf(v / 9.0, 0.25, 1.35) * randf_range(0.5, 1.0)
	var b = T["box"][0]
	var m = Vector3([-0.8, 0.8].pick_random(), 0, [-b[3], -b[0]].pick_random() * 0.6)
	apply_impulse(Vector3.UP * mass * 0.34 * s, global_basis * m)
	if ridic:
		H.otres = maxf(H.otres, 0.22 * s)

func _bahno(delta):
	bah_t -= delta
	if bah_t <= 0.0:
		bah_t = 0.2
		v_bahne = 0.0 if freeze else H.mesto.bahno(global_position)
		linear_damp = 0.32 * v_bahne
		var r = linear_velocity.length()
		if v_bahne > 0.0:
			spina = minf(1.0, spina + 0.2 * v_bahne * clampf(r * 0.012, 0.0, 0.12))
		if absf(spina - spina_u) > 0.04 and not vyhorely:
			if mat_spina == null:
				mat_spina = H.mat_bahno.duplicate()
			if (spina > 0.05) != (spina_u > 0.05):
				for q in [mdl] + kola.values():
					for mi in q.find_children("*", "MeshInstance3D", true, false):
						if not str(mi.name).begins_with("Skl") and not str(mi.name).begins_with("Palub"):
							mi.material_overlay = mat_spina if spina > 0.05 else null
			mat_spina.albedo_color.a = spina
			spina_u = spina
		var st = v_bahne > 0.0 and r > 2.0
		if st and pl_bahno == null:
			pl_bahno = CPUParticles3D.new()
			var b = BoxMesh.new()
			b.size = Vector3(0.09, 0.09, 0.09)
			pl_bahno.mesh = b
			pl_bahno.material_override = H._barva(Color(0.2, 0.13, 0.08))
			pl_bahno.amount = 28
			pl_bahno.lifetime = 0.7
			pl_bahno.local_coords = false
			pl_bahno.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			pl_bahno.emission_box_extents = Vector3(0.8, 0.05, 0.2)
			pl_bahno.position = Vector3(0, 0.25, 1.3 if druh == "auto" else 3.4)
			pl_bahno.direction = Vector3(0, 0.8, 1)
			pl_bahno.spread = 25.0
			pl_bahno.initial_velocity_min = 2.0
			pl_bahno.initial_velocity_max = 5.0
			pl_bahno.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(pl_bahno)
		if pl_bahno != null:
			pl_bahno.emitting = st

# ------------------------------------------------------------ PREVRACENI
var nestab = 0.0             # po narazu se vuz muze prevalit
var lezi_t = 0.0
var prevraceny = false

func _rozhod(bod, sila):
	# naraz do boku nebo rohu vuz roztoci pres stranu, vrsek jede setrvacnosti dal
	if freeze or sila < 5.0 or kuli:       # kdyz uz se vali, netoci ho dalsi rany sem a tam
		return
	nestab = 1.8
	var bok = absf(bod.x) / (absf(bod.x) + absf(bod.z) * 0.35 + 0.01)
	var m = clampf((sila - 4.0) * 0.36, 0.0, 4.2) * (1.0 if druh == "auto" else 0.42)
	angular_velocity += -global_basis.z * signf(bod.x) * m * bok - global_basis.x * signf(-bod.z) * m * 0.16 * (1.0 - bok)
	linear_velocity.y += m * 0.62 * bok

func _prevrat(delta):
	nestab = maxf(0.0, nestab - delta)
	var up = global_basis.y.y
	var pric = absf(linear_velocity.dot(global_basis.x))
	# smyk bokem: pneumatiky se zakousnou a vuz jde pres kola
	var vliv = 0.12 + clampf((pric - 5.0) * 0.12, 0.0, 0.75)
	if nestab > 0.0:
		vliv = maxf(vliv, 0.8)
	for k in kola:
		kola[k].wheel_roll_influence = vliv
	physics_material_override.friction = 0.2 if up > 0.6 else 0.5
	angular_damp = 0.0 if up > 0.6 else (0.12 if kuli else 0.9)
	if druh == "auto" and not kuli and nestab <= 0.0 and up > 0.6 and not freeze:
		_drz_kola(delta, pric)
	_kutalej(delta, up)
	if up < 0.62 and linear_velocity.length() < 2.5 and not freeze:
		lezi_t += delta
	elif up > 0.7 or freeze:
		lezi_t = 0.0
		prevraceny = false
	if lezi_t > 0.6 and not prevraceny:
		prevraceny = true
		if bezi:
			bezi = false
		if ridic:
			H.zprava("Vůz je převrácený! Zmáčkni OTOČIT NA KOLA, nebo chvíli počkej.", 6.0)

# ------------------------------------------------------------ KUTALENI A DEMOLICE
const DEMOLICE = 3           # po tolika prekulenich (od posledni opravy) je vuz na odpis
var kuli = false
var kul_uhel = 0.0           # natoceni kolem podelne osy od zacatku kutaleni
var kul_ran = 0              # kolik ran o zem uz dostal v tomhle kutaleni
var kul_t = 0.0
var kul_cele = 0            # cela prekuleni v tomhle kutaleni
var preval = 0               # cela prekuleni od posledni opravy
var demolice = false
var kul_strecha = 0
var smyk_t = 0.0

func _drz_kola(delta, pric):
	smyk_t = 1.2 if pric > 7.0 else smyk_t - delta      # smyk bokem auto prevratit muze
	if smyk_t > 0.0:
		return
	# v bezne zatacce se osobak neprevrati, kola na vnitrni strane se vrati na zem; v plne rychlosti uz ne
	var k = (1.0 - smoothstep(19.0, 27.0, linear_velocity.length())) * (1.0 - smoothstep(6.0, 9.0, pric))
	if k <= 0.0:
		return
	var strana = [false, false]
	for n in kola:
		if kola[n].is_in_contact():
			strana[int(kola[n].position.x > 0.0)] = true
	if strana[0] == strana[1]:
		return
	var cil = 0.9 if strana[1] else -0.9
	var w = angular_velocity.dot(global_basis.z)
	if w * signf(cil) < absf(cil):
		angular_velocity += global_basis.z * (cil - w) * minf(1.0, delta * 25.0) * k

func _kutalej(delta, up):
	if freeze or cl2 != null:
		kuli = false
		return
	var osa = global_basis.z
	var w = angular_velocity.dot(osa)
	var v = linear_velocity
	if not kuli:
		if up < 0.6 and absf(w) > 1.2 and v.length() > 3.0 and absf(osa.y) < 0.75:
			kuli = true
			kul_uhel = acos(clampf(up, -1.0, 1.0)) * signf(w)
			kul_ran = 0
			kul_cele = 0
			kul_t = 0.0
		return
	kul_uhel += w * delta
	# auto, ktere jede bokem, se vali dal, dokud ma rychlost
	var smer = -v.dot(Vector3.UP.cross(osa).normalized())
	if druh == "auto" and absf(smer) > 4.0:
		var cil = signf(smer) * minf(absf(smer) * 0.62, 7.5)
		if w * signf(smer) < absf(cil):
			angular_velocity += osa * (cil - w) * minf(1.0, delta * 6.0)
	# kazdou pulotacku dopadne na strechu nebo na hranu
	if get_contact_count() > 0 and int(absf(kul_uhel) / (PI * 0.5)) > kul_ran:
		kul_ran = int(absf(kul_uhel) / (PI * 0.5))
		_rana_o_zem(maxf(v.length(), absf(w) * 1.5))
		if druh == "auto" and absf(smer) > 6.0:      # odrazi se a leti do dalsi otocky
			linear_velocity.y = maxf(linear_velocity.y, minf(absf(smer) * 0.16, 3.2))
	if absf(w) < 0.7 or v.length() < 1.2:
		kul_t += delta
	else:
		kul_t = 0.0
	if kul_t > 0.5:
		_dokutal()

func _dokutal():
	kuli = false
	var n = int(absf(kul_uhel) / TAU + 0.3)
	if n > 0 and ridic and not demolice:
		H.zprava("Auto se překulilo %d×! Ještě takových pár a je na odpis." % n if druh == "auto" else "Vůz se překulil!", 5.0)

func _rana_o_zem(rych):
	# nejnizsi roh karoserie se promackne
	var b = T["box"][0]
	var vrch = T["box"][-1][4]
	var dolu = global_basis.inverse() * Vector3.DOWN
	var bod = Vector3(clampf(dolu.x * 3.0, -1.0, 1.0) * b[5] * 0.95, vrch if dolu.y > 0.3 else (b[4] if dolu.y > -0.5 else b[1]), randf_range(-0.55, 0.45) * (b[3] - b[0]) * 0.5)
	naraz(bod, clampf(2.6 + rych * 0.17, 3.0, 6.5) * (0.55 if dolu.y > 0.3 else 1.0), 0.5)
	preval_zmena()

func preval_zmena():
	var n = int(absf(kul_uhel) / TAU + 0.05)
	if n > kul_cele:
		preval += n - kul_cele
		kul_cele = n
	if preval >= DEMOLICE and not demolice and not ai:
		zdemoluj()

func zdemoluj():
	demolice = true
	bezi = false
	var b = T["box"][0]
	var vrch = T["box"][-1][4]
	var d = b[3] - b[0]
	var stred = -(b[0] + b[3]) * 0.5
	for id in poradi:
		var q = dily[id]
		if not q["je"] or q["leti"]:
			continue
		q["zdravi"] = minf(q["zdravi"], q["max"] * 0.11)     # motor nejede, ale sam nechytne
		if id.begins_with("sklo"):
			_rozbij(id)
	# strecha dolu, boky a rohy dovnitr
	for x in [[Vector3(0.0, vrch, stred + d * 0.1), 3.4, 0.4], [Vector3(b[5] * 0.6, vrch, stred + d * 0.02), 3.2, 0.3], [Vector3(-b[5], b[4], stred - d * 0.2), 7.0, 0.8],
			[Vector3(b[5], b[4] * 0.8, stred + d * 0.3), 6.5, 0.7], [Vector3(-b[5] * 0.7, b[4] * 0.8, stred - d * 0.48), 7.5, 0.9], [Vector3(b[5] * 0.6, b[4] * 0.8, stred + d * 0.48), 7.0, 0.8]]:
		bouly.append(x)
		if bouly.size() > 16:
			bouly.pop_front()
		_boule(x)
	for id in ["kapota", "kufr", "dvere_pp", "kolo_pp", "kolo_zl"]:
		if dily.has(id) and dily[id]["je"] and not dily[id]["leti"]:
			utrhni(id, Vector3(randf_range(-3, 3), 2.0, randf_range(-3, 3)))
	_kola_krivo()
	H.jiskry(global_position, 10.0)
	H.strepy(global_position + Vector3(0, 0.8, 0))
	H.zvuk3("naraz", global_position, 6.0, 0.6)
	if ridic:
		H.po_narazu(11.0)
		H.zprava("AUTO JE ZDEMOLOVANÉ! Vystup a nech ho opravit v dílně." if druh == "auto" else "VŮZ JE ZDEMOLOVANÝ! Vystup a nech ho opravit v dílně.", 7.0)

func postav_na_kola():
	var y = global_rotation.y
	var q = -global_basis.z
	if Vector2(q.x, q.z).length() > 0.2:
		y = atan2(-q.x, -q.z)
	var p = global_position
	var r = PhysicsRayQueryParameters3D.create(p + Vector3(0, 3, 0), p - Vector3(0, 6, 0), 1)
	var h = get_world_3d().direct_space_state.intersect_ray(r)
	p.y = (h["position"].y if not h.is_empty() else maxf(p.y - 1.0, 0.0)) + 0.35
	global_transform = Transform3D(Basis(Vector3.UP, y), p)
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	minv = Vector3.ZERO
	naraz_cd = 1.2
	nestab = 0.0
	lezi_t = 0.0
	kuli = false
	prevraceny = false
	H.zvuk3("dvere", p)

func _vzdal(u, bod):
	var b = _obal(u)
	var p = u.global_transform.affine_inverse() * (global_transform * bod)
	return p.distance_to(p.clamp(b.position, b.end))

var obaly = {}
func _obal(u):
	if obaly.has(u):
		return obaly[u]
	var b = AABB()
	var prvni = true
	for mi in ([u] if u is MeshInstance3D else []) + u.find_children("*", "MeshInstance3D", true, false):
		var x = Transform3D.IDENTITY
		var q = mi
		while q != u:
			x = q.transform * x
			q = q.get_parent()
		var a = x * mi.get_aabb()
		b = a if prvni else b.merge(a)
		prvni = false
	obaly[u] = b
	return b

# ------------------------------------------------------------ MACKANI PLECHU
# Boule se pocitaji ve vedlejsim vlakne, hotove site se vymenuji po dvou za snimek.
var bouly = []               # [bod, sila, sirka] kvuli ulozeni
var _cekaji = []             # davky uloh
var _davka = null
var _uloha = -1
var _hotove = []

func _deti_mesh(u):
	return ([u] if u is MeshInstance3D else []) + u.find_children("*", "MeshInstance3D", true, false)

func _boule(b, jen_poskozene = false):
	var bod = b[0]
	var sila = b[1]
	var mal = druh == "auto"
	var R = clampf(0.55 + sila * 0.085, 0.6, 1.7) + b[2] * 0.55
	var hl = clampf((sila - 1.2) * (0.062 if mal else 0.055), 0.03, 0.72 if mal else 0.8)
	var smer = _smer_boule(bod)
	var uz = []
	for nk in ["Karoserie", "Karoserie2"] if typ != "t89" else ["Karoserie__z", "Karoserie2__z"]:
		var ka = mdl.find_child(nk, true, false)
		if ka != null:
			uz.append(ka)
	for id in poradi:
		var d = dily[id]
		if not d["je"] or d["leti"] or id in ["motor", "napravy", "palubka", "sed_p", "sed_z", "rezerva", "zavazadla"] or id.begins_with("kolo") or id.begins_with("kola3") or typ == "t89" and id.left(3) in ["sed", "tyc", "mad", "nap", "kar", "zav", "lin", "bud", "vol", "tla"]:
			continue
		if jen_poskozene and stav_dilu(id) > 0.995:
			continue
		uz.append_array(d["uzly"])
	var D = []
	for u in uz:
		for mi in _deti_mesh(u):
			var inv = mi.global_transform.affine_inverse() * global_transform
			var c = inv * bod
			var ab = mi.get_aabb()
			if not mi.is_visible_in_tree() or c.distance_to(c.clamp(ab.position, ab.end)) > R:
				continue
			D.append({"mi": mi, "c": c, "s": (inv.basis * smer).normalized(), "st": inv * Vector3(0, 0.7 if mal else 1.2, bod.z * 0.35), "R": R, "hl": hl, "sk": sila > 3.4, "A": [], "P": []})
	if not D.is_empty():
		_cekaji.append(D)

func _boule_krok():
	# vola se kazdy snimek: prevezme hotovou davku a spusti dalsi
	_celky_krok()
	for n in range(2):
		if not _hotove.is_empty():
			_vymen(_hotove.pop_front())
	if _uloha >= 0:
		if not WorkerThreadPool.is_task_completed(_uloha):
			return
		WorkerThreadPool.wait_for_task_completion(_uloha)
		_uloha = -1
		_hotove.append_array(_davka)
		_davka = null
	if _hotove.is_empty() and not _cekaji.is_empty():
		_davka = _cekaji.pop_front()
		for q in _davka:
			if not is_instance_valid(q["mi"]):
				continue
			var me = q["mi"].mesh
			q["puv"] = me
			for i in range(me.get_surface_count()):
				q["A"].append(me.surface_get_arrays(i))
				var m = me.surface_get_material(i)
				q["P"].append(m != null and m.resource_name.begins_with("sklo"))
		_uloha = WorkerThreadPool.add_task(_spocti.bind(_davka))

static func _spocti(davka):
	for q in davka:
		var c = q["c"]
		var s = q["s"]
		var R = q["R"]
		var R2 = R * R
		var hl = q["hl"]
		q["zm"] = false
		q["ran"] = []
		for i in range(q["A"].size()):
			var a = q["A"][i]
			var V = a[Mesh.ARRAY_VERTEX]
			var I = a[Mesh.ARRAY_INDEX]
			if q["P"][i] and q["sk"] and I != null:
				# sklo v dosahu narazu vypadne
				var J = PackedInt32Array()
				var r2 = R2 * 0.8
				for j in range(0, I.size(), 3):
					var x = (V[I[j]] + V[I[j + 1]] + V[I[j + 2]]) / 3.0
					if x.distance_squared_to(c) < r2:
						if q["ran"].size() < 3 and j % 5 == 0:
							q["ran"].append(x)
						q["zm"] = true
					else:
						J.append_array([I[j], I[j + 1], I[j + 2]])
				a[Mesh.ARRAY_INDEX] = J
				I = J
			var Z = PackedByteArray()
			Z.resize(V.size())
			var neco = false
			for j in range(V.size()):
				var v = V[j]
				var d2 = v.distance_squared_to(c)
				if d2 >= R2:
					continue
				var k = 1.0 - sqrt(d2) / R
				k = k * (2.0 - k)                       # siroka plocha promacknuti
				var lim = maxf(0.0, (q["st"] - v).dot(s) * 0.62)
				var vln = sin(v.x * 21.0 + v.y * 13.0) * cos(v.z * 19.0 - v.y * 11.0)
				V[j] = v + s * minf(hl * k * (0.86 + 0.22 * vln), lim) + Vector3(0.0, vln * 0.045, vln * 0.03) * k * minf(1.0, hl * 3.0)
				Z[j] = 1
				neco = true
			if not neco:
				continue
			q["zm"] = true
			a[Mesh.ARRAY_VERTEX] = V
			var N = a[Mesh.ARRAY_NORMAL]
			if N != null and I != null:             # nove normaly, aby pomackany plech lamal svetlo
				var M = {}
				for j in range(0, I.size(), 3):
					var x = I[j]
					var y = I[j + 1]
					var w = I[j + 2]
					if Z[x] + Z[y] + Z[w] == 0:
						continue
					var n = (V[w] - V[x]).cross(V[y] - V[x])
					for e in [x, y, w]:
						if Z[e]:
							M[e] = M.get(e, Vector3.ZERO) + n
				for e in M:
					if M[e].length_squared() > 1e-16:
						N[e] = M[e].normalized()
				a[Mesh.ARRAY_NORMAL] = N

func _vymen(q):
	var mi = q["mi"]
	if not is_instance_valid(mi) or not q.get("zm", false) or mi.mesh != q["puv"]:
		return
	if not mi.has_meta("puvodni"):
		mi.set_meta("puvodni", mi.mesh)
	var om = []
	for i in range(mi.get_surface_override_material_count()):
		om.append(mi.get_surface_override_material(i))
	var nova = ArrayMesh.new()
	var j = 0
	var no = []
	for i in range(q["A"].size()):
		var a = q["A"][i]
		if a[Mesh.ARRAY_INDEX] != null and a[Mesh.ARRAY_INDEX].is_empty():
			continue
		nova.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		nova.surface_set_material(j, q["puv"].surface_get_material(i))
		no.append(om[i])
		j += 1
	if not mi.has_meta("mat"):
		mi.set_meta("mat", om)
	mi.mesh = nova
	for i in range(no.size()):
		mi.set_surface_override_material(i, no[i])
	for x in q["ran"]:
		H.strepy(mi.global_transform * x)
	if not q["ran"].is_empty() and sklo_t <= 0.0:
		sklo_t = 0.4
		H.zvuk3("sklo", global_position)

var sklo_t = 0.0
func _praskni(u):
	for mi in _deti_mesh(u):
		for i in range(mi.mesh.get_surface_count()):
			var m = mi.mesh.surface_get_material(i)
			if m != null and m.resource_name.begins_with("sklo"):
				if not mi.has_meta("mat"):
					var om = []
					for k in range(mi.get_surface_override_material_count()):
						om.append(mi.get_surface_override_material(k))
					mi.set_meta("mat", om)
				mi.set_surface_override_material(i, H.mat_praskle)

func _kola_krivo():
	for k in kola:
		var zk = "kolo_" + k.to_lower()
		var u = dily[zk]["uzly"][0]
		if dily[zk]["je"] and not dily[zk]["leti"]:
			var h = (1.0 - stav_dilu(zk)) * 0.26
			u.basis = Basis(Vector3.BACK, h if k[1] == "P" else -h) * MDL

func _exit_tree():
	if _uloha >= 0:
		WorkerThreadPool.wait_for_task_completion(_uloha)
		_uloha = -1

func _narovnej(u):
	for mi in _deti_mesh(u):
		if mi.has_meta("puvodni"):
			mi.mesh = mi.get_meta("puvodni")
			mi.remove_meta("puvodni")
		if mi.has_meta("mat"):
			var om = mi.get_meta("mat")
			mi.remove_meta("mat")
			for i in range(om.size()):
				mi.set_surface_override_material(i, om[i])

func _rozbij(id):
	var d = dily[id]
	d["je"] = false
	d["dotah"] = 0.0
	for u in d["uzly"]:
		u.visible = false
		H.strepy(u.global_transform * _obal(u).get_center())
	H.zvuk3("sklo", global_position)

func utrhni(id, v):
	# dil odpadne a stane se samostatnym telesem
	var d = dily[id]
	d["je"] = false
	d["dotah"] = 0.0
	if id.begins_with("kolo_"):
		_kolo(id, false)
	for u in d["uzly"]:
		var b = _obal(u)
		var r = RigidBody3D.new()
		r.mass = 12.0 if druh == "auto" else 40.0
		r.collision_layer = 8
		r.collision_mask = 1 | 8
		var cs = CollisionShape3D.new()
		var bs = BoxShape3D.new()
		bs.size = (b.size * 0.9).max(Vector3.ONE * 0.08)
		cs.shape = bs
		cs.position = b.get_center()
		r.add_child(cs)
		var k = u.duplicate(0)
		r.add_child(k)
		H.add_child(r)
		r.global_transform = u.global_transform.orthonormalized()
		k.transform = Transform3D.IDENTITY
		k.visible = true
		if k is MeshInstance3D:
			k.layers = 1
		r.linear_velocity = linear_velocity + v + Vector3(0, 1.8, 0)
		r.angular_velocity = Vector3(randf_range(-4, 4), randf_range(-4, 4), randf_range(-4, 4))
		volne.append(r)
		u.visible = false
	if not ai:
		H.zprava("Upadl díl: " + d["jm"])

# ------------------------------------------------------------ MIRENI (na co se hrac diva)
func zamer(od, smer, dal):
	var best = null
	var bd = dal
	for nm in panty:
		if panty[nm]["osa"] == "okno":
			continue
		var u = panty[nm]["u"]
		var id = dil_uzlu(u)
		if not u.is_visible_in_tree() or u.top_level or (id != "" and dily[id]["leti"]):
			continue
		var x = _paprsek(u, od, smer, bd)
		if x < bd:
			bd = x
			best = {"druh": "pant", "nm": nm, "id": id}
	for id in dily:
		var d = dily[id]
		if d["leti"] or id == "lano" and d["je"] and best != null and best["id"] in ["kapota", "motor", "baterie"]:       # lano visi pres kryt motoru
			continue
		for u in d["uzly"]:
			if not u.visible:
				continue
			var x = _paprsek(u, od, smer, bd - 0.02)
			if x < bd - 0.02:
				var je_pant = false
				for nm in panty:
					if panty[nm]["u"] == u and not u.top_level:
						je_pant = true
				if je_pant:
					continue
				# dily pod zavrenou kapotou a v zavrenem kufru nejsou videt
				if d["je"] and _schovany(id):
					continue
				bd = x
				best = {"druh": "dil", "id": id, "nm": ""}
	if best != null:
		best["d"] = bd
	return best

func _schovany(id):
	if id in ["motor", "chladic", "baterie"]:
		return dily["kapota"]["je"] and panty["Kapota"]["stav"] < 0.3
	if id in ["rezerva", "zavazadla", "zav_2", "zav_3"]:
		return dily["kufr"]["je"] and panty["Kufr"]["stav"] < 0.3
	return false

func dil_uzlu(u):
	for id in dily:
		if u in dily[id]["uzly"]:
			return id
	return ""

func _paprsek(u, od, smer, dal):
	var b = _obal(u)
	if b.size.length() < 0.25 or typ == "t89" and b.size.y > 1.0 and b.size.x < 0.05:       # tenka tyc se spatne trefuje
		b = b.grow(0.05)
	var inv = u.global_transform.affine_inverse()
	var a = inv * od
	var c = inv * (od + smer * dal)
	if b.has_point(a):
		return 9.0e9
	var h = b.intersects_segment(a, c)
	if h == null:
		return 9.0e9
	return (u.global_transform * h).distance_to(od)

func uloz():
	var bl = []
	for b in bouly:
		bl.append([b[0].x, b[0].y, b[0].z, b[1], b[2]])
	var s = {"vyhorely": vyhorely or ohen > 0.5, "bouly": bl, "barva": barva.to_html(), "palivo": palivo, "bat": bat_pohon, "linka": linka, "lv": 2, "led": led, "dily": {}}
	for id in dily:
		s["dily"][id] = [dily[id]["je"], dily[id]["dotah"], dily[id]["zdravi"], dily[id].get("typ", typ)]
		if dily[id].get("pryc", false):
			s["dily"][id].append(true)
	if T.has("krehky"):
		s["porucha"] = porucha
		s["sber_dole"] = sber_dole
	s["spina"] = spina
	s["preval"] = preval
	s["demolice"] = demolice
	s["evc"] = evc
	s["ozdoby"] = ozdoby
	s["zamceno"] = zamceno
	s["led_stav"] = led_stav
	if not ridic and global_basis.y.y > 0.9 and (H.stare.na_parkovisti(global_position) or druh == "auto" and not freeze and global_position.y > -0.5):
		s["kde"] = [global_position.x, global_position.z, global_rotation.y]
	return s

func nacti(s):
	lakuj(Color.html(s.get("barva", barva.to_html())))
	palivo = float(s.get("palivo", 80.0))
	bat_pohon = bool(s.get("bat", false)) or T.has("parcial")
	zamceno = bool(s.get("zamceno", false)) and s.has("kde")
	if s.get("ozdoby") is Array:
		ozdoby = s["ozdoby"].filter(func(k): return k in ["kostky", "strom"])
		ozdob()
	led_stav = clampi(int(s.get("led_stav", 0)), 0, 2)
	if druh != "auto" and s.get("evc", "") is String and s.get("evc", "") != "":
		cislo_vozu(s["evc"].substr(0, 5))
	linka = clampi(int(s.get("linka", 1)), 0, LINKY.size() - 1)
	if not s.has("lv") and linka == 9:       # ulozeno pred verzi 1.2: devitka byla manipulacni jizda
		linka = LINKY.size() - 1
	var q = s.get("led", {})
	if q is Dictionary:
		led["vlastni"] = bool(q.get("vlastni", false))
		led["hlas"] = bool(q.get("hlas", true))
		led["rozhlas"] = bool(q.get("rozhlas", false))
		for k in ["cislo", "text", "text2"]:
			led[k] = str(q.get(k, led[k])).substr(0, 40)
		led["barva"] = clampi(int(q.get("barva", 0)), 0, LED_BARVY.size() - 1)
		led["efekt"] = clampi(int(q.get("efekt", 0)), 0, LED_EFEKTY.size() - 1)
	_popis_linky()
	var d = s.get("dily", {})
	for id in dily:
		if d.has(id):
			dily[id]["je"] = bool(d[id][0])
			if not dily[id]["je"] and d[id].size() > 4:
				dily[id]["pryc"] = true
			dily[id]["dotah"] = float(d[id][1])
			dily[id]["zdravi"] = clampf(float(d[id][2]), 0.0, dily[id]["max"]) if dily[id]["je"] else dily[id]["max"]
	if T.has("krehky"):
		porucha = bool(s.get("porucha", true))
		sber_dole = bool(s.get("sber_dole", true))
	spina = clampf(float(s.get("spina", 0.0)), 0.0, 1.0)
	for id in dily:
		if d.has(id) and d[id].size() > 3 and d[id][3] != typ and DRUH.get(d[id][3], "") == druh and id in H.mesto.UNIV:
			_cizi(id, d[id][3])
	preval = clampi(int(s.get("preval", 0)), 0, 99)
	demolice = bool(s.get("demolice", false))
	if s.get("vyhorely", false):
		vyhorely = true
		_zcernej(true)
	_nacti_bouly.call_deferred(s.get("bouly", []))

func _nacti_bouly(L):
	if not L is Array:
		return
	for b in L.slice(0, 16):
		if b is Array and b.size() == 5:
			var q = [Vector3(b[0], b[1], b[2]), clampf(float(b[3]), 0.0, 40.0), clampf(float(b[4]), 0.0, 1.3)]
			bouly.append(q)
			_boule(q, true)
	for id in ["sklo_p", "sklo_z"]:
		if dily.has(id) and dily[id]["je"] and stav_dilu(id) < 0.85:
			_praskni(dily[id]["uzly"][0])
	_kola_krivo()

# ------------------------------------------------------------ T89 ZKUSEBNI: vyrazeny vuz z roku 1989, kde vsechno zlobi
var porucha = false          # motor vypadl, jde opravit kdekoli za zadnim krytem
var sber_dole = false        # sberace lezi na strese, zvedaji se rucne lanem vzadu
var zl_v : Variant = null    # vrzani harmoniky
var zl_h : Variant = null    # hlasic
var zl_dv = 5.0
var zl_vr = 3.0
var zl_hl = 9.0
var zl_us = 0.0              # za jak dlouho hlasic uprostred slova umlkne
var zl_op = 0                # kolikrat jeste zopakuje stejny kousek
var zl_uh = 0.0

func porucha_typ():
	return T.has("krehky")

func _zlobici():
	for i in range(2):
		var p = AudioStreamPlayer3D.new()
		p.unit_size = 6.0
		p.max_distance = 70.0
		p.position = MDL * (Vector3(KL_X, 1.4, 0) if i == 0 else Vector3(1.0, 2.2, 0))
		add_child(p)
		if i == 0:
			zl_v = p
		else:
			zl_h = p
	mech.material_override.albedo_color = Color(0.21, 0.17, 0.13)

func zestarni():
	# tak stoji ve vozovne: motor nejede, sberace dole, sjete pneumatiky, vyviklane dvere
	bezi = false
	porucha = true
	sber_dole = true
	aku = 0.0
	for id in dily:
		var k = 1.0
		if id == "motor":
			k = 0.3
			dily[id]["dotah"] = 0.0
		elif id.begins_with("kolo") or id.begins_with("dvere") or id.begins_with("kola3"):
			k = 0.35
		elif not id.begins_with("sklo") and id != "skla":
			k = 0.6
		dily[id]["zdravi"] = dily[id]["max"] * k

var opraven_t = -999.0       # kdy se motor naposledy opravil: chvili po oprave drzi

func vypadni(bod):
	if porucha or freeze or t - opraven_t < 90.0:
		return
	porucha = true
	bezi = false
	start_t = 0.0
	sber_dole = true
	dily["motor"]["dotah"] = 0.0
	dily["motor"]["zdravi"] = clampf(dily["motor"]["zdravi"], dily["motor"]["max"] * 0.2, dily["motor"]["max"] * 0.35)
	H.zvuk3("zkrat", global_transform * _domov_v(dily["motor"]["uzly"][0]).origin, 2.0)
	H.jiskry(global_transform * bod, 2.0)
	if ridic or global_position.distance_to(H.mesto._kde()) < 25.0:
		H.zprava("Stačilo lehké ťuknutí a motor vypadl! Vystup, otevři vzadu kryt motoru a oprav ho.", 6.0)

func lano_misto():
	return cl2.global_transform * Vector3(-7.1, 1.3, 0.98)

func lano():
	# sberace se u starych vozu zvedaji rucne lanem zezadu
	if not dily["sberace"]["je"]:
		H.zprava("Chybí: " + dily["sberace"]["jm"])
		return
	if sber_dole and H.trolej_blizko(global_position) > 4.2:
		H.zprava("Nad vozem není trolej, sběrače nemáš o co opřít.")
		return
	sber_dole = not sber_dole
	H.zvuk3("cvak", lano_misto())
	H.zprava("Sběrače jsou dole a přivázané." if sber_dole else ("Sběrače sedí na troleji. " + ("Ještě oprav motor za zadním krytem." if porucha else "Sedni za volant a nastartuj.")), 4.0)

func _zlobi(delta):
	var la = mdl.find_child("Lano", true, false)
	if la != null:
		la.visible = not tyce_nahore
	if global_position.distance_to(H.mesto._kde()) > 45.0:
		return
	# harmonika vrze v zatacce; kdyz vuz stoji, je ticho
	zl_uh += absf(cl_uhel - zl_v.get_meta("u", cl_uhel))
	zl_v.set_meta("u", cl_uhel)
	zl_vr -= delta
	if not zl_v.playing and (zl_vr <= 0.0 and linear_velocity.length() > 1.0 or zl_uh > 0.05):
		zl_v.stream = H.zvuky["vrz%d" % (randi() % 3)]
		zl_v.pitch_scale = randf_range(0.75, 1.2)
		zl_v.volume_db = 2.0 if zl_uh > 0.05 else -6.0
		zl_v.play()
		zl_uh = 0.0
		zl_vr = randf_range(5.0, 11.0)
	# zlobi jen za jizdy s ridicem; odstaveny vuz je zticha a dvere zustanou, jak je kdo nechal
	if not dily["baterie"]["je"] or zamceno or not ridic or not bezi:
		if zl_h.playing:
			zl_h.stop()
		zl_op = 0
		zl_dv = maxf(zl_dv, 15.0)
		return
	zl_dv -= delta
	if zl_dv <= 0.0:
		zl_dv = randf_range(35.0, 70.0)
		var nm = "Dvere_%dA" % (1 + randi() % 5)
		# jedny zavrene dvere samy povoli; ty, na ktere nekdo prave sahl, necha byt
		if linear_velocity.length() > 2.0 and panty.has(nm) and dily["dvere_" + nm[6]]["je"] and panty[nm]["cil"] == 0.0 and t - panty[nm].get("ruka", -999.0) > 60.0:
			H.zvuk3("dvere", global_position)
			zasekni(nm)
	# hlasic: utrzky hlaseni, spatna rychlost, zasekavani, konec uprostred slova
	if stani_v_hale():
		return
	zl_us -= delta
	if zl_h.playing and zl_us <= 0.0:
		zl_h.stop()
		if zl_op > 0:
			zl_op -= 1
			zl_us = randf_range(0.25, 0.6)
			zl_h.play(zl_h.get_meta("od", 0.0))
	if zl_h.playing:
		zl_h.pitch_scale = clampf(zl_h.pitch_scale + sin(t * 5.0) * delta * 0.5, 0.55, 1.35)
	zl_hl -= delta
	if zl_hl <= 0.0 and not zl_h.playing:
		zl_hl = randf_range(35.0, 60.0)
		zl_h.stream = load("res://sounds/hlaseni/" + ["p_tovarna", "konecna", "dvere", "z_naves", "znameni", "l_9", "zadni", "gong"].pick_random() + ".wav")
		zl_h.pitch_scale = randf_range(0.6, 1.2)
		zl_h.volume_db = 0.0
		var od = randf_range(0.0, zl_h.stream.get_length() * 0.4)
		zl_h.set_meta("od", od)
		zl_op = randi() % 3
		zl_us = randf_range(0.3, 0.8) if zl_op > 0 else randf_range(0.9, 2.4)
		zl_h.play(od)

func stani_v_hale():
	return H.stani_pro(self) and freeze

func zasekni(nm):
	# jedno kridlo se zasekne v pulce
	var sk = panty[nm]["sk"]
	for k in panty:
		if panty[k]["sk"] == sk and (k == nm or randf() < 0.4):
			panty[k]["cil"] = randf_range(0.25, 0.5)
