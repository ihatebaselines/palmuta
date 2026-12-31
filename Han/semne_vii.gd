extends MultiMeshInstance3D
# A single batch of enamel strokes for the apparition above the cups.
# Coordinates are within a handspan of the selected cup, -Y points up the glyph.
const O=Vector2.ZERO
const X=Vector2.RIGHT
const Y=Vector2.DOWN
const GOLD=Color("ffce66")
const PEARL=Color("ffffd9")
var pigment:Color
var used=0
var branch:int
var center:Vector3
var unit:float
var width:float
var stroke:Color
var time:float
var sample=false

func open(magic,layer):
	branch=magic.id*2+magic.path-1
	pigment=magic.tone
	layers=layer
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sample=layer==(1<<14)
	center=magic.points[magic.order.front()]
	# In the demonstration the far row projects behind the two help strips.
	# The medallion rises from the illustration instead, leaving all cups visible.
	if sample:center=Vector3(-.19,.027,.02)
	unit=magic.scale_unit
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.instance_count=192
	mm.visible_instance_count=0
	mm.mesh=BoxMesh.new()
	var ink=StandardMaterial3D.new()
	ink.vertex_color_use_as_albedo=true
	ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mm.mesh.material=ink
	multimesh=mm
	magic.add_child(self)
	var backing=MeshInstance3D.new()
	backing.mesh=PlaneMesh.new()
	backing.mesh.size=Vector2.ONE*3.12
	backing.layers=layer
	backing.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://Han/medalion_iv.gdshader")
	mat.set_shader_parameter("tint",pigment)
	backing.material_override=mat
	backing.position.y=-.052
	add_child(backing)

func line(a:Vector2,b:Vector2,w=1.):
	var d=b-a
	if d.length_squared()<.00001:return
	var half=(a+b)*.5
	var size=width*w
	var along=Basis(Vector3.UP,-d.angle())*Basis.from_scale(Vector3(d.length()+size*.42,size*.73,size))
	multimesh.set_instance_transform(used,Transform3D(along,Vector3(half.x,.014*(used%3),half.y)))
	multimesh.set_instance_color(used,stroke)
	used+=1

func path(list,w=1.,offset=O,turn=0.):
	for i in range(1,list.size()):
		line(offset+list[i-1].rotated(turn),offset+list[i].rotated(turn),w)

func ring(p,r,ry=1.,start=0.,span=TAU,n=14):
	var prev=p+Vector2.from_angle(start)*Vector2(r,r*ry)
	for i in range(1,n+1):
		var nxt=p+Vector2.from_angle(start+span*i/n)*Vector2(r,r*ry)
		line(prev,nxt)
		prev=nxt

func sun(p,s,n,rot):
	for i in n:
		var ray=Vector2.from_angle(rot+i*TAU/n)
		line(p+ray*s*.47,p+ray*s)

func coin(p,r):
	stroke=GOLD
	ring(p,r,1.,0.,TAU,10)
	stroke=PEARL
	line(p-Y*r*.47,p+Y*r*.47,1.3)

func shield(p,s):
	stroke=pigment
	path([Vector2(-.8,-.6)*s,-Y*s,Vector2(.8,-.6)*s,Vector2(.67,.35)*s,Y*s,Vector2(-.67,.35)*s,Vector2(-.8,-.6)*s],1.28,p)

func cup(p,s,turn=0.):
	stroke=pigment
	path([Vector2(-1,-.73)*s,Vector2(-.62,.65)*s,Vector2(.62,.65)*s,Vector2(1,-.73)*s,Vector2(-1,-.73)*s],1.,p,turn)
	stroke=PEARL
	line(p-X*s*.71,p+X*s*.71)

func gem(p,r,turn=0.):
	path([-X*r,-Y*r*1.4,X*r,Y*r*1.4,-X*r],1.2,p,turn)

func page(p,r,turn):
	stroke=GOLD
	path([Vector2(-.72,-1)*r,Vector2(.72,-1)*r,Vector2(.72,1)*r,Vector2(-.72,1)*r,Vector2(-.72,-1)*r],1.,p,turn)
	stroke=pigment
	gem(p,r*.41,turn)

func wave(p,length,height,freq,phase):
	var prev=p+Vector2(-length,sin(phase)*height)
	for i in range(1,17):
		var point=p+Vector2(length*(i/8.-1.),height*sin(phase+i*freq*PI/8.))
		line(prev,point)
		prev=point

func eye(p,r,blink,look):
	stroke=PEARL
	ring(p,r,blink*.52)
	stroke=pigment
	ring(p+X*look*r,r*.29,blink,0.,TAU,9)

