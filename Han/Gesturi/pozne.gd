extends SkeletonModifier3D

# Procedural accents over the imported Atenta pose. Offsets below are measured
# in the skeleton's own space (nose +X), not the separate axes of each bone.
var stretch=0.
var arch=0.
var wash=0.
var lick=0.
var tap=0.
var paw=1
var joints={}
var starts={}
var tongue

func setup(rig):
	for i in rig.get_bone_count():joints[String(rig.get_bone_name(i))]=i
	rig.add_child(self)
	tongue=MeshInstance3D.new()
	tongue.mesh=SphereMesh.new()
	tongue.mesh.radial_segments=10
	tongue.mesh.rings=5
	tongue.material_override=StandardMaterial3D.new()
	tongue.material_override.albedo_color=Color("f27b8b")
	tongue.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rig.add_child(tongue)
	tongue.hide()

func pose(name_key,shift,roll=0.,yaw=0.):
	var base=starts[name_key]
	base.origin+=shift
	base.basis=Basis(Vector3.UP,yaw)*Basis(Vector3.BACK,roll)*base.basis
	get_skeleton().set_bone_global_pose(joints[name_key],base)

func _process_modification_with_delta(_dt):
	tongue.visible=lick>.18
	if stretch+arch+wash+tap<.001:return
	var rig=get_skeleton()
	for key in joints:starts[key]=rig.get_bone_global_pose(joints[key])
	pose("Crupe",Vector3(-.021*stretch,.03*stretch+.063*arch,0),.39*arch)
	pose("Piept",Vector3(.022*stretch,.069*arch-.108*stretch-.032*wash,0),-.27*stretch-.39*arch)
	pose("Gat",Vector3(.035*stretch-.035*arch,-.113*stretch-.042*wash+.025*arch,0),-.32*wash-.21*arch)
	pose("Cap",Vector3(.038*stretch-.043*arch,-.125*stretch-.067*wash+.004*arch-.012*lick,-.02*wash*paw),-.15*stretch-.34*arch-.47*wash-.12*lick,.17*wash*paw)
	if tongue.visible:
		var delta=rig.get_bone_global_pose(joints.Cap)*rig.get_bone_global_rest(joints.Cap).affine_inverse()
		tongue.position=delta*Vector3(.267,-.009*lick+.269,0.)
		tongue.rotation.z=.47
		tongue.scale=Vector3(.016,.006+.021*lick,.013)
	for side in [1,-1]:
		var f="F"+str(side)
		var rear="H"+str(side)
		var grooming=wash if side==paw else 0.
		var reach=tap if side==paw else 0.
		var up=.137*grooming+.011*lick*grooming+.053*reach
		var forward=.136*stretch+.092*grooming+.135*reach
		pose(rear+"0",Vector3(-.024*stretch,.028*stretch+.046*arch,0))
		pose(rear+"1",Vector3(-.044*stretch-.038*arch,.018*arch,0))
		pose(rear+"2",Vector3(-.016*stretch,0,0))
		pose(rear+"3",Vector3.ZERO)
		pose(f+"0",Vector3(.023*stretch,-.11*stretch-.029*wash+.042*arch,0))
		pose(f+"1",Vector3(.089*stretch+.012*grooming+.073*reach,-.088*stretch-.051*grooming+.03*arch,0))
		pose(f+"2",Vector3(forward*.79,up*.75-.029*stretch,0),.7*grooming+.52*reach)
		pose(f+"3",Vector3(forward,up,.016*grooming*side),1.04*grooming-.11*reach)
		var ear=joints["Oreche"+str(side)]
		rig.set_bone_pose_rotation(ear,Quaternion(Vector3.UP,-.53*arch)*rig.get_bone_pose_rotation(ear))
	# Fan the tail in an arc while the cat stretches or stiffens.
	for i in 10:
		var j=joints["Coada"+str(i)]
		var bend=(.13*stretch+.18*arch)*sin(.29*(i+1))
		rig.set_bone_pose_rotation(j,Quaternion(Vector3.UP,bend)*rig.get_bone_pose_rotation(j))
