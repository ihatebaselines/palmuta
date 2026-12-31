extends RefCounted

# One observer per contest. The book in the slot is written only on completion.
# Nicu, Robi, Matei, Bora, Purcar, Petruț, Cipri, Mocan.
const BASE=[.095,.19,.075,.19,.12,.18,.145,.135]
const TRUST=[.16,.52,.33,.41,.62,.12,.27,.25]
const REST_SCALE=[1.15,.84,1.10,.88,1.02,.92,1.06,1.]
const SPEED=.30
const BAIT=.12
const KEEP=.60
const REST=6.
const SANDWICH=2
var who=0
var heat=0.
# Temporary pressure in this duel only. Gossip never carries intoxication.
const BLUFF_CHANGE=[-.032,.113,.067,.088,-.054,.064,-.048,.035]
const RHYTHM_CHANGE=[.041,.083,-.095,-.078,.034,.105,.052,-.057]
var roll=RandomNumberGenerator.new()
var sample={}
var gossip=.5
var rumour_bites=.25
var rumour_casts=0.
var player_run=0
var local_baits=0
var local_bit=0
var local_casts=0
var local_hands=0
var past={}
var local_n=0.
var local_speed=0.
var exposed_at=-1.
var ready_at=-1.
var last_tarot=-1
var last_play=""
var completed=false
var habits=preload("res://Han/AI/observatii.gd").new()
var openings=0
var fakes=0
var interrupts=0
var pace=0
var coeff_speed=SPEED
var coeff_bait=BAIT
var keep=KEEP
var cooldown=REST

func start(book,id,key):
	who=id
	heat=0.
	roll.seed=key^0x5bad31
	var rumour=book.get("hall",{})
	gossip=(2.+rumour.get("sum",0.))/(4.+rumour.get("n",0.))
	rumour_bites=(1.+rumour.get("bit",0.))/(4.+rumour.get("baits",0.))
	rumour_casts=minf(1.,rumour.get("tarots",0.)/(3.+rumour.get("hands",0.)))
	past=book.get(str(id),{}).duplicate(true)
	habits.begin(past,rumour,id,TRUST[id])
	sample={}
	for k in ["n","sum","baits","bit","doubles","sandwich","errors","tarots","hands"]:
		sample[k]=float(past.get(k,0.))*keep
	local_n=0.
	local_speed=0.
	local_baits=0
	local_bit=0
	local_casts=0
	local_hands=0
	player_run=0
	exposed_at=-1.
	ready_at=-1.
	last_tarot=-1
	last_play=""
	completed=false
	interrupts=0
	openings=0
	fakes=0
	pace=0

func speed():
	return (4.*lerpf(.5,gossip,TRUST[who])+sample.sum)/(4.+sample.n)

func gullible():
	return (4.*lerpf(.25,rumour_bites,TRUST[who])+sample.bit)/(4.+sample.baits)

func cast_rate():
	return minf(1.,(3.*rumour_casts*TRUST[who]+sample.tarots)/(3.+sample.hands))

func hand_result(winner):
	sample.hands+=1.
	local_hands+=1
	player_run=mini(player_run+1,3) if winner==0 else 0

func chance():
	var traps=gullible()-.25
	var pressure=0.
	match who:
		1:pressure=.20*traps
		2:pressure=-.01*player_run
		3:pressure=.019*player_run
		4:pressure=.07*cast_rate()
		5:pressure=.05 if fakes%2==1 else -.015
		7:pressure=.04 if pace%3==0 else -.01
	return clampf(BASE[who]+coeff_speed*(speed()-.5)+coeff_bait*traps+pressure+heat*BLUFF_CHANGE[who],.035,.36)

# An ignored feint counts once, and only if there was time to see it.
func close_window(now,wrong=false):
	if exposed_at<0.:return
	var age=now-exposed_at
	exposed_at=-1.
	if age<.12:return
	sample.baits+=1.
	local_baits+=1
	if wrong and age<=.65:
		sample.bit+=1.
		local_bit+=1

func attempt(now,eligible,force_demo=false):
	close_window(now)
	if not eligible or (now<ready_at and not force_demo):return false
	openings+=1
	if not force_demo and roll.randf()>=chance():return false
	fakes+=1
	exposed_at=now
	ready_at=now+cooldown*REST_SCALE[who]
	return true

