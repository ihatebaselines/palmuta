extends RefCounted
# Prices in lei. Bottle IDs are also tarot IDs.
const R = preload("res://Han/reguli.gd")
const SLOTS = [20, 35, 55, 80]
const L=preload("res://Han/legende.gd")
const NAMES = ["I", "II", "III", "IV"]
const EVOLUTION_LEVEL=5
const XP_LEVEL=100
const XP_CARD=50
const XP_UPGRADE=25
const MAX_LEVEL=20

static func grant_xp(d,points):
	var total=clampi(d.get("xp",0),0,XP_LEVEL-1)+maxi(0,points)
	var gained=mini(MAX_LEVEL-d.level,floori(float(total)/XP_LEVEL))
	d.level+=gained
	d.xp=total%XP_LEVEL if d.level<MAX_LEVEL else 0
	# These levels are not wins. Preserve the separate +3 per Easy victory.
	d.bonus_levels+=gained
	return gained

static func win(d,main,extra,xp):
	d.wins+=1
	if main:
		d.streak+=1
		var before=d.level
		d.level=mini(MAX_LEVEL,d.level+1+extra)
		d.bonus_levels+=maxi(0,d.level-before-1)
	grant_xp(d,xp)

static func credit_legacy(d,clarity):
	# Only infer purchases from their saved ranks, never from total spending.
	var points=(d.slots-2)*XP_UPGRADE
	for i in R.ART.size():points+=(card_rank(d,i)-1)*XP_CARD
	for i in 10:points+=sin_rank(d,i)*XP_UPGRADE
	for k in 8:
		var rank=d.paintings.get(k,0)
		if rank is int:points+=clampi(rank,0,MAX_LEVEL*4)*XP_UPGRADE
	for k in clarity:
		if d.paintings.get(k,false):points+=XP_UPGRADE
	d.xp=0
	return grant_xp(d,points)
# In seat order. The main route goes 60, 76, 92, 112, 136, then 180 and 230.
const LIMITS = [92,76,60,136,180,230,112,100]

static func rival_limit(d,id):
	if id==7:
		# Mocan trains between visits. A rematch never cancels the player's +3.
		return LIMITS[id]+8*d.day+2*maxi(0,d.wins-d.streak)
	return LIMITS[id]

static func art_price(skill,rank):
	if rank<3:return [14,27,42][rank]
	return 42+6*(rank-2) if skill==0 else 0

static func slot_price(d):
	return SLOTS[d.slots-2] if d.slots<6 else 0

static func sin_rank(d,i):
	return clampi(d.sin_levels.get(i,1),1,3) if i in d.sins else 0

static func card_rank(d,i):
	return 4 if L.branch(d,i) in [1,2] else clampi(d.card_levels.get(i,1),1,3)

static func card_price(d,i):
	return [16,34,60,0][card_rank(d,i)-1]

static func can_evolve(d,i):
	return d.get("level",1)>=EVOLUTION_LEVEL and i in d.unlocked and card_rank(d,i)==3 and d.coins>=card_price(d,i)

# Campaign and F7 use the same gate and rank change. Only the campaign pays
# through the inn's wallet, which updates statistics and writes a save.
static func take_path(d,i,path):
	if path not in [1,2] or not can_evolve(d,i):return 0
	var price=card_price(d,i)
	d.paths[i]=path
	d.card_levels[i]=4
	return price

static func min_value(i,r):
	return maxi(0,R.MIN[i]-2*(r-1))

static func sin_power(i,r):
	if r<=0:return 0
	return [
		[12,18,24], [25,35,45], [1,2,3], [1,2,3], [6,8,10],
		[1,2,3], [180,240,300], [1,2,3], [1,2,3], [10,15,20]
	][i][r-1]

static func sin_text(i,r):
	return [
		"+%d lei pentru fiecare victorie.",
		"Reducere de %d%% la sticle și la schimbarea ofertei.",
		"+%d niveluri la victoria fără tarot.",
		"Vezi %d cești când câștigi palma. Apa are prioritate.",
		"+%d la alcoolemia rivalului când pierzi palma.",
		"Schimbi gratuit oferta de %d ori pe mână.",
		"+%d ms să prinzi palma.",
		"Vezi toată apa. Când bei apă, scazi încă %d.",
		"−%d din pragul minim de alcool la toate cărțile.",
		"+%d la limita ta în fiecare duel."
	][i]%sin_power(i,r)

