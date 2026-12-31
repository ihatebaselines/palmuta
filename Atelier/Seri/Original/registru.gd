extends RefCounted
# Prices in lei. Bottle IDs are also tarot IDs.
const R = preload("res://Han/reguli.gd")
const SLOTS = [20, 35, 55, 80]
const NAMES = ["I", "II", "III"]

static func slot_price(d):
	return SLOTS[d.slots-2] if d.slots<6 else 0

static func sin_rank(d,i):
	return clampi(d.sin_levels.get(i,1),1,3) if i in d.sins else 0

static func card_rank(d,i):
	return clampi(d.card_levels.get(i,1),1,3)

static func card_price(d,i):
	return [16,34,0][card_rank(d,i)-1]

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

static func penalty(i,r):
	match i:
		0:return 20-4*(r-1)
		19:return 25-4*(r-1)
		3:return 9-r
		7,17:return 0 if r==1 else 2
		16,20:return 7-r
	return 0

static func card_description(i,r):
	var desc=base_description(i,r)
	if i not in [0,19] and penalty(i,r)>0:desc+=" Dacă scazi, pierzi %d din limită până pierzi seria."%penalty(i,r)
	return desc

static func base_description(i,r):
	var p=r-1
	if p==0:return R.DESCS[i]
	match i:
		0,19:
			var amount=20 if i==0 else 25
			return "Scazi %d din alcoolemie și %d din limită până pierzi seria."%[amount,amount-4*p]
		1:return "Vezi ținta, o ceașcă identică sau −2 la țintă dacă e unică și încă %d la întâmplare."%p
		2:return "Descoperi ținta și încă %d cești la întâmplare."%p
		3:return "Scazi %d din alcoolemie."%(12+p*4)
		4:return "Spargi o ceașcă. Primești %d lei pe cioburi."%(3*p)
		5:return "Rivalul ia ceașca aleasă, cu +%d în plus. Trebuie să câștigi palma."%(p*2)
		6:return "Adaugi %d în ceașca aleasă, chiar și în apă."%(9+p*3)
		7:return "Protejezi o ceașcă și scazi %d din alcoolemie."%(p*3)
		8:return "Amesteci ceștile și vezi %d dintre ele."%p
		9:return "+%d la alcoolemia rivalului după ce bea."%(7+3*p)
		10:return "Află valoarea exactă. Ai %d%% șanse să vezi și o a doua ceașcă."%(p*15)
		11:return "Scut de %d puncte pentru ceașca ta."%(8+p*3)
		12:return "Împarți tăria ceștii alese la %d. Apa rămâne apă."%(2+p)
		13:return "Rivalul bea două cești. Tu blochezi %d puncte dacă trece atacul."%(4*p)
		14:return "Descoperi cele mai tari %d cești rămase."%r
		15:return "Vezi toate ceștile. Costă %d lei."%(6-3*p)
		16:return "Împarți diferența și mai dai rivalului până la %d puncte."%(p*3)
		17:return "Blochezi atacul și tarotul la următoarea palmă pierdută în duel. Scazi %d din alcoolemie."%(p*2)
		18:return "Primești %d lei din bacșișul de ieri."%(4+3*p)
		21:return "Scut de %d puncte. Rivalul primește +%d după ce bea."%[5+2*p,4+p]
		20:return "Rivalul preia până la %d din punctele tale."%(12+p*3)
	return R.DESCS[i]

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