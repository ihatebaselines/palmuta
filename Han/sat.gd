extends "res://Han/peisaj.gd"

# The old cottages between the inn and Matei are already in Sala/Hanul/Case.
# Fill the empty parcels along the bus route, keeping the path to the inn open.
func build():
	name="GilauIarna"
	detailed=true
	rng.seed=6139
	for lot in [[7.,72.3,8.2],[18.,74.8,8.9],[29.,78.2,8.4],[40.,77.,9.1],[51.,72.7,8.2],[62.,76.9,8.6],[74.,79.6,8.1],[86.,75.,8.6]]:
		cottage(Vector3(lot[0],-.1,lot[1]),PI,lot[2],4.6)
	cottage(Vector3(9.78,-.11,54.64),0.,6.72,3.68)
	lantern(Vector3(5.1,0.,55.32),-1.,true)
	lantern(Vector3(-10.9,0.,55.32),-1.,true)
	for i in 9:
		var x=2.+10.5*i
		var z=63.+3.3*(1.-cos(maxf(0.,x-14.)*.166))
		tree(Vector3(x,-.1,z+6.1),randf_between(4.5,7.5))
		if i<5:lantern(Vector3(x+1.6,0,z+5.73),-1.,true)
	for side in [-1,1]:
		for j in 3:
			if side==1 and j==2:continue
			var p=Vector3(side*(4.62+j*3.13),0.,56.82)
			for y in [.31,.76]:
				piece("timber",p+Vector3.UP*y,Vector3(3.12,.098,.1),"824e2e")
			for k in 14:
				var post=p+Vector3((k-6.5)*.223,.46+.025*cos(k),.09)
				piece("timber",post,Vector3(.158,1.02,.08),"a8744c")
				piece("solid",post+Vector3.UP*.52,Vector3(.17,.04,.11),"cbd8e6")
	flush()

