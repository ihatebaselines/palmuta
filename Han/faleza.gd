extends RefCounted
# Optional landmarks for the view across the water. Geometry is compiled into
# the same material batches as the rest of the city, with no per-window nodes.
var city

func build(scene):
	city = scene
	for x in [-19.,45.,55.]:
		mansard(x,-53.6,10. if x<0. else 9.)
	hall()
	courtyard()
	glass_houses()
	quay_steps()
	willow()
	city=null

func box(p,x,y,z,c,group="solid",basis=Basis.IDENTITY):
	city.piece(group,p,Vector3(x,y,z),c,basis)

func window(p,w,h,on):
	box(p,w+.32,h+.27,.22,"e3d1ba")
	box(p+Vector3.BACK*.14,w,h,.14,"ffcc86" if on else "302739","lit" if on else "solid")
	box(p+Vector3.BACK*.24,.078,h,.07,"624c46")
	box(p+Vector3(0,h*.24,.24),w,.085,.07,"704f41")
	box(p+Vector3(0,-h*.5-.18,.1),w+.64,.156,.53,"e8dfd8")

func mansard(x,z,width):
	var p=Vector3(x,3.55,z)
	var h=8.91 if x<0 else 7.61
	box(p+Vector3(0,h*.5,-4.),width,h,8.,"d9bb97" if x<0 else "ecdbc1","stucco")
	var crown=p+Vector3.UP*h
	for i in 3:
		box(crown+Vector3(0,-.17*i,.1),width+.54-.13*i,.16,1.-.17*i,"e9ddd3" if i%2==0 else "7a6350")
	for s in [-1,1]:
		var edge=p+Vector3(s*(width*.5-.23),.24,.15)
		for j in 17:
			box(edge+Vector3.UP*j*(h-.93)/17.,.49+.15*(j%2),.34,.27,"d0b998")
		var roof=crown+Vector3(0,1.51,-4.+3.29*s)
		box(roof,width+.28,.34,3.52,"394154","slate",Basis(Vector3.RIGHT,1.124*s))
		box(crown+Vector3(0,3.35,-4.+1.3*s),width+.31,.39,2.77,"d6d5e0","solid",Basis(Vector3.RIGHT,.29*s))
		box(crown+Vector3(3.14*s,3.06,-3.),.67,2.48,.61,"833f35")
		box(crown+Vector3(3.14*s,4.35,-3.),.81,.18,.81,"dddadf")
	for j in 3:
		var row=p+Vector3(0,(h-.44)*(j+.5)/3.,.15)
		for i in 3:window(row+Vector3((i-1)*width*.28,0,0),1.25,1.75,city.rng.randf()>.45)
	for j in 3:
		var g=crown+Vector3((j-1)*width*.28,1.29,-.29)
		box(g,1.47,1.75,1.77,"856750")
		window(g+Vector3.BACK*.92,.84,1.13,j==0)
		for s in [-1,1]:
			box(g+Vector3(s*.43,1.07,0),1.12,.17,2.15,"e6dbe2","solid",Basis(Vector3.BACK,-s*.54))

func arch(p,r,peak,colour):
	# A pair of circular segments for the lancets, semicircles for the portico.
	for side in [-1,1]:
		var a=p+Vector3.RIGHT*r*side
		for i in range(1,10):
			var angle=float(i)/9.*(PI/3. if peak else PI/2.)
			var x=(2.*cos(angle)-1.) if peak else cos(angle)
			var b=p+r*Vector3(x*side,(2. if peak else 1.)*sin(angle),0)
			city.beam(a,b,.17 if peak else .22,colour)
			a=b

func hall():
	var p=Vector3(-9.01,3.57,-56.81)
	box(p+Vector3(0,6.6,-4.5),12.8,13.2,9.,"cfb293","stucco")
	for s in [-1,1]:
		var tip=p+Vector3(0,20.,0)
		box(p+Vector3(3.41*s,16.56,-4.),9.95,.28,10.6,"e5d6e0","solid",Basis(Vector3.BACK,-s*.797))
		city.beam(tip+Vector3.BACK*1.35,p+Vector3(7.*s,13.,1.35),.47,"e9d8bd")
	for j in 22:box(p+Vector3(0,13.23+j*.305,-.92),13.1-j*.59,.33,1.82,"ccae91","stucco")
	for i in 3:
		var pt=p+Vector3((i-1)*3.76,9.18,.24)
		box(pt-Vector3.UP*2.21,2.18,7.77,.16,"241e30")
		arch(pt,1.16,true,"fed7a2")
		for x in [-1.16,-.37,.37,1.16]:
			city.beam(pt+Vector3.RIGHT*x,pt+Vector3(x,-6.29,0),.11,"ffd390")
		for x in [-.79,0.,.79]:
			box(pt+Vector3(x,-2.61,.045),.52,5.04,.13,"ffac54","lit")
	for i in 4:
		var b=p+Vector3((i-1.5)*3.77,0,.4)
		box(b+Vector3.UP*5.91,.54,11.82,1.08,"caac98")
		box(b+Vector3.UP*12.01,.76,.35,1.43,"f3ddc2")
	for j in 24:
		var a=Vector3(cos(j*TAU/24.),sin(j*TAU/24.),0)
		var b=Vector3(cos((j+1)*TAU/24.),sin((j+1)*TAU/24.),0)
		city.beam(p+Vector3(0,15.14,.29)+a*1.49,p+Vector3(0,15.14,.29)+b*1.49,.175,"f8d3af")
		if j%2==1:continue
		city.beam(p+Vector3(0,15.14,.29),p+Vector3(0,15.14,.29)+a*1.36,.196,"f9ba76","lit")

