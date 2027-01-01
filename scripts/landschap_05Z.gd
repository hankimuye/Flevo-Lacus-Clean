extends "res://scripts/landschap_05Y.gd"

const MAP_EXAMPLE:=280017
const GROVE_EXAMPLE:=280018
const ALLEROD:=280019
const DRYAS:=280020
const PEAT_EXAMPLE:=280021
const STEPPE_EXAMPLE:=280022
const BANK_EXAMPLE:=280023
const DUNE_EXAMPLE:=280024
const LEVEE_EXAMPLE:=280025
const FARM_EXAMPLE:=280026
const PLAY_FARM:=280027
const HUNEBED:=280028
const PLAY_RIDGE:=280029
const RIDGE_HOME:=280030
const RIDGE_FIELD:=280031
const RIDGE_VISIT:=280032
const RIDGE_LAKES:=280033
const PLAY_FLEVO:=280034
const DUGOUT:=280035
const DIVIDE:=280036
const CHANNEL:=280037
const ROMAN_SHIP:=280038
const FLEVO:=280039
const SILVER:=280040
const PLAY_PORT:=280048
const AT_NAGELE:=280049
const PLAY_VISIT:=280050
const AT_PIER:=280051
const AT_TABLE:=280052
const URBAR:=280053
const AT_SEA:=280054
const HANSE:=280055
const PLAY_FIELDS:=280056
const NAGELE:=280057
const MARCNESSE:=280058
const BOTH_ISLANDS:=280059
const RETREAT:=280060
const OPEN_WATER:=280061
const STRIPS:=280062
const MOUNDS:=280063
const PLAY_COAST:=280064
const BEFORE_TERPS:=280065
const SOUTH_FENS:=280066
const TWO_FENS:=280067
const NORTH_FENS:=280068
const EARLY_CASTLE:=280069
const NEW_CASTLE:=280070
const FOUR_TERPS:=280071
const ENS_CHAPEL:=280072
const INVERSION:=280073
const NEIGHBOURS:=280074
const PLAY_WEST:=280075
const STRONGHOLD:=280076
const WEST_ROAD:=280077
const BREAKTHROUGH:=280078
const ROWING:=280079
const LOST_TOWER:=280080
const HIGH_CHURCH:=280081
const OLD_STONES:=280082
const PLAY_AMSTERDAM:=280083
const WELCOME:=280084
const ASHORE:=280085
const WITSEN:=280086
const PILES:=280087
const REEDE:=280088
const TOPSHOOFD:=280089
const NEW_CHURCH:=280090
const SCHUITEN:=280091
const COAL_FIRE:=280092
const PLAY_PILOT:=280093
const FIREKEEPER:=280094
const PREACHER:=280095
const SERMON:=280096
const PILOTAGE:=280097
const SAMUEL:=280098
const OFFING:=280099
const VOC:=280100
const MARKS:=280101
const PARISH:=280102
const PILOT_DATES:={PLAY_PILOT:1617.68,FIREKEEPER:1617.965,PREACHER:1628.81,SERMON:1661.64,
	PILOTAGE:1661.924,SAMUEL:1662.74,OFFING:1680.15,VOC:1680.37,MARKS:1680.73,PARISH:1705.9}
const PILOT_STOPS:=[FIREKEEPER,PREACHER,SERMON,PILOTAGE,SAMUEL,OFFING,VOC,MARKS,PARISH]
const PLAY_FLEET:=280103
const ANCHOR_FLEET:=280104
const FIRST_DOCK:=280105
const WEST_DOCK:=280106
const UK_FLEET:=280107
const HERRING:=280108
const MARSDIEP:=280109
const NORTH_SEA:=280110
const ANCHOVY:=280111
const FLOUNDER:=280112
const FLEET_DATES:={PLAY_FLEET:1800.,ANCHOR_FLEET:1803.,FIRST_DOCK:1832.,WEST_DOCK:1857.5,UK_FLEET:1886.96,
	HERRING:1890.19,MARSDIEP:1890.341,NORTH_SEA:1890.377,ANCHOVY:1890.482,FLOUNDER:1890.66}
const FLEET_STOPS:=[ANCHOR_FLEET,FIRST_DOCK,WEST_DOCK,UK_FLEET,HERRING,MARSDIEP,NORTH_SEA,ANCHOVY,FLOUNDER]
const PLAY_POLDER:=280141
const U_KOTTER:=280142
const U_WERK:=280143
const U_MOLEN:=280144
const U_DIJK:=280145
const U_GRIJP:=280146
const U_VAST:=280147
const U_VLOOT:=280148
const U_RING:=280149
const U_POMP:=280150
const U_MEI:=280151
const U_DROOG:=280152
const U_STOOM:=280153
const U_VISSEN:=280154
const U_RAZZIA:=280155
const U_VRIJ:=280156
const U_BEGIN:=280157
const U_EIND:=280158
const U_ROOS:=280159
const U_LUCHT:=280160
const PLAY_GROEI:=280161
const V_KADE:=280162
const V_FLAT:=280163
const V_NOORD:=280164
const V_ZEE:=280165
const V_REEDE:=280166
const V_HOEK:=280167
const V_HOOI:=280168
const V_HARD:=280169
const V_ZWOL:=280170
const V_STAART:=280171
const V_WAL:=280172
const V_NATUUR:=280173
const V_POLDER:=280174
const V_EIND:=280175
const GROEI_DATES:={PLAY_GROEI:1945.34,
	V_KADE:1949.4,
	V_FLAT:1956.91,
	V_NOORD:1961.94,
	V_ZEE:1965.93,
	V_REEDE:1969.93,
	V_HOEK:1974.93,
	V_HOOI:1979.93,
	V_HARD:1989.93,
	V_ZWOL:1993.9,
	V_STAART:1996.43,
	V_WAL:1998.1,
	V_NATUUR:2000.92,
	V_POLDER:2004.72,
	V_EIND:2005.96}
const GROEI_STOPS:=[V_KADE,V_FLAT,V_NOORD,V_ZEE,V_HOEK,V_HOOI,V_HARD,V_WAL,V_POLDER]
const PLAY_TOEKOMST:=280196
const FUTURE_STOPS:=[280197,280198,280199,280200,280201,280202,280203,280204,280205]
const FUTURE_SEC:={PLAY_TOEKOMST:0.,280197:4.,280198:13.,280199:21.,280200:32.,
	280201:45.,280202:57.,280203:71.,280204:83.,280205:110.}
var future_button:Button
const OOST_URK:=280206
const HEEL_URK:=280207
const KLOK_URK:=280208
const FUIKEN:=280209
const PLAY_LEVEN:=280210
const LEVEN_STOPS:=[280211,280212,280213,280214,280215,280216,280217,280218,280219]
const LEVEN_DATES:={PLAY_LEVEN:1786.9,280211:1845.9,280212:1890.78,280213:1905.45,
	280214:1911.75,280215:1915.7,280216:1939.72,280217:1945.+104.89/365.,
	280218:1948.68,280219:1950.+68.85/365.,280220:1875.55,280221:1924.76,280222:1948.9,280223:1948.755}
var districts:Button
var entire:Button
const PLAY_VISREIS:=280186
const X_START:=280187
const X_KOTTER:=280188
const X_NETTEN:=280189
const X_AFSLAG:=280190
const X_WESTWAL:=280191
const X_LOSSEN:=280192
const X_WEG:=280193
const X_WEST:=280194
const X_OOST:=280195
const VISREIS_STOPS:=[X_START,X_KOTTER,X_NETTEN,X_AFSLAG,X_WESTWAL,X_LOSSEN,X_WEG,X_WEST,X_OOST]
# Use seconds here. Several viewpoints share a single year.
const VISREIS_SEC:={PLAY_VISREIS:0.,X_START:2.,X_KOTTER:22.,X_NETTEN:31.,X_AFSLAG:54.,
	X_WESTWAL:59.,X_LOSSEN:72.,X_WEG:84.,X_WEST:99.,X_OOST:103.}
const PLAY_KADE:=280176
const W_OOST:=280177
const W_ZAND:=280178
const W_ZEE:=280179
const W_VLEUGEL:=280180
const W_VOOR:=280181
const W_BREED:=280182
const W_WAL:=280183
const W_MEER:=280184
const W_EIND:=280185
const KADE_DATES:={PLAY_KADE:1949.,W_OOST:1949.,W_ZAND:1964.6,W_ZEE:1965.9,W_VLEUGEL:1974.65,
	W_VOOR:1978.95,W_BREED:1982.6,W_WAL:1997.75,W_MEER:2001.68,W_EIND:2005.96}
const KADE_STOPS:=[W_OOST,W_ZAND,W_ZEE,W_VLEUGEL,W_VOOR,W_BREED,W_WAL,W_MEER,W_EIND]
const POLDER_DATES:={PLAY_POLDER:1932.49,U_BEGIN:1932.49,U_ROOS:1934.94,U_KOTTER:1935.67,U_WERK:1936.98,U_MOLEN:1937.4,
	U_DIJK:1939.23,U_GRIJP:1939.7522,U_VAST:1939.755,U_VLOOT:1940.3623,
	U_RING:1940.9482,U_POMP:1941.497,U_MEI:1942.39,U_DROOG:1942.688,
	U_STOOM:1942.89,U_LUCHT:1942.9607,U_VISSEN:1944.56,U_RAZZIA:1944.8801,U_VRIJ:1945.31,U_EIND:1945.34}
