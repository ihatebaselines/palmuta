extends RefCounted

# A replay inherits the record of the previous game, never live quest flags or gear.
static func unlocked(d):
	return 3 in d.badges

static func inherit_record(d,previous):
	d.ng_plus=true
	for k in ["found_cards","badges","totals","rivals"]:
		d[k]=previous[k].duplicate(true)

const EARLY_TOLERANCE=12
const MATEI=2
const ROBI=1
const NICU=0
const CIPRI=6
const BORA=3
const DEALS={
	MATEI:["Ceasul lui Matei","Matei’s watch",
		"„Mai stau o clipă cu mâna sus. Dar dacă sari degeaba, plătești dublu.”\nAi 120 ms în plus când Matei vede palma. O greșeală costă 8 puncte în loc de 4.",
		"“I’ll hold my hand back. Jump the gun and you pay double.”\nGet 120 ms extra when Matei spots a slap. A false slap costs 8 points instead of 4."],
	ROBI:["Ce ascunde Lupu","What Lupu found",
		"„Lupu a venit cu două cărți în gură. Pe care o fi mestecat-o?”\nÎncepi cu Mănușa. Robi păstrează Ibricul. Se aplică pragurile obișnuite de tarot.",
		"“Lupu brought back two cards in his teeth. Which one did he chew?”\nYou start with the Glove. Robi keeps the Coffee Pot. Normal tarot thresholds apply."],
	NICU:["La nicovală","At the anvil",
		"„Îți schimb tava cât e fierbinte. Vreau să văd cât reziști.”\nPrima schimbare a ofertei e gratuită la fiecare mână. Nicu are 8 puncte în plus la limită.",
		"“I’ll swap the tray while it’s hot. Let’s see how long you last.”\nThe first reroll of each hand is free. Nicu gains 8 extra tolerance."],
	CIPRI:["Urma cerbului","The stag’s trail",
		"„Dacă-mi prinzi palma, îți arăt urma pe care aș merge eu.”\nCând câștigi mâna, vezi cea mai slabă ceașcă rămasă. Cipri are 12 puncte în plus la limită.",
		"“Beat me to the slap and I’ll show you which trail I’d take.”\nWin a hand to reveal the weakest cup left. Cipri gains 12 extra tolerance."],
	BORA:["Picătura din mânecă","A drop up his sleeve",
		"„Am păstrat o picătură pentru tine. Dacă mă bați, plătesc eu masa.”\nBora începe cu Picătura de Bora în mână. Primești încă 24 de lei dacă învingi.",
		"“I saved a drop for you. Beat me and I’ll pick up the tab.”\nBora starts with Drop of Bora in hand. Earn an extra 24 lei if you win."]
}

static func offer(h):
	var id=h.seats[0]
	var row=DEALS[id]
	var en=TranslationServer.get_locale().begins_with("en")
	h.phase="ian"
	h.panel(row[int(en)],row[2+int(en)],[
		["Deal" if en else "Bat palma",h.start_challenge.bind(id)],
		["Play without the deal" if en else "Joc fără învoială",h.start_challenge.bind(-1)],
		["Back" if en else "Înapoi",h.leave]
	],"IAN   ◆   "+h.short_name().to_upper(),h.table_fx.icon(id))
