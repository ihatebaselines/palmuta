extends SceneTree
var h
var errors=0
func _init():call_deferred("go")
var ball
var shadow
var players=[]
var sprites
var run
var clock=0
var quick=false
const FOLDER="res://Atelier/Bolta/Teaser/"
func image(name):
	var img=Image.load_from_file(ProjectSettings.globalize_path(FOLDER+name+".png"))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)
func frame():
	await RenderingServer.frame_post_draw
	if not quick or clock%6==0:
		var e=root.get_texture().get_image().save_jpg(FOLDER+"poveste/%04d.jpg"%clock,.964)
		if e!=OK:quit(3)
	clock+=1
	await process_frame
func shape(mesh,mat,where,siz):
	var node=MeshInstance3D.new()
	node.mesh=mesh
	node.material_override=mat
	node.scale=siz
	node.position=where
	h.add_child(node)
	return node
func shade():
	var sh=Shader.new()
	sh.code="""shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
void fragment() {
 float r=length(UV-.5)*2.;
 ALBEDO=vec3(.039,.015,.022);
 ALPHA=.74*(1.-smoothstep(.0,1.,r));
}"""
	var mat=ShaderMaterial.new()
	mat.shader=sh
	return shape(PlaneMesh.new(),mat,Vector3.ZERO,Vector3(.58,1,.42))
func football():
	var sh=Shader.new()
	sh.code="""shader_type spatial;
varying vec3 local;
void vertex(){
 local=VERTEX*2.;
 VERTEX.yz*=1.0-.17*pow(abs(local.x),2.);
}
void fragment(){
 vec2 uv=vec2(local.x,atan(local.y,local.z));
 vec2 cell=uv*vec2(65.,43.);
 cell.x+=mod(floor(cell.y),2.)*.5;
 float grain=1.-smoothstep(.12,.48,length(fract(cell)-.5));
 float seam=smoothstep(.977,.996,cos(uv.y*4.));
 float bands=1.-smoothstep(.05,.06,abs(abs(uv.x)-.655));
 float crossbars=(1.-smoothstep(.022,.031,abs(mod(uv.x+.039,.078)-.039)))*step(abs(uv.x),.305)*step(abs(uv.y),.16);
 float lace=max(crossbars,step(abs(uv.x),.32)*(1.-smoothstep(.015,.03,abs(abs(uv.y)-.059))));
 ALBEDO=mix(vec3(.41,.104,.038)*(.83+.25*grain)*(1.-.7*seam),vec3(1.,.905,.73),max(bands,lace));
 ROUGHNESS=.62+grain*.19;
}"""
	var m=ShaderMaterial.new()
	m.shader=sh
	return shape(SphereMesh.new(),m,Vector3.ZERO,Vector3(.313,.185,.185))
func figure(tex,side,height):
	var a=Sprite3D.new()
	a.texture=tex
	a.region_enabled=true
	a.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
	a.alpha_cut=SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	a.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	a.pixel_size=height/(tex.get_height()*.47)
	a.offset.y=tex.get_height()*.225
	a.modulate=Color(.89,.84,.82)
	h.add_child(a)
	pose(a,side,0)
	return a
func pose(a,j,k):
	var sz=a.texture.get_size()/Vector2(4,2)
	a.region_rect=Rect2(sz*Vector2(k,j)+Vector2(1,2),sz-Vector2(2,4))
func fly(a,b,s,duration,spin):
	ball.visible=true
	var travel_time=duration/30.
	ball.position=a.lerp(b,s)+Vector3.UP*(.5*9.81*travel_time*travel_time*s*(1.-s))
	ball.rotation=Vector3(spin+s*TAU*1.1,PI*.5+.35*sin(s*TAU),.33-.58*s)
	shadow.visible=true
	shadow.position=Vector3(ball.position.x,.035,ball.position.z)
func pitch(i):
	var r=players[0]
	var m=players[1]
	var u=i/255.
	var a=r.position+Vector3(.12,1.27,0.)
	var b=m.position+Vector3(.12,1.27,0.)
	var p=Vector3(-.25+.51*u,1.56+.03*sin(i*.091),40.45+.53*sin(u*TAU))
	var target=a.lerp(b,.55*(1.-smoothstep(.0,1.35,i/30.))+.97*(smoothstep(3.55,4.63,i/30.)-smoothstep(6.39,7.44,i/30.)))
	h.cam.position=p
	h.cam.fov=52.-10.*smoothstep(0.,2.8,i/30.)+9.*smoothstep(5.4,6.65,i/30.)-10.*smoothstep(7.,8.4,i/30.)
	h.cam.look_at(target+Vector3.UP*(.05+.47*sin(PI*smoothstep(3.6,4.6,i/30.))))
	h.player.position=Vector3(p.x,0,p.z)
	var here=h.cam.global_transform*Vector3(.084,-.144,-.61)
	ball.hide()
	shadow.hide()
	pose(r,0,0)
	pose(m,1,0)
	if i<45 or (i>=195 and i<216):
		ball.show()
		ball.position=here+Vector3.UP*(.012*sin(i*.152))
		ball.rotation=Vector3(-.39+.08*sin(i*.135),PI*.5+.26,-.23)
	elif i<66:
		fly(here,a,(i-45)/21.,21.,-.39)
	elif i<91:pose(r,0,1)
	elif i<110:pose(r,0,2)
	elif i<139:
		pose(r,0,3)
		fly(a+Vector3(.09,.31,.17),b,(i-110)/29.,23.,0.)
	elif i<157:pose(m,1,1)
	elif i<175:pose(m,1,2)
	elif i<195:
		pose(m,1,3)
		fly(b+Vector3(.09,.34,.18),here,(i-175)/20.,15.,-.39)
	elif i<236:fly(here,a,(i-216)/20.,20.,-.39)
	else:pose(r,0,1)