const POLDER_STOPS:=[U_KOTTER,U_MOLEN,U_VAST,U_VLOOT,U_RING,U_DROOG,U_STOOM,U_RAZZIA,U_VRIJ]
const PLAY_EILAND:=280126
const E_SCHOOL:=280127
const E_KOM:=280128
const E_RAAD:=280129
const E_METZ:=280130
const E_MOTOR:=280131
const E_BARAK:=280132
const E_VLOED:=280133
const E_HAKVOORT:=280134
const E_DICHT:=280135
const E_LOGIES:=280136
const E_LEEG:=280137
const E_ZIEKEN:=280138
const E_AFBRAAK:=280139
const E_KLASSEN:=280140
const EILAND_DATES:={PLAY_EILAND:1896.,E_SCHOOL:1897.48,E_KOM:1903.,E_RAAD:1905.63,
	E_METZ:1910.5,E_MOTOR:1914.56,E_LOGIES:1914.998,E_BARAK:1915.999,E_VLOED:1916.0355,
	E_HAKVOORT:1916.80,E_LEEG:1917.65,E_ZIEKEN:1919.35,E_AFBRAAK:1924.95,
	E_KLASSEN:1932.06,E_DICHT:1932.46}
const EILAND_STOPS:=[E_SCHOOL,E_KOM,E_RAAD,E_METZ,E_MOTOR,E_BARAK,E_VLOED,E_HAKVOORT,E_DICHT]
const PLAY_DORP:=280113
const DORP_HAVEN:=280114
const DORP_DAM:=280115
const DORP_AFSCHEIDING:=280116
const DORP_LICHT:=280117
const DORP_KERK:=280118
const DORP_WEST:=280119
const DORP_UITBOUW:=280120
const DORP_ZAAL:=280121
const DORP_HOOG:=280122
const DORP_BOUW:=280123
const DORP_KLOK:=280124
const DORP_LAAG:=280125
const DORP_DATES:={PLAY_DORP:1818.,DORP_HAVEN:1819.94,DORP_DAM:1834.94,DORP_AFSCHEIDING:1836.59,
	DORP_BOUW:1844.87,DORP_LICHT:1845.96,DORP_KERK:1851.96,DORP_WEST:1856.83,DORP_UITBOUW:1867.95,
	DORP_KLOK:1870.95,DORP_ZAAL:1885.97,DORP_LAAG:1900.9,DORP_HOOG:1901.89}
const DORP_STOPS:=[DORP_HAVEN,DORP_DAM,DORP_AFSCHEIDING,DORP_LICHT,DORP_KERK,DORP_WEST,DORP_UITBOUW,DORP_ZAAL,DORP_HOOG]
const AMSTERDAM_DATES:={PLAY_AMSTERDAM:1661.,WELCOME:1661.46,ASHORE:1661.90,WITSEN:1710.62,
	PILES:1719.,REEDE:1768.,TOPSHOOFD:1780.78,NEW_CHURCH:1786.96,SCHUITEN:1829.9}
const WEST_DATES:={KLOK_URK:1461.,FUIKEN:1592.,PLAY_WEST:1385.,STRONGHOLD:1385.,WEST_ROAD:1559.,BREAKTHROUGH:1570.,ROWING:1581.,LOST_TOWER:1598.,HIGH_CHURCH:1600.,COAL_FIRE:1617.,OLD_STONES:1630.}
const Coast=preload("res://scripts/kust_06N.gd")
const COAST_DATES:={PLAY_COAST:1150.,BEFORE_TERPS:1200.,SOUTH_FENS:1250.,TWO_FENS:1307.,NORTH_FENS:1330.,
	EARLY_CASTLE:1360.,NEW_CASTLE:1388.,FOUR_TERPS:1410.,ENS_CHAPEL:1420.}
const Reclaimed=preload("res://scripts/ontginning_06M.gd")
const FIELD_DATES:={PLAY_FIELDS:1000.,NAGELE:1100.,MARCNESSE:1155.,BOTH_ISLANDS:1200.,RETREAT:1250.,OPEN_WATER:1315.}
const Voyage=preload("res://scripts/vaart_06L.gd")
const CALLS:={PLAY_PORT:0.,PLAY_VISIT:39.,AT_PIER:51.,AT_TABLE:72.,AT_SEA:128.}
const PLAY_ALMERE:=280041
const AELMERE:=280042
const PEAT_LAND:=280043
const URCH:=280044
const CHANNELS:=280045
const CHARTER:=280046
const NARROW:=280047
const ALMERE_DATES:={PLAY_ALMERE:350.,AELMERE:754.,PEAT_LAND:900.,URCH:966.,NARROW:990.,CHANNELS:1070.}
const ALMERE_TIMES:=[[0.,350.],[13.,600.],[24.,754.],[30.,800.],[43.,900.],[47.,925.],
	[60.,960.],[65.,966.],[70.,973.],[83.,988.],[84.,990.],[90.,1010.],[99.,1070.],[106.,1100.]]
const FLEVO_DATES:={PLAY_FLEVO:-1249.,DUGOUT:-599.,DIVIDE:-499.,CHANNEL:-249.,ROMAN_SHIP:100.,FLEVO:350.}
const FLEVO_TIMES:=[[0.,-1249.],[14.,-639.],[20.,-599.],[25.,-564.],[33.,-521.],[39.,-499.],
	[49.,-409.],[54.,-399.],[58.,-385.],[67.,-249.],[70.,-209.],[82.,45.],[90.,100.],
	[96.,145.],[110.,350.]]
const RIDGE_DATES:={PLAY_RIDGE:-3649.,RIDGE_HOME:-3599.,RIDGE_FIELD:-2399.,RIDGE_VISIT:-1799.,RIDGE_LAKES:-1249.}
const RIDGE_TIMES:=[[0.,-3649.],[6.,-3599.],[12.,-3449.],[18.,-3049.],[23.,-2549.],
	[31.,-2399.],[39.,-2199.],[44.,-1999.],[53.,-1799.],[59.,-1699.],[63.,-1659.],
	[69.,-1499.],[80.,-1249.]]
# 36 seconds at normal speed. The same chapter clock supports pause,
# scrubbing and all playback speeds.
const FARM_TIMES:=[[0.,-4259.],[6.,-4239.],[16.,-4199.],[24.,-4169.],[31.,-4149.],[36.,-4129.]]
const Places=preload("res://scripts/plek_06G.gd")
var layers:=preload("res://scripts/lagen_06E.gd").new()
var presentation:=preload("res://scripts/presentatie_05Z.gd").new()
var shore_key:Button
var village_sea:=ShaderMaterial.new()
var chart_sea:=ShaderMaterial.new()

func _new_field():return preload("res://scripts/flight_05Z.gd").new()
func _make_board()->WorksMap:return preload("res://scripts/board_05Z.gd").new()

func _add_steppe_periods()->void:
	book.add_item("ca. 41.050 v.Chr. · Mammoeten op Doggerland",STEPPE_EXAMPLE)

