extends Node3D
var h
var soup=Node3D.new()
var font=SystemFont.new()
const WICKS=preload("res://Han/fitile.gd")
const FLAME=preload("res://Han/flacara.gdshader")

func create():
	name="Bolta"
	h=preload("res://Han/dupa.gd").new()
	font.font_names=["Georgia","Georgia Pro","Times New Roman"]
	# Characters and reward objects are placed directly in main.tscn.
	soup.name="Ciorba"
	supper()
	note("BiletApa",Vector3(-3.327,1.553,-2.253),0.,"De la han","Nu consumați prea multă\napă dintr-odată.","Pe robinet, sub mâner,\nam lăsat un semn.\n\nMara")
	note("BiletGeam",Vector3(2.112,1.771,3.187),PI,"Atenție","Interzis săritul pe geam\nîn stare de ebrietate.","Matei,\nîncă o dată și plătești\ntoată cerceveaua.\n\nPurcar")
	note("BiletGrajd",Vector3(9.225,1.62,5.854),-PI/2.,"NU MAI SARITI GEAMUL","SI NU BLOCATI\nUSILE!!!!!!","Până mâine să fie\ngeamul la loc.\n\nMara")
	var backing=BoxMesh.new()
	backing.size=Vector3(.456,.772,.049)
	backing.material=h.material("452818",.9)
	h.place(self,backing,Vector3(-3.327,1.53,-2.294))
	candles()
	for item in get_children():
		if item is MeshInstance3D:item.name="Avizier"
	for item in soup.get_children():
		item.name="Vesela"+str(item.get_index()+1)
	for n in find_children("*","",true,false):n.owner=self
	for orphan in [h.sleep,h.shower,h.drops,h.guest]:orphan.free()
	h.free()
	set_script(preload("res://Han/bolta.gd"))

func candles():
	var quad=QuadMesh.new()
	quad.size=Vector2(.062,.089)
	var mat=ShaderMaterial.new()
	mat.shader=FLAME
	quad.material=mat
	# Split candles by floor to cull complete floors in a single draw.
	for floor_id in [-1,0,1]:
		var points=[]
		for p in WICKS.POZITII:
			if floor_id==(-1 if p[1]<0 else (1 if p[1]>3.6 else 0)):points.append(p)
		var batch=MultiMeshInstance3D.new()
		batch.name="Fitile"+str(floor_id+1)
		add_child(batch)
		batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=quad
		mm.instance_count=points.size()
		for j in points.size():
			var p=points[j]
			mm.set_instance_transform(j,Transform3D(Basis.IDENTITY,Vector3(p[0],p[1]+.044,p[2])))
		batch.multimesh=mm

func supper():
	add_child(soup)
	soup.position=Vector3(-.69,1.134,-1.824)
	var bowl=ArrayMesh.new()
	var a=h
	a.turned(bowl,a.material("ffe5b8",.23),Vector3.ZERO,Basis.IDENTITY,[[0.,.053],[.006,.068],[.029,.095],[.061,.12],[.073,.123],[.074,.119],[.051,.109],[.012,.055]],44)
	a.turned(bowl,a.material("134473",.21),Vector3.ZERO,Basis.IDENTITY,[[.048,.111],[.054,.116],[.056,.117]],44)
	a.place(soup,bowl,Vector3.ZERO)
	var broth=CylinderMesh.new()
	broth.top_radius=.114
	broth.bottom_radius=.11
	broth.height=.004
	broth.material=a.material("b34612",.22)
	a.place(soup,broth,Vector3.UP*.062)
	for k in 21:
		var bit=BoxMesh.new()
		bit.size=Vector3(.009+.003*(k%4),.004,.012)
		bit.material=a.material(["ffbe45","809738","ffeabf","db6a18"][k%4],.64)
		var pt=Vector2.from_angle(2.4*k)*(.024+.0034*k)
		a.place(soup,bit,Vector3(pt.x,.066,pt.y)).rotation.y=k*.81
	var spoon=BoxMesh.new()
	spoon.size=Vector3(.013,.009,.181)
	spoon.material=a.material("b49b73",.27)
	a.place(soup,spoon,Vector3(.066,.099,-.064)).rotation=Vector3(.43,-.61,0)

func note(key,p,ang,title,body,back):
	var n=Node3D.new()
	add_child(n)
	n.position=p
	n.rotation.y=ang
	n.rotation.z=-.048
	n.name=key
	var page=BoxMesh.new()
	page.size=Vector3(.259,.335,.003)
	var ivory=h.material("f5d6a4",.98)
	ivory.emission_enabled=true
	ivory.emission=Color("513e27")
	page.material=ivory
	h.place(n,page,Vector3.ZERO)
	for i in 2:
		var label=Label3D.new()
		n.add_child(label)
		label.position.z=.0025 if not i else -.0025
		label.rotation.y=PI*i
		label.font=font
		label.font_size=42
		label.pixel_size=.000413
		label.outline_size=0
		label.line_spacing=9
		label.modulate=Color("8b211b") if not i else Color("332218")
		label.text=title+"\n\n"+body+"\n\n✦" if not i else back
	var pin=SphereMesh.new()
	pin.radius=.008
	pin.height=.016
	pin.material=h.material("ab3219",.31)
	a_pin(n,pin)

func a_pin(n,pin):
	h.place(n,pin,Vector3(0,.146,.004))

