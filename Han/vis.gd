extends Node3D
# Common room geometry and pause controls for Sala C1.
var h
var cam=Camera3D.new()
var clock=0.
var finished=false
var paused=false
var catches=0
var safe=3.3
var yaw=0.
var pitch=0.
var steps=0.
var clatter=0.
var hero=Vector3.ZERO
var hunter
var gap=100.
var way=Vector3.ZERO

func pause():
	paused=not paused
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED

func handle(e):
	if paused and e is InputEventKey and e.pressed and e.physical_keycode==KEY_ENTER:finished=true

func overlay(ui):
	if paused:
		ui.draw_rect(Rect2(0,0,1280,720),Color("10101aca"))
		ui.line("Vis întrerupt",0,332,1280,39)
		ui.line("Esc   ·   Reiau         Enter   ·   Mă trezesc",0,389,1280,20)

func material(rgb,glow=0.,metal=0.):
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(rgb)
	mat.metallic=metal
	mat.roughness=.34 if metal else .8
	if glow>0:
		mat.emission_enabled=true
		mat.emission=Color(rgb)
		mat.emission_energy_multiplier=glow
	return mat
func obj(parent,mesh,mat,p):
	var piece=MeshInstance3D.new()
	piece.mesh=mesh
	piece.material_override=mat
	parent.add_child(piece)
	piece.position=p
	return piece
func box(parent,p,s,mat):
	var m=BoxMesh.new()
	m.size=s
	return obj(parent,m,mat,p)
func ball(parent,p,s,mat,high=false):
	var m=SphereMesh.new()
	m.radial_segments=96 if high else 18
	m.rings=60 if high else 10
	var o=obj(parent,m,mat,p)
	o.scale=s*2.
	return o
func rod(parent,a,b,base,tip,mat):
	var m=CylinderMesh.new()
	m.radial_segments=32 if base>.2 else 10
	m.top_radius=tip
	m.bottom_radius=base
	m.height=(b-a).length()
	var o=obj(parent,m,mat,(a+b)*.5)
	o.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
	return o