func _add_prehistory()->void:
	book.add_item("5.900 v.Chr. · Kamp bij Urk",DUNE_EXAMPLE)
	book.add_item("5.770 v.Chr. · Kaartvullend",MAP_EXAMPLE)
	book.add_item("4.400 v.Chr. · Langs het bos bij Schokland",GROVE_EXAMPLE)
	book.add_item("4.400 v.Chr. · Bevers bij Schokland",BANK_EXAMPLE)
	book.add_item("Speel de opkomst van landbouw af",PLAY_FARM)
	book.add_item("4.210 v.Chr. · Graan bij Swifterbant",FARM_EXAMPLE)
	book.add_item("4.150 v.Chr. · Oeverwal bij Swifterbant",LEVEE_EXAMPLE)
	book.add_item("Speel de reis van zandrug naar meren af",PLAY_RIDGE)
	book.add_item("3.600 v.Chr. · Huis bij Schokland",RIDGE_HOME)
	book.add_item("3.300 v.Chr. · Hunebedden in Drenthe",HUNEBED)
	book.add_item("2.400 v.Chr. · De akker van Schokland",RIDGE_FIELD)
	book.add_item("1.800 v.Chr. · Vee aan de waterkant",RIDGE_VISIT)
	book.add_item("1.250 v.Chr. · Meren rond Urk",RIDGE_LAKES)
	book.add_item("Speel de reis van twee meren naar Flevo af",PLAY_FLEVO)
	book.add_item("600 v.Chr. · Boomstamboot bij het Kadoelerveld",DUGOUT)
	book.add_item("500 v.Chr. · Twee meren",DIVIDE)
	book.add_item("250 v.Chr. · De doorgang bij Urk",CHANNEL)
	book.add_item("Romeinse tijd · Zilver in het Urkerbos",SILVER)
	book.add_item("100 n.Chr. · Een schip op het meer",ROMAN_SHIP)
	book.add_item("350 n.Chr. · Lacus Flevo",FLEVO)
	book.add_item("Speel de reis van Flevo naar het Almere af",PLAY_ALMERE)
	book.add_item("754 · Over het Almere",AELMERE)
	book.add_item("800 · Veenoever bij Urk",PEAT_EXAMPLE)
	book.add_item("900 · Het veen tussen Urk en Schokland",PEAT_LAND)
	book.add_item("Rond 966 · Een erf bij Urk",URCH)
	book.add_item("Rond 966 · Urch in de oorkonde",CHARTER)
	book.add_item("990 · Een smalle strook veen",NARROW)
	book.add_item("1070 · Geulen in het veen",CHANNELS)
	book.add_item("Speel de reis van het Almere naar de Zuiderzee af",PLAY_PORT)
	book.add_item("Rond 1100 · Zilver in Stavoren",AT_NAGELE)
	book.add_item("Speel het bezoek uit Keulen af",PLAY_VISIT)
	book.add_item("Rond 1225 · Aankomst bij Urk",AT_PIER)
	book.add_item("Rond 1225 · De pacht van de hof",AT_TABLE)
	book.add_item("Rond 1225 · Zeven paar schoenen",URBAR)
	book.add_item("Rond 1340 · Een kogge bij Urk",AT_SEA)
	book.add_item("De Hanze · Onderweg naar Kampen",HANSE)
	book.add_item("Speel de reis langs de veendorpen af",PLAY_FIELDS)
	book.add_item("Rond 1100 · De sloten van Nagele",NAGELE)
	book.add_item("Rond 1155 · De huisterpen van Marcnesse",MARCNESSE)
	book.add_item("1200 · Twee veeneilanden",BOTH_ISLANDS)
	book.add_item("1250 · Water aan de rand van het erf",RETREAT)
	book.add_item("1315 · Terug op dezelfde plek",OPEN_WATER)
	book.add_item("Landbouw · Sloten voeren water af",STRIPS)
	book.add_item("Marcnesse · Wonen op een terp",MOUNDS)
	book.add_item("Speel de reis langs dijken en terpen af",PLAY_COAST)
	book.add_item("1200 · Verspreide erven op Schokland",BEFORE_TERPS)
	book.add_item("1250 · Ten zuiden van Kuinre",SOUTH_FENS)
	book.add_item("Rond 1300 · Twee plekken, één naam",TWO_FENS)
	book.add_item("1330 · De sloten van Fenehuysen",NORTH_FENS)
	book.add_item("1360 · Aan de dijk bij Kuinre",EARLY_CASTLE)
	book.add_item("1388 · De tweede burcht",NEW_CASTLE)
	book.add_item("1410 · Vier buurten op Schokland",FOUR_TERPS)
	book.add_item("1420 · De kapel van Ens",ENS_CHAPEL)
	book.add_item("Kuinderbos · Een sloot boven het land",INVERSION)
	book.add_item("Schokland · Samen op een terp",NEIGHBOURS)
	book.add_item("Speel Urk en het kerkeiland af",PLAY_WEST)
	book.add_item("1385 · Bij het Huze tot Orck",STRONGHOLD)
	book.add_item("1461 · De klok van de oude kerk",KLOK_URK)
	book.add_item("1559 · Over land naar de kerk",WEST_ROAD)
	book.add_item("1570 · Water over de Oude Straat",BREAKTHROUGH)
	book.add_item("1581 · De oversteek",ROWING)
	book.add_item("1592 · Fuiken op het oude land",FUIKEN)
	book.add_item("1598 · Een baken verdwijnt",LOST_TOWER)
	book.add_item("1600 · De kerk op de bult",HIGH_CHURCH)
	book.add_item("1617 · De eerste vuurbaak",COAL_FIRE)
	book.add_item("1630 · Het laatste stukje land",OLD_STONES)
	book.add_item("Speel Langs de Vormt af",PLAY_PILOT)
	book.add_item("1617 · De vuurstoker",FIREKEEPER)
	book.add_item("1628 · De eerste predikant",PREACHER)
	book.add_item("1661 · De preek op Urk",SERMON)
	book.add_item("1661 · De Commissie van de Pilotage",PILOTAGE)
	book.add_item("1662 · De lading van de Samuel",SAMUEL)
	book.add_item("1680 · Val van Urk",OFFING)
	book.add_item("1680 · Een VOC-schip op weg naar Texel",VOC)
	book.add_item("1680 · Tussen de tonnen",MARKS)
	book.add_item("1705 · De kerk op de bult",PARISH)
	book.add_item("Speel Urk en Amsterdam af",PLAY_AMSTERDAM)
	book.add_item("1661 · Begroeting op het water",WELCOME)
	book.add_item("1661 · De bestuurders aan land",ASHORE)
	book.add_item("1710 · Nicolaas Witsen op de klif",WITSEN)
	book.add_item("1719 · Palen tegen de golven",PILES)
	book.add_item("1768 · Vissers op de Reede",REEDE)
	book.add_item("1780 · Het Topshoofd",TOPSHOOFD)
	book.add_item("1786 · Kerkje aan de Zee",NEW_CHURCH)
	book.add_item("1829 · De schuiten in de haven",SCHUITEN)
	book.add_item("Speel De Urker vloot af",PLAY_FLEET)
	book.add_item("1803 · Voor anker op de Reede",ANCHOR_FLEET)
	book.add_item("1832 · De eerste haven",FIRST_DOCK)
	book.add_item("1857 · Twee havenkommen",WEST_DOCK)
	book.add_item("1886 · UK en een nummer",UK_FLEET)
	book.add_item("1890 · Voorjaarsharing",HERRING)
	book.add_item("1890 · Door het Marsdiep",MARSDIEP)
	book.add_item("1890 · Vissen op de Noordzee",NORTH_SEA)
	book.add_item("1890 · Terug voor ansjovis",ANCHOVY)
	book.add_item("1890 · Bot en schol",FLOUNDER)
	book.add_item("Speel Haven, kerk en licht af",PLAY_DORP)
	book.add_item("1819 · De eerste havendammen",DORP_HAVEN)
	book.add_item("1834 · Meer ruimte in de haven",DORP_DAM)
	book.add_item("1836 · De Afscheiding op Urk",DORP_AFSCHEIDING)
	book.add_item("1844 · De ronde vuurtoren in aanbouw",DORP_BOUW)
	book.add_item("1845 · Het licht op de nieuwe toren",DORP_LICHT)
	book.add_item("1851 · De kerk van de afgescheidenen",DORP_KERK)
	book.add_item("1856 · De Westhaven",DORP_WEST)
	book.add_item("1867 · Een uitbouw aan de kerk",DORP_UITBOUW)
	book.add_item("1870 · Een scheepsbel in het torentje",DORP_KLOK)
	book.add_item("1885 · Een grotere kerkzaal",DORP_ZAAL)
	book.add_item("1900 · De lage vuurtoren",DORP_LAAG)
	book.add_item("1901 · De vuurtoren is hoger",DORP_HOOG)
	book.add_item("Speel Urk rond de Eerste Wereldoorlog af",PLAY_EILAND)
	book.add_item("1897 · Naar de school bij de vuurtoren",E_SCHOOL)
	book.add_item("1902–1903 · De Nieuwe Haven",E_KOM)
	book.add_item("1905 · Het nieuwe raadhuis",E_RAAD)
	book.add_item("1910 · De werf van Metz",E_METZ)
	book.add_item("1914 · Een hulpmotor voor de UK 64",E_MOTOR)
	book.add_item("1914 · Onderdak in een woonhuis",E_LOGIES)
	book.add_item("1915 · Het interneringskamp",E_BARAK)
	book.add_item("1916 · De stormvloed van januari",E_VLOED)
	book.add_item("1916 · De werf van Hakvoort",E_HAKVOORT)
	book.add_item("1917 · De officieren vertrekken",E_LEEG)
	book.add_item("1919 · De barak als noodhospitaal",E_ZIEKEN)
	book.add_item("1924 · De barak verdwijnt",E_AFBRAAK)
	book.add_item("1932 · Twee scholen onder één dak",E_KLASSEN)
	book.add_item("1932 · Het laatste sluitgat",E_DICHT)
	book.add_item("Speel Urk wordt een schiereiland af",PLAY_POLDER)
	book.add_item("1932 · Het dorp voor de inpoldering",U_BEGIN)
	book.add_item("1934 · De helling van Roos",U_ROOS)
	book.add_item("1935 · Tussen de botters een kotter",U_KOTTER)
	book.add_item("1936 · De Werkhaven in aanbouw",U_WERK)
	book.add_item("1937 · De baggermolen",U_MOLEN)
	book.add_item("1939 · De dijk naar Lemmer",U_DIJK)
	book.add_item("1939 · De grijper boven het sluitgat",U_GRIJP)
	book.add_item("3 oktober 1939 · De handdruk op de dijk",U_VAST)
	book.add_item("12 mei 1940 · De vloot naar Amsterdam",U_VLOOT)
	book.add_item("13 december 1940 · De ring is dicht",U_RING)
	book.add_item("1941 · Het water zakt",U_POMP)
	book.add_item("Mei 1942 · Het gezin Kropveld",U_MEI)
	book.add_item("9 september 1942 · De polder is droog",U_DROOG)
	book.add_item("November 1942 · Het gemaal bij Urk",U_STOOM)
	book.add_item("17 december 1942 · Boven het verduisterde Urk",U_LUCHT)
	book.add_item("1944 · Weer onder zeil",U_VISSEN)
	book.add_item("18 november 1944 · De razzia op Urk",U_RAZZIA)
	book.add_item("April 1945 · Bevrijding van Urk",U_VRIJ)
	book.add_item("1945 · Het dorp na de bevrijding",U_EIND)
	book.add_item("Speel Urk groeit de polder in af",PLAY_GROEI)
	book.add_item("1949 · Vis op de Oosthavenkade",V_KADE)
	book.add_item("1956 · De eerste straten van de Flatten",V_FLAT)
	book.add_item("1961 · Plan Noord",V_NOORD)
	book.add_item("1965 · De afslag aan de Schipperkade",V_ZEE)
	book.add_item("1969 · De Reede",V_REEDE)
	book.add_item("1974 · Schelpenhoek en Waaiershoek",V_HOEK)
	book.add_item("1979 · Plan Top en Hooiland",V_HOOI)
	book.add_item("1989 · Urkerhard",V_HARD)
	book.add_item("1993 · De visverwerking op Zwolse Hoek",V_ZWOL)
	book.add_item("1996 · De Staart",V_STAART)
	book.add_item("1998 · De zeevisafslag aan de Westwal",V_WAL)
	book.add_item("2000 · Natuurwijk",V_NATUUR)
	book.add_item("2004 · Polderwijk",V_POLDER)
	book.add_item("2005 · Urk aan weerszijden van de oude kust",V_EIND)
	book.add_item("Speel de groei van de visafslag af",PLAY_KADE)
	book.add_item("1949 · De afslag aan de Oosthavenkade",W_OOST)
	book.add_item("1964 · Meer land in de haven",W_ZAND)
	book.add_item("1965 · Twee lange daken aan de Schipperkade",W_ZEE)
	book.add_item("1974 · De visafslag groeit",W_VLEUGEL)
	book.add_item("1978 · De smalle verbinding met het dorp",W_VOOR)
	book.add_item("1982 · De vernieuwde afslag op een bredere kade",W_BREED)
	book.add_item("1997 · De zeevis verhuist naar de Westwal",W_WAL)
	book.add_item("2001 · De IJsselmeerafslag bij ’t Achterhuis",W_MEER)
	book.add_item("2005 · De haven van Urk",W_EIND)
	book.add_item("Speel van boomkor tot koelwagen af",PLAY_VISREIS)
	book.add_item("1971 · De kotters in de haven",X_START)
	book.add_item("1975 · Boomkorkotter op de Noordzee",X_KOTTER)
	book.add_item("1975 · Twee netten over de zeebodem",X_NETTEN)
	book.add_item("1982 · De visafslag aan de Schipperkade",X_AFSLAG)
	book.add_item("1997 · Naar de Westwal",X_WESTWAL)
	book.add_item("2027 · Koelwagens bij de visafslag",X_LOSSEN)
	book.add_item("2027 · Vistransport op de Domineesweg",X_WEG)
	book.add_item("2027 · Jachten in de Westhaven",X_WEST)
	book.add_item("2027 · Jachten in de Oosthaven",X_OOST)
	book.add_item("Heden · Heel Urk",HEEL_URK)
	book.add_item("Heden · Oostelijke wijken",OOST_URK)
	book.add_separator("Leven met het water")
	book.add_item("Speel Leven met het water af",PLAY_LEVEN)
	book.add_item("1845 · De kaap en de nieuwe vuurtoren",280211)
	book.add_item("1875 · De Vrijheid",280220)
	book.add_item("1890 · De Minister Havelaar",280212)
	book.add_item("1905 · De zouterij aan de Westhaven",280213)
	book.add_item("1911 · De afslagbel",280214)
	book.add_item("1915 · Water uit de diepte",280215)
	book.add_item("1924 · De Insula en de waterleiding",280221)
	book.add_item("1939 · Water per schip",280216)
	book.add_item("1945 · De versperde Urkersluis",280217)
	book.add_item("1948 · Van de boot in de bus",280218)
	book.add_item("1948 · De bus over de Urkerweg",280223)
	book.add_item("1948 · Naar de Oosthavenkade",280222)
	book.add_item("1950 · Water uit Overijssel",280219)
	book.add_separator("Vooruitblik")
	book.add_item("Een blik in de toekomst",PLAY_TOEKOMST)
	var stops:=["Port of Urk","De Akkers","Werk aan de kade","Een nieuwe haven",
		"De Spuiweg","Schepen op de werf","Water en groen","Urk Oost","Het eiland van 1924 in 2040"]
	for i in FUTURE_STOPS.size():book.add_item("Toekomst · "+stops[i],FUTURE_STOPS[i])
	super._add_prehistory()

