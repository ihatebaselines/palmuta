extends RefCounted
# Perception drifts with time. The visible match score never decays here.
var level=0.
var total_loss=0.
var baseline=1600
var sensitivity=1.1
func reset(dose=0.,elo=1600,alpha=1.1):
	level=maxf(0.,dose)
	total_loss=0.
	baseline=elo
	sensitivity=alpha

func sip(dose):
	level=maxf(0.,level+dose)

func tick(dt,rate=.00125):
	var old=rating()
	level*=exp(-rate*dt)
	total_loss+=dt*(baseline-.5*(old+rating()))

func intensity():
	if level<=0:return 0.
	return 1./(1.+exp(-.09*(level-50.)))

func rating():
	return roundi(baseline*exp(-sensitivity*intensity()**2))

func depth(maximum):
	return maxi(1,floori(maximum*pow(1.-intensity(),.86)+.45))

func miss():
	return .49*intensity()**2