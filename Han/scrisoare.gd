extends RefCounted

# One physical clue per opponent, in cast order. The questions are the player's.
const OBJECTS=["Cheia fără dinți","Zgarda lui Lupu","Pachetul cusut","Asul îndoit","Odaia goală","Zăvorul","Ultima măsură"]
const FOUND=[
	"Nicu îți strecoară o cheie netedă. Pe ea, patru crestături. Bora ascunde o carte sub cot.",
	"Robi desface zgarda lui Lupu. Din căptușeală cade un petic de mănușă. Nicu se ridică brusc.",
	"Matei îți lasă pachetul. Sub cusătura roșie scrie «Dacă uit, întreabă-l pe Robi». E scrisul tău.",
	"Bora îndreaptă un as vechi. Când îl apropii de cheie, se vede o adresă. Mai lipsește un nume."
]
const EVENTS=[
	["De ce-ai făcut o cheie fără dinți?",
	"Am încercat trei pile. La fiecare răsărit, dinții creșteau la loc. Până mi-ai zis să-i fac din gheață.",
	"Ți-am cerut eu cheia?", "Ai plătit cu inelul de la mâna stângă. Vezi dunga albă? La cârciumă o tot freci cu degetul mare.",
	"Ce ușă deschide?", "Pe a lui Petruț. A vrut să rămână încuiat până pleacă Mara. Așa, Purcar n-avea pe cine trimite după ea.",
	"Pe cheie e ștanțat un as. Un singur om de aici îndoaie așii la colț."],
	["Ce-a găsit Lupu în zăpadă?",
	"Mănușa Marei. L-am pus pe urmă. A luat-o drept spre han și s-a oprit la scaunul tău.",
	"Eu purtam mănușa ei?", "Numai pe stânga. Cu dreapta țineai portița deschisă. Tu tremurai mai rău ca ea.",
	"Și ea încotro a luat-o?", "Am auzit sania poștei. La răscruce se văd tălpile saniei. Urme de întoarcere, ioc.",
	"Din petic cade o pilitură de fier. Nicu are aceeași pulbere pe manșetă."],
	["De ce-ai cusut pachetul meu?",
	"Tu mi l-ai dat. Mi-ai zis să-ți cer o țigară când te văd. Dacă-mi zici că le-am uitat și ieri, să fug după tine.",
	"De câte ori m-ai prins?", "Uite firul roșu. Câte-un nod pentru fiecare iarnă. Eu după șapte am încetat să le mai număr.",
	"Ce se întâmplă dacă mă lași să plec?", "Am încercat. Dimineața te-am găsit iar la poartă. Aveai zăpadă pe umeri până la urechi.",
	"Pe foița dinăuntru ai desenat o zgardă și un ac. Robi o să știe."],
	["De ce-ai ținut asul îndoit?",
	"Am jurat să-l desfac numai când îi bați pe toți patru. Îți ții minte partea ta din învoială?",
	"Eu ce-am pus la bătaie?", "Amintirea ultimei ei seri. Cât timp nu știai unde a plecat, nici Purcar nu putea scoate adresa de la tine.",
	"Mara era la masă?", "Ea a împărțit. La sfârșit, a pus asul în palma ta. Ai plâns și-ai întrebat dacă poți să uiți numai drumul.",
	"Ține asul la lumină lângă ușa mare. Pe partea albă a cărții încă mai e loc de scris."],
	["De ce nu închiriezi odaia Marei?",
	"Pun cheia pe cui seara. Dimineața o găsesc în broască, pe dinăuntru. De șapte ierni mă scol înaintea tuturor.",
	"Ți-e frică s-o deschizi?", "Odată am deschis-o. Pe pat era fularul meu ud. Am priceput cine umbla în somn.",
	"Ai primit vreo scrisoare?", "Una singură, fără adresă. Înăuntru era un fir roșu legat de o floare de măr.",
	"Dacă știi că i-e bine, spune-mi atât. Azi cred că pot să dorm."],
	["Cine-a întors cheia?",
	"Eu, prin gratii. Apoi ți-am aruncat-o. Până ieșeam eu, sania trecea râul. Așa ne-am înțeles.",
	"De ce n-ai strigat?", "În prima noapte am cântat cât am putut de tare. Lăutarii au prins melodia și au acoperit clopoțeii saniei.",
	"Ce voia Mara?", "Să poată scrie acasă când îi vine ei să scrie. I-am promis că n-o să-i dăm adresa nimănui.",
	"Ție pot să-ți spun. Mai primește scrisori aici, pe numele meu."],
	["De ce vă opriți cu o măsură mai devreme?",
	"Ultima-i a Marei. Când era aici, bătea cu lingurița în ceașcă. Acu’ ne oprim și ascultăm.",
	"Se mai aude ceva?", "Iarna trecută, o sanie. Anul ăsta, tu. Ai bătut același ritm pe masă când ai dat prima carte.",
	"Cine v-a învățat cântecul?", "Petruț, prin tavan. Două seri ne-a luat până să înțelegem că ne ținea isonul de sus.",
	"La a patra bătaie, sticla din spatele barului răspunde singură."]
]
const DAWN=[
	[[0,"Tu","Mara a ajuns. Atât mi-a dat voie să-ți spun."],[3,"Purcar","Atunci pot să sting lumina de sus."],[6,"Matei","Băiatu’… de data asta ți-am adus eu un pachet."]],
	[[0,"Purcar","Pentru cine lași scrisoarea?"],[3,"Tu","Pentru mine. Dacă mai uit, s-o citesc eu primul."],[6,"Matei","O pun în buzunarul meu. Tu iar uiți unde-ai lăsat-o."]]
]