func _add_glacial_periods(index:int)->void:
	super._add_glacial_periods(index)
	if index!=3:
		var last:=book.get_item_index(250011)
		var caption:=book.get_item_text(last)
		book.remove_item(last)
		book.add_item("ca. 11.550 v.Chr. · Allerød",ALLEROD)
		book.add_item("ca. 10.250 v.Chr. · Jongere Dryas",DRYAS)
		book.add_item(caption,250011)

func _book_date(index:int)->void:
	var id:=book.get_item_id(index)
	if id in [HEEL_URK,OOST_URK]:
		book.select(0)
		_districts("wijken" if id==OOST_URK else "hele_urk",true)
		return
	if LEVEN_DATES.has(id) or AMSTERDAM_DATES.has(id) or PILOT_DATES.has(id) or FLEET_DATES.has(id) or DORP_DATES.has(id) or EILAND_DATES.has(id) or POLDER_DATES.has(id) or GROEI_DATES.has(id) or KADE_DATES.has(id) or VISREIS_SEC.has(id) or FUTURE_SEC.has(id):
		_amsterdam(id)
		return
	var west:=WEST_DATES.has(id)
	var farms:=FIELD_DATES.has(id)
	var coast:=COAST_DATES.has(id)
	var crossing:=CALLS.has(id)
	var ridge:=RIDGE_DATES.has(id)
	var sailing:=FLEVO_DATES.has(id)
	var medieval:=ALMERE_DATES.has(id)
	var camp:=id in [DUNE_EXAMPLE,LEVEE_EXAMPLE,FARM_EXAMPLE,PLAY_FARM]
	if unified:
		field.regional.fauna.select_view(id==STEPPE_EXAMPLE,id==BANK_EXAMPLE)
		field.regional.p14.inspect=ridge
		field.regional.travel.inspect=sailing
		field.regional.early.inspect=medieval
		if sailing or medieval:field.regional.follow_passage=false
		field.regional.camps.view=Places.Site.NONE
		if camp:field.regional.camps.view=Places.Site.DUNE if id==DUNE_EXAMPLE else Places.Site.LEVEE
	if id==ALLEROD or id==DRYAS:
		book.select(0)
		_release_journey()
		pick_year(-11550. if id==ALLEROD else -10250.)
		return
	var grove:=id in [GROVE_EXAMPLE,BANK_EXAMPLE]
	if not west and not coast and not farms and not crossing and not medieval and not sailing and not ridge and not camp and not grove and id not in [MAP_EXAMPLE,PEAT_EXAMPLE,STEPPE_EXAMPLE,HUNEBED,SILVER,CHARTER,AT_NAGELE,URBAR,HANSE,STRIPS,MOUNDS,INVERSION,NEIGHBOURS]:
		super._book_date(index)
		return
	# A bookmark in the moving sequence, never a new dated source.
	book.select(0)
	_release_journey()
	var above:bool=board.overhead if board.visible else field.top>.5
	overview_requested=false
	lock_target=0.
	field.regional.lock_amount=0.
	steady_view.set_pressed_no_signal(false)
	if id in [HUNEBED,SILVER,CHARTER,AT_NAGELE,URBAR,HANSE,STRIPS,MOUNDS,INVERSION,NEIGHBOURS]:
		# This bookmark is an item in the reading panel. It never adds
		# a dolmen to the map of the wetland or opens a separate view.
		if presentation.active:presentation.toggle()
		pick_year({HUNEBED:-3299.,SILVER:1.,CHARTER:966.,AT_NAGELE:1120.,URBAR:1225.,HANSE:1340.,STRIPS:1140.,MOUNDS:1180.,INVERSION:1315.,NEIGHBOURS:1410.}[id])
		field.move_to("region","top" if above else "tilt",0.)
		_feedback()
		return
	var date:=-4399. if grove else -5769.
	if id==PEAT_EXAMPLE:date=800.
	if id==STEPPE_EXAMPLE:date=-41050.
	if camp:date=Places.DUNE_YEAR if id==DUNE_EXAMPLE else Places.LEVEE_YEAR
	if id==FARM_EXAMPLE:date=-4209.
	if id==PLAY_FARM:date=FARM_TIMES[0][1]
	if ridge:date=RIDGE_DATES[id]
	if sailing:date=FLEVO_DATES[id]
	if medieval:date=ALMERE_DATES[id]
	if west:date=WEST_DATES[id]
	if coast:date=COAST_DATES[id]
	if farms:date=FIELD_DATES[id]
	if crossing:date=roundf(_between(Voyage.TIMES,CALLS[id]))
	pick_year(date)
	var area:="urk" if west or camp or id==PEAT_EXAMPLE else ("sch" if grove else "region")
	field.move_to(area,"top" if above else "tilt",0.)
	if west:
		field.regional.follow_passage=false
		field.islet.moment=date
		field.islet.active=true
		field.church_trip=true
		field.guided=true
		chapter_times=field.islet.TIMES
		valley_clock=_between(chapter_times,date,1)
		field.draw_frame()
	if farms or coast:
		field.regional.peat_farms.inspect=farms
		field.regional.coast.inspect=coast
		field.regional.follow_passage=false
		chapter_times=Coast.TIMES if coast else Reclaimed.TIMES
		valley_clock=_between(chapter_times,date,1)
		field.draw_frame()
	if crossing:
		field.regional.voyage.inspect=true
		field.regional.voyage.seconds=CALLS[id]
		field.regional.follow_passage=false
		chapter_times=Voyage.TIMES
		valley_clock=CALLS[id]
		field.draw_frame()
	if not presentation.active:presentation.toggle()
	if id in [PLAY_VISIT,PLAY_PORT,PLAY_FIELDS,PLAY_COAST,PLAY_WEST]:_play()
	if id in [PLAY_FARM,PLAY_RIDGE,PLAY_FLEVO,PLAY_ALMERE]:
		chapter_times={PLAY_FARM:FARM_TIMES,PLAY_RIDGE:RIDGE_TIMES,PLAY_FLEVO:FLEVO_TIMES,PLAY_ALMERE:ALMERE_TIMES}[id]
		valley_clock=0.
		_play()

