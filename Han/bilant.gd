extends "res://Han/ornamente.gd"

# Per-attempt counters. Never derive them from persistent achievements or from
# the player's current hand, both of which may be reset before the result panel.
const PAPER=preload("res://Han/Foaie.png")
const NAVY=Color("162749")
const RED=Color("941d18")
const GOLD=Color("f7c36a")
const CREAM=Color("fff0cb")
var hands=0
var taken=0
var strikes={}
var cups=[0,0]
var spells=[0,0]
var start_cash=0
var start_ms=0
var last={}
var ribbon={}
var age=0.
var elapsed=0.
var showing=false
var pot=0
var costs=0
var offer_costs=0
var contract=0
var last_paid=-1
var in_duel=false
var posted=false
var live=""
var base=0
var bet=0
var last_reward=0

func offer():
	if not in_duel or not h.in_campaign():return loc("Amical","Practice")
	base=h.reward-bet
	var rule=h.challenge_id
	var brief=loc("Duel   %d lei","Duel   %d lei")%base
	if bet:brief+=loc("   ·   Miză %d","   ·   Bet %d")%bet
	if rule:
		var amount=h.Bank.hand_prize(rule)
		brief+="\n"+(loc("RARĂ  ","RARE  ") if amount>=15 else "")+loc("Mână câștigată  +%d","Win hand  +%d")%amount
	return brief

func charge(amount,swap=false):
	if in_duel and not posted and h.in_campaign():
		costs+=amount
		if swap:offer_costs+=amount

func earn(won,why):
	if not in_duel or posted or not h.in_campaign() or h.final_hand or last_paid==h.duel_no:return
	last_paid=h.duel_no
	last_reward=0
	if not won or not h.accepted_rule or why=="privilege":return
	last_reward=h.Bank.hand_prize(h.challenge_id)
	if h.challenge_id==7:last_reward+=clampi(5-int(h.t-h.pressed_time),0,5)
	pot+=last_reward

func pay_hands():
	if posted or not in_duel:return
	posted=true
	if h.in_campaign():h.data.coins+=pot

func ledger():
	if live=="":return
	var rows=live.split("\n")
	var height=91. if rows.size()>2 else 64.
	draw_set_transform(Vector2(24,181),-.019)
	var rect=Rect2(0,0,254,height)
	draw_texture_rect_region(PAPER,rect,Rect2(231,214,348,142))
	draw_rect(rect.grow(-4),Color("a86643"),false,1.)
	draw_rect(rect.grow(-7),Color("be855580"),false,1.)
	crest(Vector2(24,24),8,RED)
	crest(Vector2(230,24),8,RED)
	line(rows[0],32,30,190,17,RED,HORIZONTAL_ALIGNMENT_CENTER,true)
	line(rows[1],11,50,232,15,NAVY)
	if rows.size()>2:
		draw_line(Vector2(22,57),Vector2(232,57),Color("ab6b49"))
		line(rows[2],11,77,232,15,RED,HORIZONTAL_ALIGNMENT_CENTER,true)
	draw_set_transform(Vector2.ZERO)

func setup(game):
	h=game
	h.hud.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	z_index=60
	hide()

func begin():
	pot=0
	costs=0
	offer_costs=0
	contract=0
	last_paid=-1
	last_reward=0
	live=""
	posted=false
	in_duel=true
	bet=h.stake if h.duel_side else 0
	base=0
	hands=0
	taken=0
	cups=[0,0]
	spells=[0,0]
	strikes=h.History.EMPTY.duplicate()
	start_ms=Time.get_ticks_msec()
	start_cash=h.data.coins+(h.stake if h.duel_side else 0)
	last={}
	ribbon={}
	showing=false
	hide()

func strike(legal,delay):
	if strikes:h.History.strike(strikes,legal,delay)

func hand(won):
	hands+=1
	taken+=int(won)

func capture(won):
	if h.in_campaign() and won:
		var task=h.data.purse.get("task",-1)
		if h.Bank.fulfills(task,h.used_tarot,h.rolled_duel):contract=h.Bank.FEES[task]
		base=h.Bank.reward(h.data,h.seats[0])
		if not h.duel_side and h.seats[0]!=7:
			base+=h.power(0)+3*h.talent(2)+(24 if h.pact==h.Rematch.BORA else 0)
	else:base=0
	if not strikes:strikes=h.History.EMPTY.duplicate()
	var samples=strikes.valid
	last={"won":won,"opponent":h.short_name(),"hands":hands,"taken":taken,
		"slaps":strikes.slaps,"good":samples,"cups":cups.duplicate(),"spells":spells.duplicate(),
		"mean":roundi(.001*strikes.reaction_us/maxi(1,samples)),"best":roundi(.001*strikes.best_us),
		"mine":h.me,"cap":h.own_cap,"other":h.rival,"limit":h.cap,
		"duration":maxi(0,floori(.001*(Time.get_ticks_msec()-start_ms))),
		"practice":not h.in_campaign(),"net":0,"levels":0,"xp":0}

