extends Node3D
const C=preload("res://Han/Sah/pozitie.gd")
const WHITE=Color("ffdfaa")
var solids={}
var men={}
var signals=[]
var lights=[]
var shadows=[]
var busy=false
func pos(index):
	return Vector3((3.5-(index&7))*.055,.0,((index>>4)-3.5)*.055)

func _ready():
	# The editable opening position supplies the piece meshes for promotions and replays.
	var start=C.position()
	for child in get_children():
		if not child.name.begins_with("P"):continue
		var square=int(child.name.substr(1))
		var code=start[square]
		if not code in solids:
			solids[code]=child
			child.hide()
		else:
			child.hide()
			child.queue_free()
	for i in 64:
		var b=MeshInstance3D.new()
		b.mesh=BoxMesh.new()
		b.mesh.size=Vector3(.051,.0004,.051)
		var mat=StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		b.material_override=mat
		b.position=pos((i>>3)*16+(i&7))+Vector3.UP*.00032
		add_child(b)
		b.hide()
		signals.append(b)
		var shadow=MeshInstance3D.new()
		shadow.mesh=CylinderMesh.new()
		shadow.mesh.top_radius=.020
		shadow.mesh.bottom_radius=.020
		shadow.mesh.height=.0001
		var m=mat.duplicate()
		m.albedo_color=Color("140801c0")
		shadow.material_override=m
		shadow.position=b.position+Vector3(-.0012,.00036,.0013)
		add_child(shadow)
		shadows.append(shadow)
	for s in [-1,1]:
		var light=OmniLight3D.new()
		light.omni_range=.85
		light.position=Vector3(.32*s,.48,.21*s)
		light.light_energy=.166
		light.light_specular=.18
		light.light_color=Color("fff0da") if s<0 else Color("dde9ff")
		add_child(light)
		lights.append(light)
	show_position(C.position())

func show_position(p):
	for n in men.values():n.queue_free()
	men.clear()
	for o in shadows:o.hide()
	for i in 120:
		if i&136 or not p[i]:continue
		var m=solids[p[i]].duplicate()
		add_child(m)
		m.position=pos(i)
		m.show()
		men[i]=m
		var s=shadows[(i>>4)*8+(i&7)]
		s.scale=Vector3.ONE*(.75 if absi(p[i])==1 else 1.)
		s.show()

func point(camera,screen):
	var hit=Plane(Vector3.UP,global_position.y).intersects_ray(camera.project_ray_origin(screen),camera.project_ray_normal(screen))
	if hit==null:return -1
	var f=to_local(hit)
	var x=floori(-f.x/.055+4.)
	var z=floori(f.z/.055+4.)
	if x<0 or x>=8 or z<0 or z>=8:return -1
	return z*16+x

func mark(index,color):
	if index<0:return
	var tile=signals[(index>>4)*8+(index&7)]
	tile.material_override.albedo_color=color
	tile.show()
func clear():
	for tile in signals:tile.hide()

func play(m,p):
	var a=m&127
	var b=(m>>7)&127
	var model=men[a]
	busy=true
	var start=pos(a)
	var end=pos(b)
	var tw=create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(func(t):model.position=start.lerp(end,t)+Vector3.UP*.078*sin(PI*t),0.,1.,.32)
	if b in men:tw.tween_property(men[b],"scale",Vector3.ONE*.005,.16).set_delay(.1)
	if absi(p[b])==6 and absi(a-b)==2:
		var rook=a+(3 if b>a else -4)
		tw.tween_property(men[rook],"position",pos(a+signi(b-a)),.31)
	await tw.finished
	show_position(p)
	busy=false