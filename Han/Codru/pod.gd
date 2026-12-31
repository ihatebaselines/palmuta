extends "res://Han/Codru/ecou.gd"

const BOARDS=40
var water
var current_sound
var bridge=[]
var bounce_speed=0.
var swing_speed=0.
var river_clock=0.

func footsteps(s,p):
	if not on_bridge(p):
		super.footsteps(s,p)
		return
	bounce_speed+=.18*bend(-p.z)
	if h.skip_sound or h.mute:return
	s.position=p
	s.volume_db=-13. if s==player_foot else -16.
	s.pitch_scale=roll.randf_range(.8,1.08)
	s.stream=WOOD
	s.play()

func crossing():
	water=ShaderMaterial.new()
	water.shader=preload("res://Han/Codru/somes.gdshader")
	water.set_shader_parameter("ripples",preload("res://Decor/Fuga_leaves_forest_ground_nor_gl.jpg"))
	water.set_shader_parameter("grain_map",preload("res://Decor/Fuga_brown_mud_rocks_01_Diffuse.jpg"))
	var river=PlaneMesh.new()
	river.size=Vector2(116.,15.8)
	river.subdivide_width=412
	river.subdivide_depth=64
	obj(self,river,water,Vector3(0.,-1.42,-RIVER))
	var wet=plank.duplicate()
	wet.albedo_color=Color("916c54")
	wet.roughness=.38
	var hemp=material("876345")
	var iron=material("394047",0.,.75)
	var step=2.*SPAN/BOARDS
	for j in BOARDS:
		var d=RIVER-SPAN+(j+.5)*step
		var piece=node(Vector3(CROSSING,deck(d),-d))
		piece.rotation.y=dice.randf_range(-.016,.016)
		bridge.append(piece)
		var board=box(piece,Vector3(0,-.077,0),Vector3(DECK_WIDTH+dice.randf_range(.01,.19),.151,step-.021),ancient if j%5==1 else wet)
		board.rotation.x=dice.randf_range(-.042,.042)
		for edge in [-.91,.91]:
			box(piece,Vector3(edge,-.154,0.),Vector3(.126,.15,step+.034),ancient)
			rod(piece,Vector3(edge,.924,step*.56),Vector3(edge,.924,-step*.56),.031,.031,hemp)
			if j%2==0:
				rod(piece,Vector3(edge,-.15,0),Vector3(edge,.948,0),.016,.016,hemp)
				ball(piece,Vector3(edge*.91,.012,0),Vector3(.03,.012,.03),iron)
	for end in [-1,1]:
		var d=RIVER+SPAN*end
		for edge in [-1,1]:
			var foot=Vector3(CROSSING+edge,0.,-d)
			box(self,foot+Vector3.UP*.43,Vector3(.19,3.55,.21),plank)
			for k in 5:box(self,foot+Vector3.UP*(.83+k*.047),Vector3(.24,.041,.26),hemp)
			rod(self,foot+Vector3.UP*1.93,foot+Vector3(edge*.87,-.33,-end*1.66),.038,.039,hemp)
			lamps(foot+Vector3.UP*1.81)
	var bridge_board=node(Vector3(CROSSING+1.79,1.32,-RIVER+SPAN+.36))
	box(bridge_board,Vector3.ZERO,Vector3(1.7,.456,.082),ancient)
	var label=Label3D.new()
	label.text="S O M E Ș"
	label.font=h.velvet.serif
	label.font_size=72
	label.pixel_size=.0035
	label.outline_size=4
	label.position.z=.044
	label.modulate=Color("efdebd")
	bridge_board.add_child(label)
	var rock=material("354555")
	for j in 169:
		var x=dice.randf_range(-36.,36.)
		var d=dice.randf_range(-6.9,6.9)
		if j<96:d=signf(d)*dice.randf_range(6.1,7.23)
		var p=Vector3(x,-1.69,-RIVER+d)
		var size=dice.randf_range(.2,.87)
		var boulder=ball(self,p,Vector3(size*1.27,size*.73,size),rock)
		boulder.rotation=Vector3(x,d,x*d)*.3
	current_sound=AudioStreamPlayer.new()
	current_sound.bus="EfecteHan"
	current_sound.stream=preload("res://Han/Codru/Somes.ogg").duplicate()
	current_sound.stream.loop=true
	current_sound.volume_db=-65.
	add_child(current_sound)

func river_tick(dt,party):
	var dist=absf(hero.z+RIVER)
	var level=1.-smoothstep(6.,27.,dist)
	if level>.002 and not h.skip_sound and not h.mute:
		if not current_sound.playing:current_sound.play()
		current_sound.volume_linear=level*.235
	elif current_sound.playing:current_sound.stop()
	if dist>55.:return
	river_clock+=dt
	water.set_shader_parameter("running",river_clock)
	var mass=0.
	var roll_load=0.
	for p in party:
		if not on_bridge(p):continue
		mass+=bend(-p.z)
		roll_load+=(p.x-CROSSING)*bend(-p.z)
	# Semi-implicit spring integration. Each step and each body on the span
	# drives the same suspended deck. Ends stay fixed to the stone banks.
	var substeps=maxi(1,ceili(dt*120.))
	var tick_s=dt/substeps
	for i in substeps:
		bounce_speed+=(mass*4.3-87.*sag-4.9*bounce_speed)*tick_s
		sag+=bounce_speed*tick_s
		swing_speed+=(roll_load*2.35-34.*sway-2.23*swing_speed)*tick_s
		sway+=swing_speed*tick_s
	for j in bridge.size():
		var piece=bridge[j]
		var d=-piece.position.z
		piece.position.y=deck(d)
		piece.rotation.x=atan((deck(d+.1)-deck(d-.1))/.2)
		piece.rotation.z=-sway*bend(d)
