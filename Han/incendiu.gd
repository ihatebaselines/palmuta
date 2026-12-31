extends Node3D
# Burning timbers are full 3D surfaces. Sparks, smoke and debris persist across the cut.
const FIRE=preload("res://Han/incendiu.gdshader")
var tongues=[]
var flares=[]
var wreck=[]
var sparks=[]
var boiler=false
var source=Vector3.ZERO
var gate
var old_gate=true
var breached=false
var rng=RandomNumberGenerator.new()
func prepare(inn,cellar):
	boiler=cellar
	rng.seed=1234 if boiler else 718
	source=Vector3(.77,-2.16,5.19) if boiler else Vector3(-5.41,.84,-2.34)
	gate=inn.get_node("Poarta")
	old_gate=gate.visible
	var flame=SphereMesh.new()
	flame.radial_segments=14
	flame.rings=12
	flame.material=ShaderMaterial.new()
	flame.material.shader=FIRE
	for i in 57:
		var j=i-13
		var p=source+Vector3(sin(i*2.4)*.31,0,cos(i*2.4)*.32)*(i/4.)
		var t=2.34+.1*i
		var radius=.28+i*.026
		if j>=0:
			var side=1. if j%2==0 else -1.
			var level=j%4
			if level<2:p=Vector3(side*[.42,3.8,5.55,9.97][(j>>2)%4],.7+j*.04,8.925)
			elif level==2:p=Vector3(rng.randf_range(-6.,6.),4.06,8.68)
			else:p=Vector3(side*rng.randf_range(1.,8.),5.25,4.03)
			p+=Vector3(rng.randf_range(-.5,.5),0,rng.randf_range(-.21,.32))
			t=4.36+.031*j
			radius=rng.randf_range(1.11,2.36)
		var fire=MeshInstance3D.new()
		fire.mesh=flame
		fire.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(fire)
		fire.hide()
		tongues.append([fire,p,t,radius])
	for p in [source,Vector3(-4.,2.,10.1),Vector3(4.,2.,10.1),Vector3(0,5.,6.5)]:
		var flash=OmniLight3D.new()
		add_child(flash)
		flash.position=p+Vector3.UP*.66
		flash.omni_range=7.6
		flash.light_color=Color("ff7227")
		flares.append(flash)
		for smoke in [false,true]:
			var plume=GPUParticles3D.new()
			add_child(plume)
			plume.position=p
			plume.emitting=false
			plume.lifetime=2.35 if smoke else 1.28
			plume.amount=36 if smoke else 172
			plume.visibility_aabb=AABB(Vector3(-12,-7,-12),Vector3(24,22,24))
			var m=ParticleProcessMaterial.new()
			m.direction=Vector3.UP
			m.spread=38 if smoke else 67
			m.initial_velocity_min=1.8 if smoke else 3.2
			m.initial_velocity_max=3.1 if smoke else 9.5
			m.gravity=Vector3(.29,1.,.3) if smoke else Vector3(.38,-4.,.23)
			m.scale_min=.2
			m.scale_max=1.6
			plume.process_material=m
			var ember=SphereMesh.new()
			ember.radial_segments=7
			ember.rings=4
			ember.radius=.69 if smoke else .018
			ember.height=1.18 if smoke else .092
			var ash=StandardMaterial3D.new()
			ash.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
			ash.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
			ash.albedo_color=Color("28192229") if smoke else Color("ffac38")
			ember.material=ash
			plume.draw_pass_1=ember
			sparks.append(plume)
	for i in 32:
		var obj=MeshInstance3D.new()
		var wood=BoxMesh.new()
		wood.size=Vector3(rng.randf_range(.032,.16),rng.randf_range(.11,1.41),rng.randf_range(.04,.11))
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color("65361c") if i%2 else Color("281610")
		wood.material=mat
		obj.mesh=wood
		add_child(obj)
		obj.hide()
		wreck.append([obj,Vector3(rng.randf_range(-6.,6.),rng.randf_range(1.5,8.),rng.randf_range(1.6,6.31)),rng.randf_range(-9.,9.)])
func advance(t):
	var exterior=t>=4.8
	for i in tongues.size():
		var a=tongues[i]
		var f=a[0]
		var elapsed=t-a[2]
		f.visible=elapsed>0. and (i>=13)==exterior
		if f.visible:
			var size=a[3]*maxf(.02,smoothstep(.0,.53,elapsed))*(1.+.42*exp(-3.2*absf(t-(5.26 if exterior else 4.07))))
			f.scale=Vector3(size,size*(2.08+.31*sin(4.*t+i)),size)
			f.position=a[1]+Vector3.UP*f.scale.y*.40
	for i in flares.size():
		var fire=(i>0)==exterior and t>=2.36
		flares[i].light_energy=(3.+.54*sin(13.*t+i)+11.*exp(-8.*absf(t-(5.26 if exterior else 4.07)))) if fire else 0.
		for j in 2:
			var fx=sparks[i*2+j]
			if fx.emitting!=fire:fx.emitting=fire
	if t<5.24:return
	if not breached:
		breached=true
		gate.hide()
	for i in wreck.size():
		var a=wreck[i]
		var e=maxf(t-5.24-i*.004,0.)
		var obj=a[0]
		var y=1.4+e*(a[1].y-4.9*e)
		obj.visible=y>0.
		obj.position=Vector3(e*a[1].x,y,8.63+e*a[1].z)
		obj.rotation=Vector3(e*6.,e*a[2],.247*i+e*a[2])
func restore():
	if breached:gate.visible=old_gate
	hide()