func cottage(p,yaw,width,depth):
	var front=Transform3D(Basis(Vector3.UP,yaw),p)
	facade=front
	var eaves=randf_between(2.98,3.36)
	var plaster=["ead8bd","d7e5df","e7c7a2","c2d6dc"][rng.randi_range(0,3)]
	var trim=["874b32","477478","5c758e","79432b"][rng.randi_range(0,3)]
	var wood="a2623a"
	var chalk="eae2d4"
	piece("limestone",Vector3(0,.24,.63-depth*.5),Vector3(width+.22,.54,depth+1.38),"ab9078")
	piece("stucco",Vector3(0,.5*(eaves+.41),-depth*.5),Vector3(width,eaves-.41,depth),plaster)
	for y in [.57,eaves-.18,eaves-.33]:
		piece("solid",Vector3(0,y,-depth*.5),Vector3(width+.09,.096,depth+.12),trim)
	piece("timber",Vector3(0,.5,.68),Vector3(width+.32,.14,1.46),wood)
	for i in 3:
		piece("limestone",Vector3(0,.078+.16*i,1.96-.23*i),Vector3(1.47,.176,.35),"b39980")
	for x in [-.54,.54]:
		piece("timber",Vector3(x,1.56,.092),Vector3(.13,2.1,.16),wood)
	for k in 8:piece("timber",Vector3((k-3.5)*.116,1.55,.064),Vector3(.11,1.98,.081),"69402b")
	piece("solid",Vector3(.33,1.46,.17),Vector3(.15,.062,.1),"dca652")
	piece("timber",Vector3(0,2.61,.12),Vector3(1.26,.15,.22),wood)
	# Snow on a shingled gable spans the full depth of the veranda.
	var run=(depth+2.05)*.5
	var mid=-depth+run-.28
	var pitch=randf_between(.58,.725)
	var rise=run*tan(pitch)
	for s in [-1,1]:
		var roof=Vector3(0,eaves+rise*.5,mid+run*.5*s)
		var rot=Basis(Vector3.RIGHT,s*pitch)
		piece("slate",roof,Vector3(width+.85,.19,run/cos(pitch)+.12),"603d33",rot)
		piece("solid",roof+Vector3.UP*.19,Vector3(width+.91,.15,run/cos(pitch)+.16),"e3e7ed",rot)
		for j in 19:
			var dist=run*2.*(1.-(j+.5)/19.)
			piece("timber",Vector3(s*(width*.5-.056),eaves+rise*(j+.5)/19.,mid),Vector3(.125,rise/19.+.004,dist),"986340")
		# Six carved porch posts, knee braces and a railing on each side.
		for k in 3:
			var x=s*lerpf(.88,width*.5-.13,k*.5)
			piece("timber",Vector3(x,(eaves+.43)*.5,1.27),Vector3(.143,eaves-.43,.143),wood)
			for y in [.69,1.24,eaves-.7,eaves-.26]:
				piece("timber",Vector3(x,y,1.27),Vector3(.22,.14,.22),"bf8654")
			for dir in [-1,1]:
				if k==2 and dir==s:continue
				beam(Vector3(x,eaves-.58,1.27),Vector3(x+dir*.47,eaves-.11,1.27),.091,wood,"timber")
		var span=width*.5-.98
		piece("timber",Vector3(s*(span*.5+.88),1.22,1.27),Vector3(span,.105,.174),wood)
		for k in 13:
			piece("timber",Vector3(s*(.87+(k+.5)*span/13.),.85,1.27),Vector3(.114,.68,.08),"b17a50")
		window_at(Vector3(s*width*.273,1.73,.11),trim,true)
		facade=front.translated_local(Vector3(s*width*.5,0,-depth*.5)).rotated_local(Vector3.UP,s*PI*.5)
		window_at(Vector3(0,1.67,.11),trim,rng.randf()>.42)
		facade=front
	piece("timber",Vector3(0,eaves-.12,1.27),Vector3(width+.66,.23,.26),wood)
	piece("solid",Vector3(0,eaves-.12,1.41),Vector3(width+.58,.038,.042),chalk)
	for i in 20:
		var x=(i-9.5)*width*.05
		piece("snow",Vector3(x,eaves+.14,1.71),Vector3(.72,randf_between(.12,.26),.31),"dee4eb")
	var chimney=Vector3(width*.267,eaves+rise-.48,mid-.62)
	piece("limestone",chimney,Vector3(.61,2.27,.64),"a37764")
	piece("solid",chimney+Vector3.UP*1.14,Vector3(.75,.134,.76),"efefeb")
	var lamp=Vector3(.88,2.08,1.49)
	piece("lit",lamp,Vector3(.17,.29,.17),"ffca72")
	for dy in [-.16,.16]:piece("solid",lamp+Vector3.UP*dy,Vector3(.22,.05,.22),"412f23")
	halo(lamp+Vector3.BACK*.13,2.45,"ffac4f")
	var glow=OmniLight3D.new()
	add_child(glow)
	glow.position=front*(lamp+Vector3(.16,.06,.22))
	glow.light_color=Color("ffb25e")
	glow.light_energy=2.
	glow.omni_range=3.25
	facade=Transform3D.IDENTITY

func window_at(p,trim,on):
	piece("timber",p,Vector3(1.38,1.58,.18),trim)
	piece("lit" if on else "glass",p+Vector3.BACK*.13,Vector3(1.16,1.32,.08),"ffb967" if on else "2c3545")
	piece("timber",p+Vector3.BACK*.2,Vector3(.074,1.43,.07),"744730")
	for s in [-1,1]:
		piece("timber",p+Vector3(0,s*.225,.2),Vector3(1.19,.065,.07),"754730")
		piece("solid",p+Vector3(s*.864,0,.048),Vector3(.323,1.51,.06),trim)
	piece("solid",p+Vector3(0,-.8,.18),Vector3(1.6,.083,.32),"dbe0e6")

func lantern(p,side,lit):
	var tip=p+Vector3(0,5.63,1.52*side)
	beam(p-Vector3.UP*.2,p+Vector3.UP*5.7,.135,"353945")
	beam(p+Vector3.UP*5.5,tip,.095,"48414a")
	beam(p+Vector3.UP*4.86,tip-Vector3.BACK*.38*side,.063,"393941")
	piece("solid",tip,Vector3(.4,.18,.81),"323744")
	var bulb=tip-Vector3.UP*.112
	piece("lit",bulb,Vector3(.34,.07,.68),"ffde9a")
	halo(bulb-Vector3.UP*.13,4.1,"ffa149")
	if lit:
		var lamp=OmniLight3D.new()
		add_child(lamp)
		lamp.position=bulb-Vector3.UP*.43
		lamp.light_color=Color("ffbb79")
		lamp.light_energy=3.55
		lamp.omni_range=10.4
