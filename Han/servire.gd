extends RefCounted
# Mouth path of each flask: wrist tilt, clearance, reach, roll, flow pulses, stream radius.
# The same transform drives the grip, cork, meniscus and the first segment of the jet.
const PATHS=[
	[1.99,.186,.033,.08,2,1.08], [2.12,.191,.051,-.19,3,.94],
	[1.89,.224,.036,.16,1,.87], [2.06,.185,.042,-.08,2,1.02],
	[2.17,.218,.048,.22,2,.95], [2.22,.213,.043,-.19,3,1.06],
	[2.11,.206,.063,.17,2,1.13], [1.84,.249,.018,-.09,1,.78],
	[1.92,.231,.021,.12,2,.81], [2.19,.171,.035,-.12,3,1.25],
	[1.96,.21,.046,.16,1,.91], [1.92,.22,.034,-.14,1,.85],
	[1.94,.229,.038,.12,2,.88], [2.02,.216,.04,-.18,1,.89],
	[2.08,.194,.051,.14,3,1.02], [1.93,.245,.023,-.15,1,.74],
	[2.03,.22,.025,.11,3,1.12], [1.97,.231,.046,-.2,2,.93],
	[2.26,.162,.042,.09,3,1.24], [1.85,.233,.018,-.1,2,.79],
	[2.08,.221,.035,.23,3,.98], [2.01,.22,.047,-.14,2,.9],
	[1.82,.262,.015,.07,1,.71], [2.06,.188,.05,-.16,2,1.08],
	[2.19,.181,.056,.22,3,1.17], [2.,.218,.045,-.2,2,.96],
	[1.88,.248,.021,.11,1,.78], [2.13,.205,.046,.34,3,.94],
	[2.25,.17,.052,-.23,3,1.22], [2.02,.195,.02,.1,2,.92],
	[2.15,.188,.063,-.17,2,1.13]]
var radius=1.
var coins=[]
var counted=0

func tip(bar,id,u):
	var shape=PATHS[id]
	var mesh=bar.bottle.mesh.get_aabb().size
	var wide=clampf(mesh.x/mesh.y-.35,.0,.85)
	var w=smoothstep(.0,.175+.087*wide,u)*(1.-smoothstep(.735+.058*wide,1.,u))
	var flow=smoothstep(.65,1.,w)
	var pulse=sin(TAU*u*shape[4])*(1. if bar.selection.size()==1 else .36)
	var roll=shape[3]*sin(PI*u)
	var arc=Vector3(lerpf(.212,shape[2],w),lerpf(.208,shape[1],w),-.042)
	arc+=Vector3(.007*flow*pulse,.043*sin(PI*w)+.009*flow*pulse,.115*roll)
	bar.bottle.rotation=Vector3(roll*.31,roll,w*shape[0]+flow*pulse*.074)
	radius=shape[5]*(1.+.17*pulse)*(.5+.5*flow)
	return [bar.CUP+arc,w]

func start(bar):
	for item in coins:item.queue_free()
	coins.clear()
	counted=0
	if not bar.detailed:return
	for i in bar.paid:
		var chip=bar.h.gestures.props.coin()
		chip.scale=Vector3.ONE*.51
		bar.service.add_child(chip)
		chip.hide()
		coins.append(chip)

func count(bar):
	if coins.is_empty() or counted>coins.size():return
	var n=coins.size()
	var current=0
	var slide=smoothstep(1.13,1.48,bar.moment)
	for i in n:
		var u=clampf((bar.moment-.15-.63*i/maxi(1,n-1))/.29,0.,1.)
		var coin=coins[i]
		coin.visible=u>0. and slide<1.
		if u==0.:continue
		if u==1.:current+=1
		var col=floori(i/5.)
		var dest=Vector3(bar.CUP.x-.137-.05*col,1.143+.006*(i%5),bar.CUP.z+.111)
		var src=Vector3(bar.CUP.x-.31,1.191,bar.CUP.z+.43)
		coin.position=src.lerp(dest,1.-pow(1.-u,2.))+Vector3(.045*slide,.33*u*(1.-u),-.265*slide)
		coin.rotation=Vector3(TAU*smoothstep(0.,.97,u),i*.84,.24*sin(PI*u))
	if current>counted:
		counted=current
		bar.h.cue("Jetoane",-17.,1.05+current*.038)
	if slide==1.:counted=n+1