# Pause keeps the current story. A manual date selection or named chapter
# returns to the detailed captions, even if it opens at the same year.
var _ordinary_story:=false

func _narration()->Narration:
	if journey!=Leg.OFF:return Narration.JOURNEY
	if _ordinary_story and valley_clock<0. and journey==Leg.OFF:return Narration.PLAY
	return Narration.DETAIL

# Seconds on the shared playback clock mapped to the original model years.
# The herds overlap from -42000 to -40900. Give visitors who start at
# the -41050 bookmark time to look too, without moving the dated masks.
const DOGGERLAND_TIMES:=[
	[0.,-53050.],[8.,-48050.],[14.,-44990.],[18.,-42690.],
	[20.5,-42000.],[26.5,-41050.],[42.5,-40900.],[45.,-40360.],
	[47.,-40200.],[56.,-35050.],[66.,-32050.],[75.,-28050.]]

func _watching_plain()->bool:
	return field.regional.fauna.follow_plain and field.regional.ecology.wildlife

# Conservative spans of the original clocks in each stretch of the
# overview, in model seconds. Never speed up an already long passage.
func _reading_span()->float:
	var t:=selected_date
	if on_bult:
		if board.amstel.patrol or not _local_stops().is_empty():return 0.
		if t>=1711. and t<1786.:return 18.
		return 6.
	if _narration()==Narration.DETAIL or till_trip:return 0.
	if board.visible:
		if journey==Leg.MODERN:return _guided_span(t)
		if board.mode!="follow":return 0.
		# The shortest polder and bridge stages are two seconds apart.
		if t>=1856. and t<1903.:return 14.
		if t>=1941. and t<1965.:return 2.35
		if t>=1968.4 and t<1972.9:return 3.2
		if t>=1973.65:return 4.1
		return 1.4
	if episode_active:
		var phase:float=episode.progress
		if phase<.32 or (phase>.54 and phase<.70):return 17.
	if t< -130050.:return 6.25
	if t< -126050.:return 3.
	if t>= -53050. and t< -28050. and _watching_plain():return 0.
	if t< -23050.:return 11.
	if t>= -11900. and t< -9050.:return 4.7
	if t< -9050.:return 5.3
	if t< -8999.:return 9.
	if t< -7899. and journey==Leg.OFF:return 3.
	if t>= -5499. and t< -3849.:return 13.
	if t< -1499.:return 5.9 if journey!=Leg.OFF else 4.5
	if t<1350.:return 8.6 if journey!=Leg.OFF else 6.4
	if t>=1600.:return 12.
	return 5.6

func _guided_span(t:float)->float:
	if t<1903.:return 12.
	if t<1909.:return 3.4
	if t<1935.5:return 11.
	if t<1940.:return 2.8
	if t<1941.:return 1.4
	if t<1942.:return 17.
	if t<1946.:return 7.5
	if t<1966.4:return 4.5
	if t<1967.5:return 3.
	if t>=1986. and board.present_position<.48:return 16.
	return 3.8

func _early_caption(t:int)->void:
	super._early_caption(t)
	if _study_weight()>=.5:return
	if t>= -42690 and t< -40360 and field.regional.ecology.wildlife:
		_show_story(["DOGGERLAND","Mammoeten en rendieren","Mammoeten en rendieren grazen op de vlakte. Tienduizenden jaren later vissen Urker vissers hier mammoetbotten op uit de Noordzee. De dieren zijn uitvergroot."])
		return
	if t>= -40360 and t< -28050 and _watching_plain():
		_show_story(["DOGGERLAND","Kuddes komen en gaan","Duizenden jaren lang leven hier in verschillende perioden kuddes. Hun leefgebied verschuift met het klimaat en het voedselaanbod. De dieren op de kaart laten enkele momenten zien."])
		return
	if _narration()!=Narration.DETAIL:
		if t> -9050 and t< -8999:
			_show_story(["BEGIN VAN HET HOLOCEEN","Dichter bij Urk","We kijken nu van dichterbij naar de plek waar later Urk ligt. Zoek de paarse markering."])
		elif t>= -11900 and t<= -9050:
			_show_story([evidence.text,"De zee stijgt","De zee stijgt. In een laatste koude periode groeit er minder bos. Rendieren keren terug naar de open vlakte. Daarna wordt het weer warmer."])
		return
	if t>= -3399 and t<= -2999:
		_show_story(["CA. 3.400–3.000 V.CHR.","Hunebedden in Drenthe","Boeren van de trechterbekercultuur bouwden grafkamers van zwerfkeien. In diezelfde tijd vingen mensen bij het huidige Emmeloord vis met fuiken."])
	elif t>= -3699 and t< -3449 and field.area in ["region","sch"]:
		_show_story(["NIEUWE STEENTIJD","Wonen op het zand","Bij het latere Schokland lag een zandrug langs de Vecht. In het zand vonden archeologen rijen paalgaten. Daaraan herkenden ze de vorm van een huis."])
	elif t>= -2549 and t< -2199 and field.area in ["region","sch"]:
		_show_story(["NIEUWE STEENTIJD","Krassen in de akker","Bij Schokland vonden archeologen duizenden krassen in het zand. Een houten ploeg, het eergetouw, trok die sporen bij het losmaken van de grond."])
	elif t>= -2199 and t< -1999 and field.area in ["region","sch"]:
		_show_story(["NIEUWE STEENTIJD","Te nat voor de akker","Het grondwater steeg. Op de plek van de akker kwam een laag zand te liggen. Ten westen ervan groeven mensen oude greppels weer open."])
	elif t>= -1999 and t< -1699 and field.area in ["region","sch"]:
		_show_story(["BRONSTIJD","Terug bij laag water","De oever bij Schokland stond vaak onder water. Als de grond droogviel, kwamen mensen er met hun vee. In de natte bodem bleven hoefafdrukken bewaard."])
	elif t>= -4239 and t<= -4000 and field.area in ["region","urk"]:
		if t< -4199:
			_show_story(["NIEUWE STEENTIJD","Graan op de oeverwal","Bij Swifterbant bewerkten mensen de grond met handgereedschap. Op de hogere oevers verbouwden ze gerst. Ook in de kreken vonden ze voedsel."])
		else:
			_show_story(["NIEUWE STEENTIJD","Meer dan akkerbouw","De bewoners van Swifterbant teelden graan en hielden runderen. Ze bleven ook vissen, jagen en wilde planten verzamelen."])

var ios_viewer

func _ready()->void:
	super._ready()
	if not unified or not board.view_ready:return
	# Atlas is the home action. Historical comparisons remain available
	# independently, including at the current year and while paused.
	atlas_button.pressed.disconnect(_show_original)
	atlas_button.pressed.connect(_atlas_home)
	atlas_button.tooltip_text="Terug naar het begin van de reis · ca. 200.000 v.Chr."
	atlas_button.custom_minimum_size.x=54
	refs_button.custom_minimum_size.x=113
	refs_button.tooltip_text="Bronnen, licenties, privacyverklaring en hulp"
	var actions:=atlas_button.get_parent()
	map_archive=_button(actions,"Kaarten",66)
	map_archive.tooltip_text="Bekijk en vergelijk kaarten bij het gekozen jaar."
	map_archive.pressed.connect(_show_original)
	actions.move_child(map_archive,1)
	future_button=_button(board,"Een blik in de toekomst",200)
	future_button.position=Vector2(14.,61.)
	future_button.focus_mode=Control.FOCUS_NONE
	future_button.pressed.connect(_future_toggle)
	districts=_button(board,"Oostelijke wijken",152)
	entire=_button(board,"Heel Urk",91)
	districts.position=Vector2(218.,61.)
	entire.position=Vector2(374.,61.)
	for btn in [districts,entire]:btn.focus_mode=Control.FOCUS_NONE
	districts.pressed.connect(_districts.bind("wijken"))
	entire.pressed.connect(_districts.bind("hele_urk"))
	add_child(presentation)
	presentation.install(self)
	add_child(layers)
	layers.install(self)
	# Keep playback next to the date, outside the changing shortcut groups.
	var timeline_row:Node=interface.date_label.get_parent()
	play.reparent(timeline_row,false)
	timeline_row.move_child(play,0)
	play.pressed.disconnect(_play)
	play.pressed.connect(_play_here)
	PlayButton.install(play)
	PlayButton.install(presentation.play)
	play.tooltip_text="Afspelen of pauzeren bij het gekozen jaar"
	presentation.play.tooltip_text="Afspelen of pauzeren (spatiebalk)"
	shore_key=_button(field,"Kust van nu",110,true)
	shore_key.position=Vector2(525.,13.)
	shore_key.tooltip_text="Toon of verberg de kustlijn als oriëntatie (K)"
	shore_key.toggled.connect(_line_changed)
	_swatches(valley_key,["#b98f5c","#867989","#96b076","#678551","#316980","#68a8ab","#d4af6d"])
	_swatches(wet_key,["#316980","#68a8ab","#d4af6d","#678551","#96b076"])
	_swatches(key_box,["#316980","#478185","#678551","#96b076"])
	_water_planes()
	_map_style(false)
	_feedback()
	if OS.has_feature("ios") or "--ios-preview" in OS.get_cmdline_user_args():
		ios_viewer = preload("res://scripts/ios_viewer.gd").new()
		add_child(ios_viewer)
		ios_viewer.install(self)