func press(now,elapsed,legal,pattern):
	close_window(now,not legal)
	if not legal:
		sample.errors+=1.
		return
	var q=clampf((.64-elapsed)/.32,0.,1.)
	local_n+=1.
	local_speed+=q
	sample.n+=1.
	sample.sum+=q
	if pattern&SANDWICH:
		sample.sandwich+=1.
		last_play="sandwich"
	else:
		sample.doubles+=1.
		last_play="pair"

func tarot(id,rank=1):
	habits.cast(id,rank)
	sample.tarots+=1.
	local_casts+=1
	last_tarot=id
	last_play="tarot"

func finish(book,won,day):
	if completed:return
	completed=true
	var hall=book.get("hall",{})
	# Only direct observations travel around the inn. Never re-send old hearsay.
	var heard={"sum":local_speed,"n":local_n,"bit":local_bit,"baits":local_baits,"tarots":local_casts,"hands":local_hands}
	for k in heard:heard[k]+=keep*hall.get(k,0.)
	book.hall=heard
	var entry=sample.duplicate()
	entry.games=past.get("games",0)+1
	entry.beaten=past.get("beaten",0)+int(won)
	entry.won=won
	entry.day=day
	entry.last=last_play
	entry.card=last_tarot
	if won:
		entry.defeat=last_play
		entry.counter=last_tarot
	else:
		entry.defeat=past.get("defeat","")
		entry.counter=past.get("counter",-1)
	habits.save(entry,heard)
	book[str(who)]=entry

# Only tempo *between* flips. No change to a live slap deadline.
func rhythm():
	pace+=1
	var shift=heat*RHYTHM_CHANGE[who]
	if who in [1,5] and pace%2==0:shift*=-1.
	return sober_rhythm()+shift

func sober_rhythm():
	var quick=speed()-.5
	var traps=gullible()-.25
	var pairs=sample.doubles/(4.+sample.n)
	var sequences=sample.sandwich/(4.+sample.n)
	var streak=minf(1.,past.get("beaten",0)*.33)
	match who:
		0:return .14*pairs if pace%2==0 else -.05*pairs
		1:return (.11 if pace%3==1 else -.035)+.08*cast_rate()+.09*quick
		2:return -.04-.15*quick-.10*sample.errors/(3.+sample.hands)
		3:return (.13 if pace%2 else -.13)*(.65+quick+traps)
		4:return .12*streak-.09*quick
		5:return (.105+absf(quick)*.13)*(.93 if pace%2 else -.8)
		6:return .16*sequences-.13*quick
		7:return (.14 if (pace+past.get("games",0))%3==0 else -.056)*(1.+quick)
	return 0.

# Small anticipations on revealed patterns, in seconds. The table keeps its
# difficulty-specific reaction floor even during an opponent's best streak.
func anticipation(pattern,evolved):
	match who:
		0:return .052+.045*sample.doubles/(4.+sample.n) if pattern&1 else 0.
		1:return .025+.07*gullible() if sample.bit>=1. else .008
		2:return .012+.023*player_run
		3:return (.062 if evolved else .024)+.011*player_run
		4:
			var beat=past.get("defeat","")
			if (pattern&1 and beat=="pair") or (pattern&2 and beat=="sandwich"):return .075
			return .016+.03*cast_rate()
		5:return .069 if pace%2==1 else .006
		6:return .055+.046*sample.sandwich/(4.+sample.n) if pattern&SANDWICH else 0.
		7:return .074 if pace%3==0 else .014
	return 0.

func tactic(kind,danger=false,finish_line=false):
	var score=preference(kind,danger,finish_line)
	if heat<=0.:return score
	# Don't let the weighting create a card or override its legal targets.
	var favorite=false
	match who:
		0:favorite=kind in [5,9,13,25,27]
		1:favorite=kind in [1,2,7,10,11,12,24]
		2:favorite=kind in [1,2,11,23]
		3:favorite=kind in [5,6,9,13,20,21,27]
		4:favorite=kind in [0,3,11,17,19,21] if danger or last_tarot in [6,9,13,20] else kind in [5,9,20]
		5:favorite=kind in [16,20,22,25,26,30]
		6:favorite=kind in [1,2,10,12,14,15] if not danger else kind in [0,3,19]
		7:favorite=kind in [7,11,12,17,21,22]
	return score*(1.+heat*(.52 if favorite else -.09))

