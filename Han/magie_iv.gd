extends Node3D
# The preview and a real duel share the same 3D emitters and cup-local impacts.
const DURATION=2.24
enum {WELL, EYE, BREAK, GIFT, VENOM, GUARD, SHUFFLE, STEAM, ICE, ORDER, SWAP, COIN, COPY, CLAW, CURSE}
# Behaviour, ink of each branch, count of marks engraved in the ring.
const SIGNS=[
	[WELL,"52f3ef","a287ff",8],[EYE,"ffc037","91d6ff",6],[EYE,"ffe784","66bcff",12],
	[WELL,"ffca69","ff9842",10],[BREAK,"ffd668","ff5123",7],[GIFT,"ff690f","73d2fe",9],
	[VENOM,"31f341","ef4bfa",8],[GUARD,"bff7ff","fa9142",12],[SHUFFLE,"ffbf70","fff88c",10],
	[STEAM,"ff6a2a","cae8ff",7],[EYE,"e6fc4a","b0ff89",16],[GUARD,"8bdbff","ff4716",10],
	[ICE,"bdf9ff","4dbcff",6],[ORDER,"ff844a","deafff",6],[EYE,"e496ff","ffcb6b",7],
	[EYE,"ffeb98","9b8cff",9],[SWAP,"7afed4","ff683a",12],[GUARD,"ffd9a3","56ffd2",8],
	[COIN,"ffbd21","ffdf57",12],[WELL,"89edf4","d7b5ff",7],[SWAP,"f8c46b","ff9426",8],
	[GUARD,"f0fbff","ff573b",6],[SWAP,"42e2fb","528cff",9],[COPY,"ffc663","d261ff",5],
	[CLAW,"ffa74d","ff342d",6],[CLAW,"ff531c","89cdff",10],[CURSE,"ffc340","e23c9c",11],
	[VENOM,"d17cff","26ffbf",10],[COIN,"ffd154","f7b310",7],[COPY,"a5b4ff","ffe051",9],
	[GUARD,"c3f5ff","ffc72f",14]
]
var order=[]
var land={}
var points={}
var rings={}
var liquids=[]
var id:int
var path:int
var kind:int
var tone:Color
var flecks=MultiMeshInstance3D.new()
var used=0
var scale_unit=1.
var arc_height=.089
var hops=[]
var jet:ImmediateMesh
var glaze:StandardMaterial3D
var flow=false
var weight=1.
var apparition

func start(card:int,branch:int,cups:Array,fills:Array,places:Array,targets:Array,layer:int,amount:float,details=false):
	id=card
	path=branch
	kind=SIGNS[id][0]
	tone=Color(SIGNS[id][path])
	weight=amount
	liquids=fills
	flow=id==6 and path==1
	order=places.duplicate()
	if targets:order=targets.duplicate()
	if flow:
		# A serpentine path avoids jumping diagonally across the tray.
		order=[0,1,2,5,4,3].filter(func(i):return i in places)
	elif path==2 and not targets:order.reverse()
	for i in order:
		var cup=cups[i]
		var tf=global_transform.affine_inverse()*cup.global_transform
		points[i]=tf*Vector3(0,.026,0)
		scale_unit=tf.basis.x.length()
		var marker=MeshInstance3D.new()
		marker.layers=layer
		marker.mesh=PlaneMesh.new()
		marker.mesh.size=Vector2.ONE*.206*scale_unit
		var m=ShaderMaterial.new()
		m.shader=preload("res://Han/cerc_tarot.gdshader")
		m.set_shader_parameter("tint",tone)
		m.set_shader_parameter("spokes",float(SIGNS[id][3]+path-1))
		m.set_shader_parameter("motif",float(id%5)*.27)
		m.set_shader_parameter("direction",1. if path==1 else -1.)
		marker.material_override=m
		add_child(marker)
		marker.position=tf*Vector3(0,-.031,0)
		rings[i]=marker
		var idx=order.find(i)
		land[i]=.32+idx*(.22 if flow else .107)
		if flow and idx>0:hops.append([points[order[idx-1]],points[i],land[i]-.22,.22])
	if order and kind==VENOM:
		for i in order.slice(0,1 if flow else order.size()):
			hops.append([points[i]+Vector3(-.052,.137,-.074)*scale_unit,points[i],land[i]-.31,.31])
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	var material=StandardMaterial3D.new()
	material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo=true
	if hops:
		if scale_unit<.9:arc_height=.054
		glaze=material.duplicate()
		glaze.cull_mode=BaseMaterial3D.CULL_DISABLED
		var stream=MeshInstance3D.new()
		stream.layers=layer
		jet=ImmediateMesh.new()
		stream.mesh=jet
		add_child(stream)
	var mesh:PrimitiveMesh
	if kind in [BREAK,ICE,CLAW,COPY]:mesh=BoxMesh.new()
	elif kind==COIN:
		mesh=CylinderMesh.new()
		mesh.radial_segments=10
		mesh.rings=1
		mesh.height=.18
	else:
		mesh=SphereMesh.new()
		mesh.radial_segments=8
		mesh.rings=4
	mesh.material=material
	mm.mesh=mesh
	mm.instance_count=256
	flecks.layers=layer
	flecks.multimesh=mm
	add_child(flecks)
	if details and order and weight>.9:
		apparition=preload("res://Han/semne_vii.gd").new()
		apparition.open(self,layer)
	update(0.)

