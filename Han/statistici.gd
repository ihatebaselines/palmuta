extends RefCounted

# Whole millilitres and microseconds. Never average averages, even across Ian runs.
const EMPTY={
	"slaps":0,"valid":0,"reaction_us":0,"best_us":0,"spent":0,
	"cups":0,"shots":0,"beers":0,"water_ml":0,"water":0,
}
const CUP_ML=100
const SHOT_ML=50
const BEER_ML=500
const GLASS_ML=250
const CARAFE_ML=500

static func restore(data):
	var saved=data.totals
	data.totals=EMPTY.duplicate()
	for k in EMPTY:
		var n=saved.get(k,0)
		if n is int and n>=0:data.totals[k]=n
	data.totals.valid=mini(data.totals.slaps,data.totals.valid)

static func strike(s,legal,seconds):
	s.slaps+=1
	if not legal:return
	var us=maxi(0,roundi(seconds*1000000.))
	s.valid+=1
	s.reaction_us+=us
	if s.valid==1 or us<s.best_us:s.best_us=us

static func water(s,ml):
	s.water+=1
	s.water_ml+=ml

static func volume(s):
	return s.cups*CUP_ML+s.shots*SHOT_ML+s.beers*BEER_ML+s.water_ml

static func mean_ms(s):
	if s.valid==0:return "—"
	return "%d ms"%roundi(float(s.reaction_us)/(s.valid*1000.))