func preference(kind,danger,finish_line):
	var defense=kind in [0,3,7,11,12,17,19,21,22,28,30]
	var attack=kind in [5,6,9,13,16,20,21,22,24,25,26,27]
	match who:
		0:
			if kind in [5,9,13,25,27]:return 1.58
			if danger and defense:return 1.42
		1:
			if kind in [1,2,7,10,11,12,24]:return 1.42+.5*cast_rate()
			if defense:return 1.+.68*cast_rate()
		2:
			if kind in [1,2,11,23]:return 1.23
		3:
			if attack:return (1.72 if finish_line else 1.18)+.30*gullible()
		4:
			var counter=last_tarot if last_tarot>=0 else past.get("counter",-1)
			if counter in [5,6,9,13,16,20,21,22,24,25,26,27]:
				if defense:return 1.72
			elif counter>=0 and attack:return 1.54
			if danger and defense:return 1.45
		5:
			if kind in [16,20,25,30]:return 1.63
			if (attack if pace%2 else defense):return 1.35
		6:
			if kind in [1,2,10,14,15] and not danger:return 1.87
			if kind in [5,6,12,26]:return 1.37
		7:
			if kind in [21,22]:return 1.66
			if defense and danger:return 1.6
			if attack and player_run>=2:return 1.42
	return 1.

const CHALLENGE_RO=[
	"Ți-o las pe prima. A doua pereche-i a mea.",
	"Ia vezi, dau palma sau doar mă scarpin?",
	"Ține pasul, mă, că n-am venit să dorm!",
	"La ultima ceașcă o să uiți și cum te cheamă.",
	"Ți-am numărat cărțile jucate. Mai ai vreo idee?",
	"Vezi că și tăcerea are ritm.",
	"Tu te uiți la ultima. Eu o țin minte pe prima.",
	"Două palme ți le las. A treia te ia Someșul."
]
const CHALLENGE_EN=[
	"Take the first pair. The next one is mine.",
	"Am I slapping or just scratching an itch?",
	"Keep up! I didn't come here to sleep.",
	"By the last cup you'll forget your own name.",
	"I've counted your plays. Got anything left?",
	"Even silence has a rhythm.",
	"You watch the last card. I remember the first.",
	"Two slaps for you. On three, the river takes you."
]

func remark(en):
	if past and past.get("won",false) and past.get("last","")=="tarot":
		if who==4:return "Same tarot again? I've got a reply." if en else "Iar tarotul ăla? I-am pregătit răspunsul."
		return recall(past,en)
	if not past:
		if who==1 and rumour_bites>.36:return "Heard you slap at shadows." if en else "Cică dai palma și când trece o umbră."
		if who==4 and rumour_casts>.35:return "The whole bar knows your tarot tricks." if en else "Tot barul îți știe trucurile cu tarotul."
		if who==3 and gossip>.59:return "Fast hands, they said. Let's see." if en else "Mână iute, ziceau la bar. Ia să văd."
	elif who in [0,6] and past.get("won",false) and past.get("last","") in ["pair","sandwich"]:
		return recall(past,en)
	return CHALLENGE_EN[who] if en else CHALLENGE_RO[who]

static func recall(entry,en):
	if not entry.get("won",false):
		return "Last time I won. Want a rematch?" if en else "Data trecută am câștigat eu. Vrei revanșa?"
	match entry.get("last",""):
		"sandwich":return "I remember that sandwich. Watch the middle card." if en else "Țin minte sandvișul tău. Fii cu ochii pe cartea din mijloc."
		"pair":return "You beat me to that pair. Try it again." if en else "Mi-ai luat perechea de sub nas. Hai, mai încearcă."
		"tarot":return "I remember your last tarot card." if en else "Încă țin minte ultima ta carte de tarot."
	return "You won last time. My turn now." if en else "M-ai bătut data trecută. Acum e rândul meu."