func settle(old_level,old_xp):
	in_duel=false
	if last.is_empty() or last.practice:return
	last.net=h.data.coins-start_cash
	var stakes=bet if last.won else -bet
	var returned=not last.won and (not h.data.hard or h.duel_side or h.seats[0]==7)
	var debit=0 if returned else costs
	last.bank={"duel":base,"hands":pot,"contract":contract,"bet":stakes,"offers":0 if returned else offer_costs,"paid":debit,"refund":costs-debit,"other":last.net+debit-base-contract-pot-stakes}
	last.levels=h.data.level-old_level
	last.xp=maxi(0,last.levels*h.Book.XP_LEVEL+h.data.xp-old_xp)
	celebrate(old_level)

func celebrate(previous):
	if h.data.level<=previous or not h.in_campaign():return
	var unlock=previous<h.Book.EVOLUTION_LEVEL and h.data.level>=h.Book.EVOLUTION_LEVEL
	ribbon={"level":h.data.level,"unlock":unlock}
	age=0.

func _process(dt):
	if h.mode in ["walk","intro","film","menu"]:in_duel=false
	var balance=""
	if in_duel and h.in_campaign() and not posted and (h.mode in ["slap","aim","pour","resolution","transition","dialog"]):
		balance=loc("Provocări  +%d lei","Challenges  +%d lei")%pot+"\n"+loc("Plăți  −%d   ·   Sold %d","Paid  −%d   ·   Cash %d")%[costs+bet,h.data.coins]
		if h.intense.active:
			var ii=h.intense
			var warn=ii.title(h)
			if ii.curse:warn=loc("Vindecare inversată!","Healing reversed!")
			elif ii.who==4 and ii.counter_at<=h.duel_no:warn=loc("Purcar · poate bloca","Purcar · counter ready")
			if ii.deadline>h.t:warn=ii.note
			balance+="\n"+warn
	if live!=balance:
		live=balance
		queue_redraw()
	if h.mode in ["intro","menu","film"]:
		ribbon={}
		last={}
	var active=not last.is_empty() and h.mode=="dialog" and h.phase in ["score","defeat","lost_score"]
	if active!=showing:
		showing=active
		elapsed=0.
		queue_redraw()
	if showing and elapsed<.85:
		elapsed+=dt
		queue_redraw()
	var announce=not ribbon.is_empty() and h.mode in ["dialog","walk","ritual"]
	if announce:
		if age==0.:h.cue("Descantec" if ribbon.unlock else "Jetoane",-11.,1.12)
		age+=dt
		if age>life():ribbon={}
		queue_redraw()
	var needed=showing or live!="" or (announce and not ribbon.is_empty())
	if visible!=needed:visible=needed

func life():
	return 3.5 if ribbon.get("unlock",false) else 2.45

func tip():
	var s=last
	if s.slaps>s.good:return loc("Apasă doar la pereche sau sandviș.","Slap only on a pair or sandwich.")
	if not s.good:return loc("Urmărește ultimele trei cărți.","Watch the last three cards.")
	if s.taken*2<s.hands:return loc("Încearcă să prinzi perechile mai repede.","Try to catch pairs sooner.")
	if not s.won:return loc("Păstrează o carte de apărare pentru final.","Save a defensive card for the last hand.")
	return loc("Nicio palmă greșită în duel.","No false slaps this duel.")