func _swatches(group:Control,colours:Array)->void:
	for i in colours.size():group.get_child(2*i).color=Color(colours[i])

func _districts(key:String,from_book:=false)->void:
	_pause()
	if from_book:
		_release_journey()
		_today()
	if not board.visible or on_bult or selected_date!=MODERN_DATE:return
	board.held_view=Vector3.ZERO
	board.set_camera(key,board.overhead,0. if from_book else 1.65)
	_refresh_camera()
	_feedback()

func _future_toggle()->void:
	if board.morgen.lesson:
		_pause()
		_today()
	else:_amsterdam(PLAY_TOEKOMST)

const KETEL_CLEARANCE:=["KETELMEER","Ruimte voor schepen","De brugkleppen kunnen omhoog voor hoge schepen."]
const KETEL_BALANCE:=["KETELMEER","In evenwicht","Aan beide kanten van een pijler komt tegelijk een stuk wegdek. Zo blijft de brug in evenwicht."]

# The map and its date label still show every event. At normal speed,
# group the short construction stages under one continuous explanation.
func _regional_overview(t:float)->Array:
	if not _ordinary_story or board.mode!="follow" or on_bult or journey!=Leg.OFF:return []
	if t>=board.dates[9] and t<board.dates[11]:
		return ["WIERINGERMEER","Weer onder water","De Duitse bezetter blaast in april 1945 de dijk op. Pas na het herstel kunnen de gemalen de polder weer leegpompen."]
	if t>=S.RAM1 and t<S.R_OPEN:
		return ["RAMSPOL","Een brug in drie delen","Het middelste deel kan straks omhoog. Zo kunnen hoge schepen onder de brug door."]
	if t>=board.dates[12] and t<1958.:
		return ["OOSTELIJK FLEVOLAND","De polder valt droog","Binnen de ringdijk pompen gemalen het water weg. De hoogste delen van de bodem komen het eerst boven water."]
	if t>=1968.83 and t<S.FROST:
		return KETEL_BALANCE
	if t>=S.THAW and t<1970.88 and (t<S.K_OPEN or not board.bridges.open_for_traffic):
		return KETEL_CLEARANCE
	if t>=board.dates[16] and t<1985.:
		return ["IJSSELMEER","Twee meren","De Houtribdijk is dicht. Aan de ene kant ligt het IJsselmeer, aan de andere het Markermeer."]
	return []

func _bridge_visit(t:float)->Array:
	if journey==Leg.MODERN:
		if t>=1968.9 and t<S.THAW:
			return KETEL_BALANCE
		if t>=S.THAW and (t<S.K_OPEN or not board.bridges.open_for_traffic):
			return KETEL_CLEARANCE
	return super._bridge_visit(t)

var _grouped_caption:=false

func _feedback()->void:
	if unified and canvas.visible and not board.visible:
		var fauna=field.regional.fauna
		var follow:=_narration()!=Narration.DETAIL and not till_trip
		if fauna.follow_plain!=follow:
			fauna.follow_plain=follow
			if selected_date>= -48050. and selected_date<= -35050.:field.draw_frame()
	var copy:Array=[]
	if unified and canvas.visible and board.visible and board.view_ready:
		copy=_regional_overview(selected_date)
	if _grouped_caption and copy.is_empty():
		# A bookmark can select the same stage as the last automatic frame.
		# The two inherited caption caches must then refresh their details.
		_section=-1
		story=""
	_grouped_caption=not copy.is_empty()
	super._feedback()
	if _grouped_caption:_show_story(copy)
	if is_instance_valid(future_button):
		future_button.visible=board.visible and (board.morgen.lesson or (selected_date==MODERN_DATE and not on_bult and journey==Leg.OFF))
		if is_instance_valid(entire):
			entire.visible=future_button.visible and not board.morgen.lesson
			districts.visible=entire.visible
			if entire.visible and board.mode in board.DISTRICTS:
				_show_story(["HEDEN","Urk aan weerszijden van de vaart","Volg de Urkervaart naar het oosten. Ten noorden liggen de winkels van Urkerhard en de Oranjewijk. Aan de overkant zie je bedrijven en de eerste huizen van de Zeeheldenwijk."])
		future_button.text="Terug naar heden" if board.morgen.lesson else "Een blik in de toekomst"
	if on_bult and board.visible and board.mode=="urk":
		if board.leven.lesson:
			interface.date_label.text=board.leven.calendar(selected_date)
			_show_story(board.leven.story(selected_date))
		elif board.morgen.lesson:
			interface.date_label.text=str(floori(board.morgen.year))
			_show_story(board.morgen.story())
		elif board.zee.lesson:
			interface.date_label.text=str(floori(selected_date))
			_show_story(board.zee.story())
		elif board.groei.lesson:
			interface.date_label.text=str(floori(selected_date))
			_show_story(board.groei.story(selected_date))
		elif board.polder.lesson:
			if selected_date>=1939.+275./365. and selected_date<1939.+276./365.:interface.date_label.text="3 oktober 1939"
			if selected_date>=1942.+350./365. and selected_date<1942.+351./365.:interface.date_label.text="17 december 1942"
	if not is_instance_valid(shore_key):return
	shore_key.visible=not board.visible and field.shown_source=="model" and not ice_row and field.regional.stroke_weight>.01
	shore_key.set_pressed_no_signal(field.regional.coast_on)
	if not unified or not canvas.visible or board.visible or field.shown_source!="model":return
	if field.area!="region" or _study_weight()>=.5 or _narration()!=Narration.DETAIL:return
	if selected_date>=1311. and selected_date<1325.:
		_show_story(["KUINDERBOS","Een sloot boven het land","In oude sloten bleef klei achter. Na de drooglegging zakte het veen ernaast verder weg dan de klei. De sloten tekenen zich op de hoogtekaart af als smalle ruggen."])
	elif selected_date>=1405. and selected_date<1420.:
		_show_story(["SCHOKLAND","Samen op een terp","Eerst had elk erf een eigen heuveltje. In de veertiende eeuw gingen gezinnen op vier grote terpen bij elkaar wonen. Samen konden ze de terpen verder ophogen."])

func _line_changed(on:bool)->void:
	shore_key.set_pressed_no_signal(on)
	coast_button.set_pressed_no_signal(on)
	super._line_changed(on)

func _water_planes()->void:
	# Continue the paint into the surrounding water at both scales.
	# Only the two original meshes carry shoreline or relief information.
	var outside:=preload("res://scripts/buitenwater_05Z.gdshader")
	village_sea.shader=outside
	village_sea.set_shader_parameter("wavelength",.85)
	for child in field.close.get_children():
		if child is MeshInstance3D and child.mesh is PlaneMesh and is_equal_approx(child.position.y,-.003):
			child.material_override=village_sea
			break
	chart_sea.shader=outside
	chart_sea.set_shader_parameter("wavelength",330.)
	var sea:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=Vector2(64000.,64000.)
	sea.mesh=plane
	sea.position.y=-1.
	sea.material_override=chart_sea
	field.late.add_child(sea)

func _map_style(on:bool)->void:
	var style:=2. if on else 1.
	for mat in [board.surface,field.close.shore_driver.sea,field.close.shore_driver.land,field.late.paint,village_sea,chart_sea]:
		mat.set_shader_parameter("map_style",style)
	field.regional.full_map=on
	if not on:
		field.regional.fauna.select_view(false,false)
		field.regional.p14.inspect=false
		field.regional.travel.inspect=false
		field.regional.early.inspect=false
		field.regional.voyage.inspect=false
		field.regional.peat_farms.inspect=false
		field.regional.coast.inspect=false
		field.regional.camps.view=Places.Site.NONE
	# Keep labels and moving construction points, but leave the date card clear.
	board.show_distance_scale=not on
	board.names.queue_redraw()
	if board.visible:board.set_projection()
	else:field.draw_frame()

const PlayButton=preload("res://scripts/play_button.gd")
var map_archive:Button

func _play_here()->void:
	if not canvas.visible:
		# The reference maps are static. Hand the selected date back to
		# the existing 3D clock before asking it to advance.
		if comparison.visible:comparison.close_comparison()
		if holocene_comparison.visible:holocene_comparison.close_comparison()
		_open_east()
		if not canvas.visible:return
	_play()

func _atlas_home()->void:
	_pause()
	_release_journey()
	_cancel_orbit()
	_hide_references()
	overview_requested=false
	_atlas_view={}
	_bookmark=-1.
	_wait_for_region=false
	board.touring=false
	board.port_only=false
	lock_target=0.
	field.regional.lock_amount=0.
	steady_view.set_pressed_no_signal(false)
	book.select(0)
	pick_year(_opening_year())
	counter=selected_date
	field.move_to("region","tilt",0.)
	_orient(0.)
	_refresh_transport()
	_feedback()

# Use the existing Atlas clock and its glacial and modern bookmarks.
# Only restore a camera when returning to the original date and map.
var _atlas_view:Dictionary={}