func go():
	root.set_flag(Window.FLAG_NO_FOCUS,true)
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await process_frame
	h.skip_sound=true
	h.save_enabled=false
	h.data=h.NEW.duplicate(true)
	h.lighting.set_quality(2)
	h.finish_intro()
	h.get_node("Bolta/PLMStudios").hide()
	h.motion=0
	h.songs=false
	h.mute=true
	h.night(true)
	h.hud.get_node("Benzi").hide()
	h.player_badge.hide()
	h.hud.get_node("Centru").hide()
	h.meter.hide()
	h.mode="ritual"
	h.get_node("Exterior/Ploaie").emitting=false
	h.get_node("Noapte").light_energy=.57
	h.get_node("Noapte").light_color=Color("ffdcad")
	h.fog.ambient_light_energy=.47
	h.fog.fog_light_color=Color("ebae72")
	h.fog.fog_density=.024
	h.cam.fov=65.
	quick="--quick" in OS.get_cmdline_user_args()
	sprites=image("fotbal")
	var group=Node3D.new()
	h.add_child(group)
	for j in 2:
		var ch=figure(sprites,j,1.81)
		ch.position=Vector3(-4.18,0,41.72 if j==0 else 39.05)
		var stain=shade()
		stain.position=ch.position+Vector3.UP*.033
		players.append(ch)
		stain.reparent(group)
		ch.reparent(group)
	ball=football()
	shadow=shade()
	ball.reparent(group)
	shadow.reparent(group)
	h.room.get_node("Garduri").hide()
	pitch(0)
	await create_timer(.62).timeout
	for i in 255:
		pitch(i)
		await frame()
	print("PASSES ",clock)
	group.hide()
	h.night(true)
	h.hud.get_node("Benzi").hide()
	h.door("Poarta",false,true)
	h.door("Intrare",false,true)
	h.get_node("Noapte").light_color=Color("cadcfc")
	h.fog.fog_light_color=Color("667b94")
	run=figure(image("fuge"),0,1.76)
	h.intro=5.39
	h.travel(.05)
	h.get_node("Exterior/Ploaie").emitting=true
	h.get_node("Televizor").hide()
	await create_timer(.45).timeout
	for i in 300:
		var k=5.685+i*.036 if i<78 else (8.58+(i-78)*.056 if i<210 else 19.29+(i-210)*.052)
		h.travel(k-h.intro)
		h.hud.get_node("Benzi").hide()
		if run:
			run.visible=i<78
			var matei=h.get_node("Exterior/Matei")
			run.position=matei.position+Vector3(1.06,0,.62)
			var n=floori(i/2.)%8
			pose(run,1 if n>=4 else 0,n%4)
			run.modulate=matei.modulate
		await frame()
	print("INN ",clock)
	h.finish_intro()
	h.hud.hide()
	h.mode="ritual"
	h.actor.hide()
	h.get_node("Televizor").hide()
	h.tv.set_process(false)
	h.cam.fov=62.
	for i in 60:
		var u=i/60.
		h.cam.position=Vector3(-.54,1.58,2.24).lerp(Vector3(.784,1.51,-1.09),u)
		h.cam.look_at(Vector3(.71,1.39,-2.62))
		h.cam.fov=67.-21.*u
		await frame()
	print("BAR ",clock)
	h.view_angle=46.
	h.travel_to(Vector3(.709,0,-1.23),0.,-.12)
	h.gestures.scene_clock=100.
	h.host.position.z=-2.445
	h.gesture(h.host,"toarna")
	for i in 60:
		h.view_angle=46.-i*.075
		await frame()
	h.gesture(h.host,"vorba")
	for j in 2:
		var person=AnimatedSprite3D.new()
		h.add_child(person)
		person.sprite_frames=h.cast_art[j+1]
		person.pixel_size=.00167
		person.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
		person.alpha_cut=SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
		person.position=Vector3(-.22 if j==0 else 1.635,1.25,-2.45)
		person.play("asteptare")
		players.append(person)
	h.view_angle=51.
	h.travel_to(Vector3(.709,0,-.674),0.,-.14)
	h.hud.hide()
	await process_frame
	h.drink_sin("Noroc!",h.leave,false,"shot")
	for i in 90:
		if i==5 or i==12:
			var p=players[2 if i==5 else 3]
			h.gesture(p,"ceasca")
			p.speed_scale=.65
		if i==62:h.gesture(h.host,"ras")
		await frame()
	print("CHEERS ",clock)
	h.queue_free()
	await process_frame
	await create_timer(.58).timeout
	quit()