static func healing(i,r,path=0):
	if path and i in [0,3,19]:return {0:[25,50],3:[22,35],19:[32,45]}[i][path-1]
	match i:
		0:return 20
		3:return 12+3*(r-1)
		19:return 25
	return 0

static func penalty(i,r,path=0):
	if path:return {0:[0,15],3:[0,6],16:[0,6],19:[3,8],20:[0,6]}.get(i,[0,0])[path-1]
	match i:
		0:return 8-2*(r-1)
		19:return 10-2*(r-1)
		3:return 5-r
		7,17:return 0 if r==1 else 2
		16,20:return 7-r
	return 0

# Translate the template before substituting the current upgrade values.
static func card_text(source:String)->String:
	return TranslationServer.translate(source)

static func card_description(i,r,path=0):
	if r==4:return L.detail(i,maxi(1,path))
	if i in [6,10] or i>=23:return L.special(i,r)
	var desc=base_description(i,r)
	if i not in [0,3,19] and penalty(i,r)>0:desc+=card_text(" Dacă scazi, limita scade cu %d până la finalul duelului.")%penalty(i,r)
	return desc

static func base_description(i,r):
	if i in [0,3,19]:
		return card_text("Scazi %d din alcoolemie. Limita scade cu %d până la finalul duelului.")%[healing(i,r),penalty(i,r)]
	var p=r-1
	if p==0:return card_text(R.DESCS[i])
	match i:
		1:return card_text("Vezi ținta, o ceașcă identică sau −2 la țintă dacă e unică și încă %d la întâmplare.")%p
		2:return card_text("Descoperi ținta și încă %d cești la întâmplare.")%p
		4:return card_text("Spargi o ceașcă. Primești %d lei pe cioburi.")%(3*p)
		5:return card_text("Rivalul ia ceașca aleasă, cu +%d în plus. Trebuie să câștigi palma.")%(p*2)

		7:return card_text("Protejezi o ceașcă și scazi %d din alcoolemie.")%(p*3)
		8:return card_text("Amesteci ceștile și vezi %d dintre ele.")%p
		9:return card_text("+%d la alcoolemia rivalului după ce bea.")%(7+3*p)

		11:return card_text("Scut de %d puncte pentru ceașca ta.")%(8+p*3)
		12:return card_text("Împarți tăria ceștii alese la %d. Apa rămâne apă.")%(2+p)
		13:return card_text("Rivalul bea două cești. Tu blochezi %d puncte dacă trece atacul.")%(4*p)
		14:return card_text("Descoperi cele mai tari %d cești rămase.")%r
		15:return card_text("Vezi toate ceștile. Costă %d lei.")%(6-3*p)
		16:return card_text("Împarți diferența și mai dai rivalului până la %d puncte.")%(p*3)
		17:return card_text("Blochezi atacul și tarotul la următoarea palmă pierdută în duel. Scazi %d din alcoolemie.")%(p*2)
		18:return card_text("Primești %d lei din bacșișul de ieri.")%(4+3*p)
		22:return card_text("Scazi %d puncte. Rivalul primește +%d după ce bea.")%[4+p,5+2*p]
		21:return card_text("Scut de %d puncte. Rivalul primește +%d după ce bea.")%[5+2*p,4+p]
		20:return card_text("Rivalul preia până la %d din punctele tale.")%(12+p*3)
	return card_text(R.DESCS[i])

static func prepare(d):
	d.slots=clampi(d.slots,2,6)
	d.sins=d.sins.filter(func(i):return i is int and i>=0 and i<10)
	d.unlocked=d.unlocked.filter(func(i):return i is int and i>=0 and i<R.ART.size())
	if d.drink not in d.unlocked:d.drink=0


# Special bottles are reliable. A basic can give a different starting card.
static func draw(id,basics,roll):
	if id not in basics or roll<.70:return id
	var other=basics.duplicate()
	other.erase(id)
	return other.pick_random()
