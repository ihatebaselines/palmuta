extends RefCounted
# Perception drifts with time. The visible match score never decays here.
var level=0.
var baseline=1600
var sensitivity=1.1
# For Pălmuța the two values are onset (% of the rival's limit) and
# maximum impairment. Chess retains the original dose curve.
var curve=Vector2.ZERO
func reset(dose=0.,elo=1600,alpha=1.1,profile=Vector2.ZERO):
	level=maxf(0.,dose)
	baseline=elo
	sensitivity=alpha
	curve=profile

func sip(dose):
	level=maxf(0.,level+dose)

func tick(dt,rate=.00125):
	if level>0.:level*=exp(-rate*dt)

func intensity():
	if level<=0:return 0.
	if curve.y>0.:return curve.y*smoothstep(curve.x,100.,level)
	return 1./(1.+exp(-.09*(level-50.)))

func rating():
	return roundi(baseline*exp(-sensitivity*intensity()**2))

func depth(maximum):
	return maxi(1,floori(maximum*pow(1.-intensity(),.86)+.45))

func miss():
	return .49*intensity()**2
