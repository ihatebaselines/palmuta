extends Node3D

# Only clone geometry. The real dice stay on their physics layer and the
# player's cards, dialogue and inputs are restored without replaying them.
var game
var before
var pointer
var focus
var message
var zoom=1.
var pitch=-.26
var yaw=.16
var scale_at_one
var hidden=[]

static func available(h,k):
	return k=="Bilet" or k in h.gestures.props.coins or k in h.leisure.objects.NAMES

static func examine(h):
	var from=null
	var title=""
	var tarot=-1
	var flat=false
	if h.mode=="walk" and available(h,h.target):
		if h.target=="Bilet":
			from=h.gestures.props.vessel
			title=h.binds.local("Ceașca hanului","Inn cup")
		elif h.target in h.leisure.objects.NAMES:
			from=h.leisure.objects.dice[h.leisure.objects.NAMES.find(h.target)]
			title=h.binds.local("Zar","Die")
		else:
			from=h.gestures.props.coins[h.target]
			title=h.binds.local("Monedă","Coin")
			flat=true
	elif h.mode=="dialog" and h.room.get_node("Cheia").is_visible_in_tree() and not h.game_view:
		from=h.room.get_node("Cheia")
		title=h.binds.local("Cheia hanului","Inn key")
	elif h.mode=="dialog" and h.reading.visible and h.hand:
		for i in h.hand.size():
			var leaf=h.leaves.get_child(i)
			if leaf.visible and Rect2(Vector2.ZERO,leaf.size).has_point(leaf.get_local_mouse_position()):tarot=h.hand[i]
		if tarot<0 and h.selected>=0 and h.selected<h.hand.size():tarot=h.hand[h.selected]
		if tarot<0:return null
		title=h.R.TITLES[tarot]
	else:return null
	var inspect=new()
	inspect.name="Inspectie"
	h.cam.add_child(inspect)
	inspect.show_item(h,from,title,tarot,flat)
	return inspect

func copy_geometry(from,into):
	for child in from.get_children():
		if child is Label3D:
			into.add_child(child.duplicate())
			continue
		if child is Node3D and child.visible:
			var clone=Node3D.new()
			into.add_child(clone)
			clone.transform=child.transform
			copy_geometry(child,clone)
	if from is MeshInstance3D and from.mesh:
		var model=MeshInstance3D.new()
		model.mesh=from.mesh
		model.material_override=from.material_override
		model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in from.mesh.get_surface_count():
			model.set_surface_override_material(i,from.get_surface_override_material(i))
		into.add_child(model)

func show_item(h,from,title,tarot,flat):
	game=h
	before=h.mode
	pointer=Input.mouse_mode
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	h.mode="inspect"
	for panel in [h.dialog,h.reading,h.prompt,h.hud.get_node("Centru")]:
		if panel.visible:
			hidden.append(panel)
			panel.hide()
	focus=Node3D.new()
	add_child(focus)
	var offset=Node3D.new()
	focus.add_child(offset)
	if tarot>=0:
		pitch=-.04
		for i in 2:
			var side=MeshInstance3D.new()
			side.mesh=QuadMesh.new()
			side.mesh.size=Vector2(.16,.233)
			var mat=StandardMaterial3D.new()
			mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
			var art=load(h.R.art(tarot)) if i==0 else preload("res://Tarot/00-verso.png")
			if art is AtlasTexture:
				var pos=art.region.position/art.atlas.get_size()
				var span=art.region.size/art.atlas.get_size()
				mat.uv1_scale=Vector3(span.x,span.y,1.)
				mat.uv1_offset=Vector3(pos.x,pos.y,0.)
				art=art.atlas
			mat.albedo_texture=art
			side.material_override=mat
			offset.add_child(side)
			side.rotation.y=i*PI
			side.position.z=.0006-i*.0012
	else:
		copy_geometry(from,offset)
		if flat:pitch=1.21
	var bounds=AABB()
	for part in offset.find_children("*","MeshInstance3D",true,false):
		bounds=bounds.merge((offset.global_transform.affine_inverse()*part.global_transform)*part.get_aabb())
	offset.position=-bounds.get_center()
	position.z=-.34
	var span=h.cam.project_position(Vector2.ZERO,.34).distance_to(h.cam.project_position(Vector2(0,h.get_viewport().get_visible_rect().size.y),.34))
	var die=h.target in h.leisure.objects.NAMES and before=="walk"
	if die:
		pitch=.51
		yaw=-.63
	scale_at_one=span*(.33 if die else .53)/maxf(.001,bounds.size[bounds.get_longest_axis_index()])
	var lamp=OmniLight3D.new()
	add_child(lamp)
	lamp.position=Vector3(-.14,.12,.19)
	lamp.omni_range=.58
	lamp.light_energy=.77
	message=Label.new()
	message.mouse_filter=Control.MOUSE_FILTER_IGNORE
	h.hud.add_child(message)
	message.z_index=31
	message.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	message.add_theme_font_size_override("font_size",17)
	message.add_theme_color_override("font_color",Color("ffe7bc"))
	message.add_theme_constant_override("outline_size",6)
	message.add_theme_color_override("font_outline_color",Color("140c04"))
	message.text=tr(title)+"    ◆    "+h.binds.local("Trage pentru rotire   ·   Rotiță pentru zoom   ·   Esc  Înapoi","Drag to turn   ·   Scroll to zoom   ·   Esc  Back")
	message.size=Vector2(h.hud.size.x,34.)
	message.position.y=h.hud.size.y*.842
	pose()

func pose():
	focus.rotation=Vector3(pitch,yaw,0)
	focus.scale=Vector3.ONE*zoom*scale_at_one

func input_event(e):
	var click=e is InputEventMouseButton and e.pressed
	if e.is_action_pressed("ui_cancel") or (click and e.button_index==MOUSE_BUTTON_RIGHT):
		for panel in hidden:panel.show()
		Input.mouse_mode=pointer
		game.mode=before
		game.inspection=null
		message.queue_free()
		queue_free()
	elif click and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		zoom=clampf(zoom+(.1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -.1),.72,1.42)
		pose()
	elif e is InputEventMouseMotion and e.button_mask&MOUSE_BUTTON_MASK_LEFT:
		yaw+=e.relative.x*.012
		pitch=clampf(pitch+e.relative.y*.01,-1.56,1.56)
		pose()