func particle(pos:Vector3,dims:Vector3,tint:Color,angle:float=0.):
	var rot=Basis.from_euler(Vector3(angle*.74,angle,angle*.32))
	flecks.multimesh.set_instance_transform(used,Transform3D(rot*Basis.from_scale(dims*scale_unit),pos))
	flecks.multimesh.set_instance_color(used,tint)
	used+=1

func pour(hop,t:float):
	var phase=(t-hop[2])/hop[3]
	if phase<0. or phase>1.75:return
	var first=maxf(0.,phase-.62)
	var last=minf(1.,phase)
	var delta:Vector3=hop[1]-hop[0]
	var side=delta.cross(Vector3.UP).normalized()
	if last>first:
		jet.surface_begin(Mesh.PRIMITIVE_TRIANGLES,glaze)
		var previous=PackedVector3Array()
		var colors=[tone.darkened(.44),tone,tone.lightened(.70),tone,tone.darkened(.37),tone.darkened(.22),tone,tone.lightened(.32)]
		for step in 19:
			var u=lerpf(first,last,step/18.)
			var center=arc(hop,u)
			var tangent=delta+Vector3(.012*PI*cos(PI*u),4.*arc_height*(1.-2.*u),0.)*scale_unit
			var up=side.cross(tangent).normalized()
			var width=.0074*(1.-(phase-u)*1.46)*scale_unit
			width*=1.+.09*sin(24.*(phase-u))
			var ring=PackedVector3Array()
			for j in 8:
				var a=j*TAU/8.
				ring.append(center+(side*cos(a)+up*sin(a))*width)
			if step:
				for j in 8:
					var k=(j+1)%8
					for vertex in [0,1,2,2,1,3]:
						var n=j if vertex%2==0 else k
						jet.surface_set_color(colors[n])
						jet.surface_add_vertex(previous[n] if vertex<2 else ring[n])
			previous=ring
		jet.surface_end()
	if phase<1.:particle(arc(hop,phase),Vector3.ONE*.016,tone.lightened(.24))
	for j in 6:
		var u=phase-.15*j
		if u<=0. or u>=1.:continue
		var offset=side*(.014*cos(j*4.))*sin(PI*u)+Vector3.UP*.021*sin(j*6.+u*PI)
		particle(arc(hop,u)+offset*scale_unit,Vector3.ONE*.0045,tone.lightened(.4))

func arc(hop,u:float)->Vector3:
	return hop[0].lerp(hop[1],u)+Vector3(.012*sin(PI*u),4.*arc_height*u*(1.-u),0.)*scale_unit

func impact(i:int,age:float):
	var base:Vector3=points[i]
	var orbit=kind in [GUARD,EYE,CURSE,SHUFFLE,ORDER]
	var count=SIGNS[id][3]+path
	for j in count:
		var a=TAU*j/count+id*.53
		var u=age/(.54+.12*sin(j*4.8))-.14*absf(sin(a))
		if u<=0. or u>=1.:continue
		var angle=a+u*(1. if path==1 else -1.)*(4.2 if orbit else .35)
		var r=.011+.07*u
		var y=.008+4.*u*(1.-u)*(.03+.045*absf(cos(j*2.7)))
		var dims=Vector3.ONE*(.004+.008*(1.-u))
		if orbit:
			r=.055+.015*cos(u*TAU*(path+1)+a)
			y=.007+.066*u if kind!=CURSE else .085*(1.-u)
			if kind==EYE:r*=1.-u*.88
			if kind==ORDER:y+=.025*sin(PI*u)
		match kind:
			WELL,SWAP,STEAM,COPY:
				r=.041*(1.-u)
				y=.11*u
				angle=a+u*(5. if path==1 else -6.)
				if kind==SWAP:y=.10*(1.-u)
				if kind==COPY:dims=Vector3(.014,.001,.022)
			ICE,CLAW:
				r=.026+.039*u
				dims=Vector3(.003,.028,.004)
			COIN:dims=Vector3.ONE*.018
			BREAK:dims=Vector3(.011,.005,.016)
		var p=base+Vector3(r*cos(angle),y,r*sin(angle))*scale_unit
		var color=tone.lerp(Color.WHITE,.71 if j%3==0 else .06)
		particle(p,dims*sin(PI*u),color,angle+7.*u)

func update(t:float):
	if apparition:apparition.step(t)
	used=0
	if jet:jet.clear_surfaces()
	if weight>0.:
		for hop in hops:pour(hop,t)
	for i in order:
		var age=t-land[i]
		rings[i].visible=age>=-.06 and age<1.08
		rings[i].material_override.set_shader_parameter("time",age)
		if age>=0. and kind in [VENOM,ICE,STEAM,WELL]:
			liquids[i].set_shader_parameter("infusion",tone)
			liquids[i].set_shader_parameter("impact",age)
		if age>=0. and age<.87 and weight>0.:impact(i,age)
	flecks.multimesh.visible_instance_count=used

func _exit_tree():
	for i in order:
		liquids[i].set_shader_parameter("impact",-1.)