func _show_original()->void:
	_atlas_view={"date":selected_date,"works":board.visible,"mode":board.mode,
		"overhead":board.overhead,"port":board.port_only,"area":field.area,
		"angle":field.angle,"depth":field.depth,"local":board.visible and not on_bult and work_clock<0.}
	super._show_original()

func _open_east()->void:
	var saved:=_atlas_view
	_atlas_view={}
	dragging=false
	has_pending=false
	super._open_east()
	if not canvas.visible or saved.is_empty() or not is_equal_approx(selected_date,saved.date):return
	if saved.local and not board.visible:
		_open_urk(saved.date,saved.port)
	if board.visible!=saved.works:return
	if board.visible:
		board.port_only=saved.port
		board.set_camera(saved.mode,saved.overhead,0.)
		_refresh_camera()
	else:
		field.move_to(saved.area,saved.angle,0.,saved.depth)
	_feedback()

func _unhandled_input(event:InputEvent)->void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE:
		if unified and not canvas.visible and east_button.is_visible_in_tree() and not _zoom_blocked() and not help_dialog.visible and not source_credits_dialog.visible:
			get_viewport().set_input_as_handled()
			_open_east()
			return
	super._unhandled_input(event)

func _input(event:InputEvent)->void:
	if layers.capture(event) or presentation.capture(event):return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_B and not (event.ctrl_pressed or event.meta_pressed or event.alt_pressed):
		if _can_turn() and board.visible and board.urban.amount>.001 and board.camera.get_cull_mask_value(19) and not (book.get_popup().visible or source_choice.get_popup().visible):
			board.buurten.set_detail(not board.buurten.detail)
			board.names.queue_redraw()
			get_viewport().set_input_as_handled()
			return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_K and not (event.ctrl_pressed or event.meta_pressed or event.alt_pressed) and _can_turn() and not board.visible:
		if book.get_popup().visible or source_choice.get_popup().visible:return
		if shore_key.visible or (coast_button.visible and not coast_button.disabled):
			_line_changed(not field.regional.coast_on)
			get_viewport().set_input_as_handled()
			return
	super._input(event)

# A plate of the itinerary can stay in the same year for several seconds.
# Only update the chapter coordinate through the normal pause/speed clock.
func _next_counter(delta:float)->float:
	if _watching_plain() and counter>=DOGGERLAND_TIMES[0][1] and counter<DOGGERLAND_TIMES[-1][1]:
		var seconds:=_between(DOGGERLAND_TIMES,counter,1)
		var step:=_frame_seconds if _frame_seconds>=0. else delta
		return _between(DOGGERLAND_TIMES,seconds+clampf(step,0.,.25))
	var value:=super._next_counter(delta)
	if field.regional.voyage.inspect and valley_clock>=0.:
		field.regional.voyage.seconds=valley_clock
	return value

func _present_date()->void:
	if not self_driven and unified:
		_ordinary_story=false
		field.regional.fauna.follow_plain=false
		field.islet.active=false
		board.amstel.patrol=false
		board.pilot.lesson=false
		board.fish.lesson=false
		board.dorp.lesson=false
		board.eiland.lesson=false
		board.polder.lesson=false
		board.leven.lesson=false
		board.morgen.reset(board)
		board.zee.reset()
		board.groei.lesson=false
		board.groei.harbour=false
		field.regional.voyage.inspect=false
		field.regional.peat_farms.inspect=false
		field.regional.coast.inspect=false
	super._present_date()

func _process(delta:float)->void:
	var before:float=valley_clock
	var old:float=selected_date
	super._process(delta)
	if unified and board.visible:board.animate_traffic(delta)
	if unified and field.islet.active and before>=0. and valley_clock<0.:
		field.islet.active=false
		field.draw_frame()
	if unified and (field.regional.peat_farms.inspect or field.regional.coast.inspect) and before>=0. and valley_clock<0.:
		field.regional.peat_farms.inspect=false
		field.regional.coast.inspect=false
		field.draw_frame()
	if unified and field.regional.voyage.inspect and before!=valley_clock:
		if valley_clock<0.:field.regional.voyage.inspect=false
		if old==selected_date or valley_clock<0.:field.draw_frame()
	layers.refresh()
	presentation.tick(delta)

# From due south the figures overlap. Ease towards the photographer's
# side only in automatic playback from north-up. The first drag or turn
# takes over immediately and stays in effect through later seeks.
var _face_plank:=false

func _orient(value:float)->void:
	_face_plank=false
	super._orient(value)

func _drive_works()->void:
	if on_bult and board.morgen.lesson:
		board.morgen.seek(clampf(work_clock-LEAD+DURATION_V,0.,DURATION_V))
		board.present_position=1.
	if on_bult and board.zee.lesson:
		board.zee.seconds=clampf(work_clock-LEAD+DURATION_V,0.,DURATION_V)
		board.present_position=smoothstep(63.,68.,board.zee.seconds)
	super._drive_works()
	if _face_plank and on_bult and board.polder.lesson and board.mode=="urk":
		var s:float=board.polder.clock(board.year)
		var turn:=-1.50*smoothstep(37.4,41.5,s)*(1.-smoothstep(43.,48.,s))
		if not is_equal_approx(turn,bearing):super._orient(turn)

func _amsterdam(id:int)->void:
	_face_plank=false
	book.select(0)
	_release_journey()
	if not board.prepare_early():
		push_error("De kust van Urk kon niet worden geladen.")
		return
	_open_urk(FIRST_YEAR,false)
	on_bult=true
	stop_at=-1.
	board.pilot.lesson=PILOT_DATES.has(id)
	board.fish.lesson=FLEET_DATES.has(id)
	board.dorp.lesson=DORP_DATES.has(id)
	board.eiland.lesson=EILAND_DATES.has(id)
	board.polder.lesson=POLDER_DATES.has(id)
	board.leven.lesson=LEVEN_DATES.has(id)
	board.morgen.lesson=FUTURE_SEC.has(id)
	board.zee.lesson=VISREIS_SEC.has(id)
	board.groei.harbour=KADE_DATES.has(id)
	board.groei.lesson=board.groei.harbour or GROEI_DATES.has(id)
	board.amstel.patrol=AMSTERDAM_DATES.has(id)
	var dates:=AMSTERDAM_DATES
	bult_timing=board.amstel.TIMES
	if board.leven.lesson:
		dates=LEVEN_DATES
		bult_timing=board.leven.TIMES
	elif board.morgen.lesson:
		dates=FUTURE_SEC
		# Keep the base terrain on the last survey. The scenario owns
		# its calendar and cannot extend the historical timeline.
		bult_timing=[[0.,MODERN_DATE],[DURATION_V,MODERN_DATE]]
	elif board.zee.lesson:
		dates=VISREIS_SEC
		bult_timing=board.zee.TIMES
	elif board.groei.harbour:
		dates=KADE_DATES
		bult_timing=board.groei.HARBOUR_TIMES
	elif board.groei.lesson:
		dates=GROEI_DATES
		bult_timing=board.groei.TIMES
	elif board.polder.lesson:
		dates=POLDER_DATES
		bult_timing=board.polder.TIMES
	elif board.eiland.lesson:
		dates=EILAND_DATES
		bult_timing=board.eiland.TIMES
	elif board.dorp.lesson:
		dates=DORP_DATES
		bult_timing=board.dorp.TIMES
	elif board.fish.lesson:
		dates=FLEET_DATES
		bult_timing=board.fish.TIMES
	elif board.pilot.lesson:
		dates=PILOT_DATES
		bult_timing=board.pilot.TIMES
	var date:float=dates[id]
	_face_plank=id==PLAY_POLDER and is_zero_approx(bearing)
	work_clock=LEAD-DURATION_V+(date if _timed_stops() else _between(bult_timing,date,1))
	_drive_works()
	if id==U_VAST:_orient(-1.50)
	if id==U_RAZZIA:_orient(-.46)
	if id in [V_WAL,V_ZEE]:_orient(.88)
	if not presentation.active:presentation.toggle()
	if id in [PLAY_LEVEN,PLAY_TOEKOMST,PLAY_VISREIS,PLAY_KADE,PLAY_GROEI,PLAY_AMSTERDAM,PLAY_PILOT,PLAY_FLEET,PLAY_DORP,PLAY_EILAND,PLAY_POLDER]:_play()

func _timed_stops()->bool:
	return board.morgen.lesson or board.zee.lesson

func _local_stops()->Array:
	if not on_bult:return []
	if board.leven.lesson:return LEVEN_STOPS
	if board.morgen.lesson:return FUTURE_STOPS
	if board.zee.lesson:return VISREIS_STOPS
	if board.groei.harbour:return KADE_STOPS
	if board.groei.lesson:return GROEI_STOPS
	if board.polder.lesson:return POLDER_STOPS
	if board.eiland.lesson:return EILAND_STOPS
	if board.dorp.lesson:return DORP_STOPS
	if board.fish.lesson:return FLEET_STOPS
	if board.pilot.lesson:return PILOT_STOPS
	return []

func _local_dates()->Dictionary:
	if board.leven.lesson:return LEVEN_DATES
	if board.morgen.lesson:return FUTURE_SEC
	if board.zee.lesson:return VISREIS_SEC
	if board.groei.harbour:return KADE_DATES
	if board.groei.lesson:return GROEI_DATES
	if board.polder.lesson:return POLDER_DATES
	if board.eiland.lesson:return EILAND_DATES
	if board.dorp.lesson:return DORP_DATES
	if board.fish.lesson:return FLEET_DATES
	return PILOT_DATES