func trail(p,r,phase):
	var prev=p
	for j in range(1,29):
		var v=j/28.
		var q=p+Vector2.from_angle(phase+v*TAU*1.84)*r*v
		line(prev,q,.4+v)
		prev=q

func arrows(s,angle):
	var axis=Vector2.from_angle(angle)
	var n=axis.orthogonal()
	line(-axis*s,axis*s)
	path([axis*(s-.27)-n*.23,axis*s,axis*(s-.27)+n*.23],1.33)

func stalk(p,s,turn):
	line(p,p-Y.rotated(turn)*s)
	for j in 3:
		for side in [-1,1]:
			var stem=p-Y.rotated(turn)*s*(.22+.22*j)
			line(stem,stem+Vector2(side*.24,-.3).rotated(turn)*s,1.48)

func step(age):
	time=clampf((age-.05)/1.94,0.,1.)
	var u=time
	var body=smoothstep(.0,.21,u)*(1.-smoothstep(.72,1.,u))
	visible=body>.002
	if not visible:return
	var k=smoothstep(.05,.81,u)
	var pulse=sin(TAU*u)
	var drift=sin(PI*u)
	rotation.x=(.53 if sample else .62)+pulse*.082
	position=center+Vector3.UP*unit*(.028+(.062 if sample else .085)*k)
	scale=Vector3.ONE*.063*unit*(.09+.91*body)
	get_child(0).material_override.set_shader_parameter("progress",u)
	width=.061*body
	stroke=pigment
	used=0
	match branch:
		0: # Spring: twin fountain jets
			for i in [-1,1]:
				var prev=Y*.66
				for j in 16:
					var f=j/15.*minf(1.,u*4.)
					var q=Vector2(i*.85*f,.66-4.*f*(1.-f)*(.99+.13*pulse))
					line(prev,q)
					prev=q
			wave(Y*.71,.94,.06,2.,u*12.)
		1: # Forbidden decanter
			cup(O,.65,-k*.96)
			stroke=Color("ff4747")
			ring(O,1.)
			line(Vector2(-.72,.72),Vector2(.72,-.72)*k,2.)
		2:
			for i in 3:eye(Vector2.from_angle(u*1.67+i*TAU/3.)*.63,.39,.87+.13*sin(i+u*12.),pulse*.35)
		3:
			shield(O,.89)
			for i in [-1,1]:eye(X*i*.34,.279,.55+.45*drift,i*pulse*.27)
		4:
			eye(O,1.,drift,pulse*.53)
			sun(O,1.18,13,k*.92)
		5:
			shield(O,1.)
			eye(-Y*.19,.63,1.-k*.56,0.)
			stroke=PEARL
			sun(Y*.3,.26,6,u*PI)
		6:
			for i in [-1,1]:stalk(Vector2(i*.21,.69),1.42,i*(.29+.12*pulse))
			stroke=GOLD
			ring(Y*.74,.56,.25)
		7:
			cup(Y*.38,.54)
			for i in 3:stalk(Vector2(0,-.04),.91,(i-1)*k*.94)
		8:
			cup(Y*.36,.53,-k*.36)
			for i in 3:coin(Vector2((i-1)*.52,-.14-drift*(.47+.24*sin(i*3.+u*8.))),.18)
		9:
			for i in 7:gem(Vector2.from_angle(i*2.7)*(.17+k*.87),.16,i+u*6.)
		10:
			cup(O,.87)
			for i in 3:
				var p=Vector2((i-1)*.33,.25-fposmod(u*1.7+.3*i,1.))
				ring(p,.087,1.,0.,TAU,7)
		11:
			shield(O,1.)
			for i in [-1,1]:arrows(.62,k*PI+i*.16)
		12:
			trail(O,.82,u*6.)
			for i in 3:gem(Vector2.from_angle(i*TAU/3.-u*4.)*.88,.119,-u*4.)
		13:
			shield(O,.83)
			stroke=PEARL
			gem(Y*(k*1.47-.95),.27)
			for i in [-1,1]:line(O,Vector2(.84*i,.78)*k,1.4)
		14:
			shield(O,1.)
			sun(O,.59,8,pulse*.31)
			ring(O,.27)
		15:
			path([Vector2(-.89,-.53),Y*.74,Vector2(.9,-.88)])
			gem(Vector2(k*1.8-.9,.74-absf(k-.5)*2.68),.21,k*PI)
		16:
			for i in [-1,1]:page(X*i*pulse*.71,.49,i*drift*.52)
			eye(O,.55,drift,0.)
		17:
			for i in [-1,1]:page(Vector2(i*.54,.12),.51,i*(k-.5))
			coin(Y*(.68-1.42*k),.27)
		18:
			cup(Y*.34,.58)
			for i in 5:ring(Vector2(sin(u*9.+i)*.47,-fposmod(u*1.7+i*.23,1.)),.08+.05*absf(sin(i+u*6.)),1.,0.,TAU,8)
		19:
			shield(O,.89)
			for i in 3:
				var prev=Vector2(.29*(i-1),.29)
				for j in 10:
					var q=Vector2(.29*(i-1)+.09*sin(u*13.+j*.8),.29-j*.13)
					line(prev,q)
					prev=q
		20:
			for i in 4:
				stroke=pigment.lerp(PEARL,i*.22)
				wave(Y*(i*.28-.37),1.,.22,1.,i*.66+u*6.)
		21:
			path([Vector2(-1,0),-X*.45,Vector2(-.16,-.52)*drift,Y*.65*drift,X*.34,X])
			gem(-Y*.53,.19+.08*pulse)
		22:
			shield(O,.95)
			for j in 3:
				for i in 3:ring(Vector2(.31*(i-1)+.07*sin(j*3.+u*7.),.279*j-.43),.17,.9,0.,TAU,8)
		23:
			shield(O,.85)
			for i in 4:gem(Vector2((i-1.5)*.33,-.57-.29*sin(i+u*14.)),.126,pulse*.21)
		24:
			for i in 6:stalk(O,.95*drift,i*PI/3.+k)
		25:
			for i in 8:sun(Vector2(sin(i*3.+k)*.88,fposmod(.31*i+u*2.,2.)-1.),.19,6,u*4.+i)
		26:
			for i in 3:cup(Vector2((i-1)*.67,.13-.47*sin(u*TAU+i*.91)),.29,.24*pulse)
		27:
			line(-Y,Y,1.6)
			for i in [-1,1]:cup(X*i*(.55+.18*pulse),.36,i*.46*pulse)
		28:
			trail(O,1.-.41*k,-u*8.)
			eye(O,.26+.36*k,k,.25*pulse)
		29:
			for i in [-1,0,1]:gem(Vector2(.57*i,.24*absf(i)-k*.52),.216,i*pulse)
			ring(O,.85,1.,.12*PI,PI*.75)
		30:
			ring(-Y*.24,.61)
			for i in 4:coin(Vector2((i-1.5)*.44,.27+.43*fposmod(u*2.+i*.25,1.)),.135)
		31:
			ring(O,.88)
			stroke=PEARL
			ring(X*(1.-k)*.78,.74)
			sun(O,1.09,12,-k*.6)
		32:
			line(Y*.81,-Y*.59)
			line(-X*.91-Y*.31+Y*.24*pulse,X*.91-Y*.31-Y*.24*pulse)
			for i in [-1,1]:
				var p=Vector2(i*.66,.32-.24*pulse*i)
				line(p-Y*.63,p)
				ring(p,.32,.61,0.,PI)
		33:
			var fall=smoothstep(.15,.43,u)
			var p=Vector2(.16,-.81+.92*fall)
			line(p,p+Vector2(-.83,.41),1.9)
			line(p+Vector2(-.22,-.38),p+Vector2(.22,.38),4.)
			sun(Y*.53,.54*fall,7,k*.14)
		34:
			for i in [-1,1]:
				ring(X*i*.39,.51,1.,u*i*3.,TAU*minf(u*3.,1.))
				gem(X*i*.39,.22,i*PI*k)
		35:
			for i in 3:ring(O,.21+i*.24+.13*pulse,.63)
			stroke=PEARL
			wave(-Y*.24,.86,.24,1.,u*6.)
		36:
			page(O,.84,.12*pulse)
			for i in 3:line(Vector2(-.44,i*.19-.31),Vector2(-.44+.79*minf(1.,k*3.),i*.19-.31))
			coin(Vector2(.47,.51*k),.28)
		37:
			shield(O,.82)
			coin(Y*(.91-1.11*k),.36)
		38:
			var p=X*(k*1.7-.85)
			for i in [-1,1]:
				line(Vector2(-1.,i*.34),Vector2(1.,i*.34))
				ring(p+Vector2(i*.28,.36),.17)
			path([p-X*.53,p-X*.53-Y*.42,p+X*.53-Y*.42,p+X*.53])
		39:
			for side in [-1,1]:
				var p=X*side*(.21+k*.48)
				page(p,.52,.65*k*side)
				line(p-Y*.3,p+Y*.3)
			path([-Y,Vector2(.21,-.19),Vector2(-.24,.26),Y],1.65)
		40:
			for side in [-1,1]:
				arrows(.85,PI*k+side*PI*.5)
				coin(Vector2.from_angle(PI*k+side*PI*.5)*.84,.22)
		41:
			for i in 4:coin(Vector2(.33*sin(i*3.),.69-i*.33*k),.28)
			stroke=pigment
			arrows(.87,PI*.5)
		42:
			shield(Y*.29,.61)
			for side in [-1,1]:stalk(Vector2(side*.14,.16),1.16*k,side*.67)
		43:
			ring(O,.69)
			sun(O,1.,4,0.)
			arrows(.97,.82+u*.36)
			gem(Vector2.from_angle(u*4.)*.52,.14)
		44:
			wave(Y*.16,.98,.17,1.52,u*6.)
			for i in 4:gem(Vector2((i-1.5)*.43,-.14+.24*sin(u*8.+i)),.13)
		45:
			for i in 3:wave(Y*(i*.34-.34),1.,.31,1.35,-u*11.+i*.5)
			trail(X*(.7-k),.51,-k*6.)
		46:
			for i in [-1,1]:page(X*i*.59*k,.61,i*k*.29)
			coin(-Y*.39,.28)
		47:
			shield(O,.94)
			for i in [-1,1]:ring(Vector2(i*k*.47,-.29),.14)
			for i in [-1,1]:line(Vector2(i*k*.47,-.19),Vector2(i*k*.47,.39))
			line(Vector2(-.47*k,.39),Vector2(.47*k,.39))
		48:
			for i in [-1,1]:
				var p=X*i*.42+Y*.42*sin(u*8.+i)
				ring(p,.215,.82)
				for j in 3:ring(p+Vector2((j-1)*.18,-.34+.064*absf(j-1)),.065,1.35,0.,TAU,6)
		49:
			for i in [-1,0,1]:
				var p=X*i*.49
				path([p+Vector2(-.2,-.69),p+Vector2(.22,-.69),p+Vector2(.13,.96*k),p+Vector2(-.2,-.69)],1.26)
		50:
			var p=Y*(.77*k-.63)
			line(p-X*.63,p+X*.63,2.4)
			line(p-Y*.46,p,1.6)
			for i in [-1,1]:sun(Vector2(i*.44,.47),.39*drift,6,i*drift)
		51:
			shield(O,.94)
			path([Vector2(-.39,-.24),Y*.36,Vector2(.46,-.39)],1.65,O,pulse*.21)
			line(-X*k,X*k)
		52:
			for i in 5:
				var p=Vector2(.79*sin(i*1.7+u*3.),fposmod(u*1.9+i*.28,1.75)-.89)
				gem(p,.19,.41*i+u*3.)
				line(p,p+Y*.28)
		53:
			for row in 3:
				for col in 3-row:
					ring(Vector2((col+row*.5-1)*.39,row*.36-.58+k*.27),.184*drift,1.,0.,TAU,9)
			gem(Y*.72,.14*drift)
		54:
			for i in 3:ring(O,.16+fposmod(i*.32-u,1.)*.82,.69)
			gem(O,.26,k*PI)
		55:
			for side in [-1,1]:
				cup(Vector2(side*.55,.42),.34)
				path([-Y*.83,Vector2(side*.55,-.58),Vector2(side*.55,k*.83-.52)])
				gem(Vector2(side*.55,k*.83-.52),.12)
		56:
			page(-X*.27,.73,0.)
			for i in 4:
				var p=Vector2(-.59,i*.23-.38)
				line(p,p+X*.41)
			coin(X*(.26+.48*k),.26)
		57:
			cup(O,.54,.27*pulse)
			for side in [-1,1]:coin(Vector2(side*.76*k,.47-drift*1.16),.23)
		58:
			for i in 5:
				var a=(i-2)*.57*k
				page(Vector2(sin(a)*.94,.39-cos(a)*.8),.37,a)
			coin(Y*.51,.17)
		59:
			shield(O,.81)
			page(O,.59,-.57+pulse*.41)
			sun(O,1.,8,-k)
		60:
			var p=Y*(.24-.53*k)
			ring(p-Y*.47,.38,.31)
			for i in [-1,1]:
				for j in 3:
					line(p+Y*j*.15,p+Vector2(i*(.98-j*.15),-.55*pulse+j*.26),1.34)
			gem(p+Y*.27,.16)
		61:
			for i in [-1,1]:
				for j in 3:
					var p=Vector2(i*(.16+.217*j),0.)
					line(p-Y*.86,p+Y*.86+X*i*.39*k,1.29)
			ring(O,.23,.96,k*PI,PI)
			arrows(.61,-k*PI*.5)
	multimesh.visible_instance_count=used