func courtyard():
	var p=Vector3(23.,3.55,-51.)
	# Open court, recessed upper facade and a covered walk on the waterfront.
	for side in [-1,1]:
		box(p+Vector3(6.7*side,2.34,-5.75),2.7,4.68,11.5,"ba9b85","stucco")
		box(p+Vector3(6.7*side,4.91,-5.75),2.98,.46,11.7,"eee4e1")
		window(p+Vector3(6.7*side,2.48,.24),1.26,2.,true)
	box(p+Vector3(0,4.37,-11.),16.09,8.75,4.5,"b7785e","stucco")
	for i in 6:
		for j in 2:window(p+Vector3((i-2.5)*2.5,2.22+4.16*j,-8.65),1.19,2.17,(i+j)%3!=0)
	box(p+Vector3(0,9.,-10.8),16.7,.55,5.2,"eadcd6")
	for i in 5:
		var b=p+Vector3((i-2)*2.74,2.66,0)
		arch(b,1.37,false,"efd8c2")
		for s in [-1,1]:
			if i>0 and s==-1:continue
			box(b+Vector3(s*1.37,-1.34,0),.29,2.68,.37,"dbb99b")
			box(b+Vector3(s*1.37,-.13,0),.48,.37,.56,"edd2b5")
		# Behind the arch, the opening gives a glimpse of a pool of light.
		box(b+Vector3(0,.01,-1.21),.24,.47,.23,"ffbc63","lit")
		city.halo(b+Vector3(0,.01,-1.06),2.28,"ff8821")
	box(p+Vector3(0,4.31,-.85),16.1,.65,2.75,"9c644a")
	box(p+Vector3(0,4.68,-.85),16.26,.17,2.95,"f6ebdf")

func glass_houses():
	# Cantilevered volumes, winter garden and an elevated enclosed passage.
	for side in [-1,1]:
		var c=Vector3(84.+side*14.,3.63,-69.)
		for floor_id in (5 if side<0 else 7):
			var base=c+Vector3(.68*floor_id,3.08*floor_id,0)
			var yaw=Basis(Vector3.UP,side*(.35 if floor_id%2==1 else .043))
			var width=18.-1.4*floor_id
			box(base,width+.7,.43,13.4,"ebdfd9","solid",yaw)
			box(base+Vector3.UP*1.59,width,2.87,13.,"475367","glass",yaw)
			for i in 12:
				var p=base+yaw*Vector3(width*(i/11.-.5),1.59,6.56)
				box(p,.116,2.85,.22,"ba9f95","solid",yaw)
				if i<11 and city.rng.randf()>.56:
					box(p+yaw*Vector3(width/22.,.0,.026),width/11.-.17,2.62,.12,"f4bb7d","lit",yaw)
			for j in 9:
				var p=base+yaw*Vector3(-width*.5-.07,1.56,6.42-1.6*j)
				box(p,.22,2.9,.096,"ae9284","solid",yaw)
				if j<8 and (j+floor_id*3)%5==0:
					box(p+yaw*Vector3(-.035,0,-.78),.078,2.61,1.43,"f3b982","lit",yaw)
			city.beam(base+yaw*Vector3(-.5*width,.12,6.72),base+yaw*Vector3(width*.5,3.,6.72),.16,"d9d4db")
			if floor_id==(4 if side<0 else 6):
				box(base+Vector3.UP*3.1,width+.7,.38,13.43,"e8e1de","solid",yaw)
				for k in 21:
					var v=base+Vector3(city.randf_between(-4.,4.),3.61,city.randf_between(-4.,4.))
					city.piece("bush",v,Vector3(1.63,city.randf_between(.8,2.67),1.47),"354a3c")
					if k%3==0:city.tree(v,3.35)
	for y in [10.08,13.13]:
		box(Vector3(84.,y,-66.),19.,.46,4.7,"cec3c9")
	for i in 12:
		var x=74.6+i*1.55
		city.beam(Vector3(x,10.,-63.6),Vector3(x+1.55,13.,-63.6),.17,"ccc7d6")
		box(Vector3(x+.76,11.6,-64.1),1.47,2.76,.17,"fec486" if i%3==0 else "444462","lit")

func quay_steps():
	for i in 17:
		var p=Vector3(17.,3.51-i*.194,-42.21+i*.347)
		box(p-Vector3.UP*1.98,8.92,4.,.368,"9c9697","limestone")
		box(p,8.98,.072,.375,"dfd3de")
	for x in [12.51,21.49]:
		for i in 5:
			var p=Vector3(x,3.55-i*.77,-42.19+i*1.388)
			box(p+Vector3.UP*.43,.08,.91,.08,"312d36")
			box(p+Vector3.UP*.98,.113,.14,.12,"ffd68f","lit")
			city.halo(p+Vector3(0,1.,.12),1.63,"ff8d35")
		city.beam(Vector3(x,4.47,-42.19),Vector3(x,1.33,-36.64),.082,"292632")

func willow():
	# Separate, swaying cutout fronds. Keep the centre open for the skyline.
	for j in 44:
		var left=j<23
		var p=Vector3(city.randf_between(-3.79,-2.38) if left else city.randf_between(8.7,10.6),city.randf_between(3.83,6.04),city.randf_between(-7.18,-5.94))
		if left:p.x-=.33
		var size=Vector3(city.randf_between(.17,.35),city.randf_between(1.63,3.14),1.)
		var tilt=Basis(Vector3.BACK,city.randf_between(-.31,.31))
		city.piece("frond",p,size,"ffffff",tilt)