func report():
	var s=last
	var ease=1. if h.motion!=0 else 1.-pow(1.-minf(1.,elapsed/.48),3.)
	draw_set_transform(Vector2(39.-40.*(1.-ease),size.y*.5-184.))
	var rect=Rect2(0,0,346,390 if s.practice else 467)
	box(rect,Color("3a190f"),Color("c8964e"))
	draw_texture_rect_region(PAPER,rect.grow(-4),Rect2(231,214,348,391))
	draw_rect(rect.grow(-10),Color("995a33"),false,1.)
	crest(Vector2(33,34),10,RED)
	crest(Vector2(313,34),10,RED)
	line(loc("Bilanțul duelului","Duel report"),40,42,266,23,NAVY,HORIZONTAL_ALIGNMENT_CENTER,true)
	line("%s    ◆    %02d:%02d"%[s.opponent,s.duration/60,s.duration%60],20,66,306,16,RED)
	var accuracy="%d%%"%roundi(100.*s.good/maxi(1,s.slaps)) if s.slaps else "—"
	var speed="%d / %d ms"%[s.mean,s.best] if s.good else "—"
	var rows=[
		[loc("Mâini câștigate","Hands won"),"%d / %d"%[s.taken,s.hands]],
		[loc("Palme corecte","Valid slaps"),"%d / %d   ·   %s"%[s.good,s.slaps,accuracy]],
		[loc("Reacție medie / record","Mean / best reaction"),speed],
		[loc("Cești   ·   tu / rival","Cups   ·   you / rival"),"%d   /   %d"%s.cups],
		[loc("Tarot   ·   tu / rival","Tarot   ·   you / rival"),"%d   /   %d"%s.spells]]
	for i in rows.size():
		var y=95+i*28
		draw_line(Vector2(24,y-19),Vector2(322,y-19),Color("ab67376b"),1.)
		line(rows[i][0],26,y,169,16,NAVY,HORIZONTAL_ALIGNMENT_LEFT)
		line(rows[i][1],195,y,124,16,RED,HORIZONTAL_ALIGNMENT_RIGHT,true)
	for j in 2:
		var y=242+28*j
		var val=s.mine if not j else s.other
		var cap=s.cap if not j else s.limit
		line(loc("Tu","You") if not j else s.opponent,26,y,73,15,NAVY,HORIZONTAL_ALIGNMENT_LEFT)
		draw_rect(Rect2(101,y-10,134,8),Color("9554344c"))
		draw_rect(Rect2(101,y-10,134*clampf(float(val)/maxi(1,cap),0.,1.)*ease,8),NAVY if not j else RED)
		line("%d/%d"%[val,cap],236,y,84,15,NAVY,HORIZONTAL_ALIGNMENT_RIGHT)
	var summary=loc("Probă fără salvare","Practice only") if s.practice else loc("Net   %+d lei    ◆    +%d XP","Net   %+d lei    ◆    +%d XP")%[s.net,s.xp]
	box(Rect2(21,287,304,40),Color("782017"),Color("be7631"))
	line(summary,26,313,294,17,CREAM,HORIZONTAL_ALIGNMENT_CENTER,true)
	if not s.practice:
		var b=s.bank
		line(loc("Duel %+d   ·   Provocări %+d   ·   Contract %+d","Duel %+d   ·   Challenges %+d   ·   Job %+d")%[b.duel,b.hands,b.contract],16,349,314,15,NAVY)
		line(loc("Miză %+d   ·   Alte venituri %+d","Stake %+d   ·   Other earnings %+d")%[b.bet,b.other],16,372,314,15,NAVY)
		var details=loc("Oferte −%d   ·   Alte plăți −%d","Offers −%d   ·   Other costs −%d")%[b.offers,b.paid-b.offers]
		if b.refund:details=loc("Plăți returnate   %d lei","Costs refunded   %d lei")%b.refund
		line(details,16,395,314,15,RED)
		draw_line(Vector2(24,408),Vector2(322,408),Color("ab67376b"),1.)
	line(tip(),18,rect.end.y-33,310,15,NAVY)

func banner():
	var u=clampf(age/.34,0.,1.)
	var k=1. if h.motion!=0 else 1.-pow(1.-u,3.)
	var unlock=ribbon.unlock
	var x=39.
	var y=77. if showing else 105.
	if h.game_view and not showing:
		x=(size.x-386.)*.5
	var departure=0. if h.motion!=0 else smoothstep(life()-.3,life(),age)
	draw_set_transform(Vector2(x-455.*departure,y-160.*(1-k)))
	box(Rect2(0,0,386,76),Color("341515f9") if unlock else Color("101e2bf7"),GOLD,12)
	var p=Vector2(43,38)
	if unlock:
		# Stamp the seal, then send a ring of gold leaf out from its edge.
		var pulse=0. if h.motion!=0 else sin(PI*smoothstep(.22,.96,age))
		for i in 24:
			var axis=Vector2.RIGHT.rotated(TAU*i/24.)
			var edge=35.+(3. if i%2==0 else 0.)+pulse*14.
			draw_line(p+axis*27.,p+axis*edge,Color(GOLD,.61+.39*pulse),1.6,true)
		draw_circle(p,31.+pulse*3.,GOLD)
	draw_circle(p,30.,Color("812015") if unlock else NAVY)
	draw_arc(p,29.,0.,TAU,48,GOLD,2.,true)
	line("IV" if unlock else str(ribbon.level),16,47,54,24,CREAM,HORIZONTAL_ALIGNMENT_CENTER,true)
	if h.motion==0:
		for i in 12:
			var a=Vector2.RIGHT.rotated(i*TAU/12.+age*.34)
			crest(p+a*(32.+7.*k),2.6+1.6*sin(i+age*5.),GOLD)
		if unlock:
			var sweep=smoothstep(.28,1.35,age)
			draw_arc(p,25.,-PI*.5,-PI*.5+TAU*sweep,56,Color(GOLD,.75),1.25,true)
	line(loc("Nivelul %d","Level %d")%ribbon.level,83,32,280,24,CREAM,HORIZONTAL_ALIGNMENT_CENTER,true)
	var sub=loc("Rangul IV s-a deschis la ladă","Rank IV unlocked at the chest") if unlock else loc("Nivel nou la han","New level at the inn")
	if not unlock and ribbon.level<h.Book.EVOLUTION_LEVEL:sub=loc("Rangul IV se deschide la nivelul 5","Rank IV unlocks at level 5")
	line(sub,82,57,281,16,GOLD)

func _draw():
	ledger()
	if showing:report()
	if not ribbon.is_empty() and age>0. and h.mode in ["dialog","walk","ritual"]:banner()
	draw_set_transform(Vector2.ZERO)
