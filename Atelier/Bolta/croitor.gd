extends SceneTree
# Bake only the pleated cloth surfaces. The exported vertices have been reordered
# by the mesh optimizer, so find each curtain by triangle connectivity.
func _init():
	for id in ["Bolta","Spatarie","Bai","Șură"]:
		var mesh=load("res://Decor/Geometrie/"+id+".res")
		for surface in mesh.get_surface_count():
			if mesh.surface_get_material(surface).resource_name=="Draperie":
				bake(id,mesh.surface_get_arrays(surface),mesh.surface_get_material(surface))
	quit()

func leader(parent,k):
	while parent[k]!=k:k=parent[k]
	return k

func bake(id,arrays,mat):
	var verts=arrays[Mesh.ARRAY_VERTEX]
	var tris=arrays[Mesh.ARRAY_INDEX]
	var parent=range(verts.size())
	for i in range(0,tris.size(),3):
		var a=leader(parent,tris[i])
		for j in [1,2]:parent[leader(parent,tris[i+j])]=a
	var panels={}
	for i in verts.size():
		var key=leader(parent,i)
		if not panels.has(key):panels[key]=[]
		panels[key].append(i)
	var rig=Skeleton3D.new()
	rig.name="Curent"
	rig.add_bone("Bara")
	var indices=PackedInt32Array()
	var weights=PackedFloat32Array()
	indices.resize(verts.size()*4)
	weights.resize(verts.size()*4)
	var turns=[]
	for key in panels:
		var list=panels[key]
		assert(list.size()==147)
		var bounds=AABB(verts[key],Vector3.ZERO)
		for i in list:bounds=bounds.expand(verts[i])
		var base=rig.get_bone_count()
		var broad=bounds.size.x>bounds.size.z
		turns.append(broad)
		for role in ["Panza","Tiv"]:
			var joint=rig.add_bone(role+str(key))
			rig.set_bone_parent(joint,0)
			var pos=bounds.get_center()
			pos.y=bounds.position.y+bounds.size.y*(.99 if role=="Panza" else .33)
			rig.set_bone_rest(joint,Transform3D(Basis.IDENTITY,pos))
		for i in list:
			var y=(verts[i].y-bounds.position.y)/bounds.size.y
			# Pin the rod, tie-back and stitched brass lower edge.
			var upper=smoothstep(.35,.65,y)*(1.-smoothstep(.65,1.,y))
			var lower=1.-smoothstep(.07,.33,y)
			indices[i*4+1]=base
			indices[i*4+2]=base+1
			weights[i*4]=1.-upper-lower
			weights[i*4+1]=upper
			weights[i*4+2]=lower
	rig.reset_bone_poses()
	rig.set_meta("turns",turns)
	arrays[Mesh.ARRAY_BONES]=indices
	arrays[Mesh.ARRAY_WEIGHTS]=weights
	var cloth=MeshInstance3D.new()
	cloth.name="Catifea"
	rig.add_child(cloth)
	cloth.owner=rig
	cloth.mesh=ArrayMesh.new()
	cloth.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	cloth.mesh.surface_set_material(0,mat)
	cloth.skin=rig.create_skin_from_rest_transforms()
	cloth.skeleton=".."
	cloth.extra_cull_margin=.11
	var scene=PackedScene.new()
	scene.pack(rig)
	print(id," ",panels.size()," panels ",rig.get_bone_count()," bones")
	assert(ResourceSaver.save(scene,"res://Han/Gesturi/Vant"+id+".scn")==OK)
	rig.free()
