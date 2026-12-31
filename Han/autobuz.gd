extends Node3D
# Tangent of the road built in Atelier/Bolta/Teaser/statie.gd.
func drive(distance:float,opening:float,time:float,motion:float):
	var x=3.68*scale.z+distance
	var bend=maxf(0.,x-14.)*.166
	var rate=1.-smoothstep(10.2,14.3,time)
	var roll=motion*rate*(.003*sin(time*4.)+.026*cos(bend)*smoothstep(0.,.6,bend))
	position=Vector3(x,.026+rate*.007*sin(time*9.5)*motion,63.+3.3*(1.-cos(bend)))
	rotation=Vector3(-.008*motion*rate,atan2(1.,.5478*sin(bend)),roll)
	# Compensate for body length before spinning the hub, keeping the tire round.
	var spinning=Basis.from_scale(Vector3(1.,1.,1./scale.z))*Basis(Vector3.RIGHT,distance/.484)
	for i in 4:get_node("Roata%d"%i).basis=spinning
	for i in 2:
		var leaf=get_node("Usa%d"%i)
		leaf.position.z=-3.68+(2*i-1)*(.343+.688*opening)
		leaf.position.x=1.192-.246*smoothstep(0.,.35,opening)
