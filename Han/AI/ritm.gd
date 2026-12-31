extends RefCounted
# Seconds, shared with the seeded campaign benchmark. Diminishing returns
# apply to the sum, so buying the page first gives no ordering advantage.
const SATURATION=[0.,.20,.085]
const SHIFT=[0.,.02,.065]
const PALM=[5,4,3]
const FLOOR=[.455,.365,.251]
static func help(mode,raw):
	var scale=SATURATION[mode]
	return scale*raw/(scale+raw) if scale>0. else raw
static func window(mode,seat,delay,raw,fast,heat):
	var low=.29 if mode==2 else .39
	var limit=.425 if mode==0 and seat==3 else FLOOR[mode]
	var base=maxf(low,delay+SHIFT[mode]+help(mode,raw)-(.10 if fast else 0.))
	return maxf(limit,base-.086*heat*heat)