func _play()->void:
	if not _local_stops().is_empty() and work_clock>=LEAD and not work_playing:
		work_clock=LEAD-DURATION_V
		_drive_works()
	super._play()
	if not unified or _ordinary_story or till_trip:return
	if journey!=Leg.OFF:
		_feedback()
		return
	if (moving_time and valley_clock<0.) or (work_playing and board.mode=="follow" and not on_bult):
		_ordinary_story=true
		_feedback()

func _sync_island_seek()->void:
	super._sync_island_seek()
	if not is_instance_valid(board) or not is_instance_valid(tour_button):return
	lenses.follow.visible=not board.morgen.lesson
	var stops:=_local_stops()
	var moment:float=board.zee.seconds if board.zee.lesson else selected_date
	if board.morgen.lesson:moment=board.morgen.seconds
	var captions:Array=[]
	if on_bult and board.leven.lesson:
		captions=["Kaap","Veer","Afslag","Bel","Pomp","Schip","Sluis","Bus","Water"]
		seek.get_parent().get_child(1).text="1950"
		seek.tooltip_text="Volg de schepen en ontdek hoe Urk aan drinkwater kwam."
	elif on_bult and board.morgen.lesson:
		captions=["Port","Akkers","Kade","Haven","Weg","Werf","Groen","Oost","2040"]
		seek.get_parent().get_child(1).text="2040"
		seek.tooltip_text="Verken één mogelijke toekomst van Urk. De gewone tijdlijn loopt tot Heden."
		lenses.urk.text="Urk"
		harbour_button.hide()
		roads_button.hide()
	elif on_bult and board.zee.lesson:
		captions=["Vloot","Kotter","Netten","Afslag","Westwal","Laden","Weg","West","Oost"]
		seek.get_parent().get_child(1).text="2027"
		seek.tooltip_text="Volg de vis van de Noordzee naar Urk en bekijk de jachthaven."
	elif on_bult and board.groei.harbour:
		captions=["Oost","Land","Hal","1974","1978","1982","Westwal","Meer","2005"]
		seek.get_parent().get_child(1).text="2005"
		seek.tooltip_text="Volg de visafslag van de Oosthavenkade naar de Schipperkade en de Westwal."
	elif on_bult and board.groei.lesson:
		captions=["Kade","Flatten","Noord","Afslag","Hoeken","Hooiland","Hard","Westwal","Polder"]
		seek.get_parent().get_child(1).text="2005"
		seek.tooltip_text="Volg de woningbouw en de visindustrie van de haven tot in de polder."
	elif on_bult and board.polder.lesson:
		captions=["Kotter","Bagger","Dijk","Vloot","Ring","Droog","Stoom","Razzia","Vrij"]
		seek.get_parent().get_child(1).text="1945"
		seek.tooltip_text="Volg de dijkbouw, het zakken van het water en de oorlogsjaren op Urk."
	elif on_bult and board.eiland.lesson:
		captions=["School","Haven","Raad","Metz","UK 64","Kamp","Vloed","Werf","Dijk"]
		seek.get_parent().get_child(1).text="1932"
		seek.tooltip_text="Volg de school, de werven en de officieren op het eiland Urk."
	elif on_bult and board.dorp.lesson:
		captions=["1819","1834","1836","1845","1851","1856","1867","1885","1901"]
		seek.get_parent().get_child(1).text=str(floori(bult_timing[-1][1]))
		seek.tooltip_text="Volg de haven, de Afscheiding en de bouw van de kerk en de vuurtoren."
	elif on_bult and board.fish.lesson:
		captions=["Reede","1832","1857","UK","Haring","Geul","Zee","Ansj.","Bot"]
		seek.get_parent().get_child(1).text="1900"
		seek.tooltip_text="Volg de vloot van Urk naar de Noordzee en terug. Het visseizoen van 1890 duurt hier extra lang."
	elif on_bult and board.pilot.lesson:
		captions=["1617","1628","Preek","Vuur","1662","Val","VOC","Ton","1705"]
		seek.get_parent().get_child(1).text="1705"
		seek.tooltip_text="Van het eerste vuur tot de gereformeerde gemeente. Volg het schip door het donkere water."
	var n:=0
	for y in bult_buttons:
		var button:Button=bult_buttons[y]
		button.text=str(y) if stops.is_empty() else captions[n]
		button.tooltip_text="" if stops.is_empty() else book.get_item_text(book.get_item_index(stops[n]))
		if not stops.is_empty():button.set_pressed_no_signal(absf(moment-_local_dates()[stops[n]])<.012)
		n+=1

func _visit(y:int)->void:
	var stops:=_local_stops()
	if not stops.is_empty():
		var id:int=stops[bult_buttons.keys().find(y)]
		var sec:=float(_local_dates()[id]) if _timed_stops() else _between(bult_timing,_local_dates()[id],1)
		_seek_works(sec*seek.max_value/DURATION_V)
		return
	super._visit(y)

func _island_story(t:float)->Array:
	if not on_bult:return super._island_story(t)
	if board.leven.lesson:return board.leven.story(t)
	if board.morgen.lesson:return board.morgen.story()
	if board.zee.lesson:return board.zee.story()
	if board.groei.lesson:return board.groei.story(t)
	if board.polder.lesson:return board.polder.story(t)
	if board.eiland.lesson:return board.eiland.story(t)
	if board.dorp.lesson:return board.dorp.story(t)
	if board.fish.lesson:return board.fish.story(t)
	if board.pilot.lesson:
		if t<1628.:return ["URK","Een vuur voor de schippers","Op 1 september 1617 brandt het eerste kolenvuur. De vuurstoker houdt het vuur ’s nachts aan. Passerende schippers betalen mee via het vuurgeld."]
		if t<1660.:return ["URK","Een kleine gemeente","Petrus Salebien wordt in 1628 de eerste gereformeerde predikant. De meeste Urkers blijven katholiek. Amsterdam koopt de rechten over het eiland pas in 1660."]
		if t<1661.78:return ["URK","Katholieken bij de preek","Ook katholieke Urkers komen soms luisteren. De Amsterdamse bezoekers horen in 1661 de preek en overwegen de verkiezing van de grotendeels katholieke bestuurders te veranderen."]
		if t<1662.:return ["URK","De Commissie van de Pilotage","Amsterdam, Hoorn, Enkhuizen en Medemblik houden samen toezicht op loodsen, tonnen en bakens. Bij de inspectie krijgt Witsen het verzoek om de kolen droog te laten bewaren."]
		if t<1677.:return ["URK","Sinaasappelen en witte port","Als de Samuel vastloopt, ontstaat er onenigheid over de lading. In 1662 bemiddelt dominee Landswerven tussen de Urker vissers en een Amsterdamse koopman."]
		if t<1680.:return ["URK","Invloed van Amsterdam","Burgemeester Valckenier probeert katholieke gebruiken terug te dringen. In 1677 stuurt de bisschop nog een priester naar Urk. Op zee wijst de vuurbaak de weg."]
		if t<1680.29:return ["ZUIDERZEE","Een omweg door dieper water","Tussen het Enkhuizerzand en de stenige Vormt ligt een diepe vaargeul, het Val van Urk. Drijvende tonnen wijzen de weg. Met Z kun je de diepte tonen of verbergen."]
		if t<1680.61:return ["ZUIDERZEE","Op weg naar Texel","De VOC heeft eigen loodsen. Een schip uit Amsterdam kan met weinig lading door de Zuiderzee varen en bij Texel verder worden beladen. Let op de bocht bij Urk."]
		if t<1681.:return ["ZUIDERZEE","Bakens en een peillood","Vanaf het dek zie je de diepte moeilijk. Schippers letten op de tonnen en het vuur. Een lijn met een stuk lood eraan helpt om de diepte te peilen."]
		return ["URK","Dezelfde kerk, andere tijden","Rond 1700 zijn steeds meer Urkers gereformeerd. De druk uit Amsterdam en het werk van predikanten spelen mee. Eerder luisterden ook katholieken naar de preek."]
	if not board.amstel.patrol:return super._island_story(t)
	if t<1661.58:return ["URK","Bezoek uit Amsterdam","Op 21 augustus 1661 varen de Urker bestuurders hun Amsterdamse gasten tegemoet. Urk heeft nog geen haven. De bezoekers moeten voor de kust voor anker gaan."]
	if t<1662.:return ["URK","Aan de rand van de klif","De Amsterdammers meten nog maar dertig voet tussen de vuurbaak en de zee. Als de klif verder afbrokkelt, dreigen schippers hun lichtpunt in het donker te verliezen."]
	if t>=1710. and t<1711.:return ["URK","Witsen bekijkt de schade","Na de storm van 1710 komt de Amsterdamse burgemeester Nicolaas Witsen zelf kijken. Hij zet zich in voor een sterkere zeewering aan de zuidwestkant van Urk."]
	if t>=1755. and t<1780.:return ["URK","Voor anker op de Reede","Urk heeft nog geen haven. Aan de oostkant van het eiland liggen de schuiten voor anker op de rede, een ankerplaats voor de kust."]
	if t>=1780. and t<1782.:return ["URK","Het Topshoofd","Een dam van palen en zeegras geeft de schuiten meer beschutting. Vanaf de dam roeien vissers naar hun schip."]
	if t>=1785. and t<1787.:return ["URK","Ook de toren wijst de weg","Tijdens de bouw van het Kerkje aan de Zee wijst een houten baken schippers de weg. Op 17 december 1786 komen de Urkers in de nieuwe kerk bijeen."]
	return super._island_story(t)
